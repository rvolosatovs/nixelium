#!/usr/bin/env bash
set -euo pipefail

tag=$1
addon=${tag%-v*}
version=${tag##*-v}
package=$(sed 's/\([a-z]\)\([A-Z]\)/\1-\2/g' <<<"$addon" | tr '[:upper:]' '[:lower:]')
toc=$addon/$addon.toc

field() {
  sed -n "s/^## $1: *//p" "$toc" | tr -d '\r'
}

if [[ $(field Version) != "$version" ]]; then
  echo "$toc is at version $(field Version), but the tag is $tag" >&2
  exit 1
fi

case $version in
*alpha*) type=alpha ;;
*beta*) type=beta ;;
*) type=release ;;
esac

out=$(mktemp -d)
zip=$out/$addon-$version.zip
built=$(nix build -L --no-link --print-out-paths ".#$package")
cp "$built" "$zip"

range=$tag
previous=$(git describe --tags --abbrev=0 --match "$addon-v*" "$tag^" 2>/dev/null || true)
if [[ -n $previous ]]; then
  range=$previous..$tag
fi
changelog=$out/changelog.md
git log --format='- %s' "$range" -- "$addon" "nix/$package" >"$changelog"

versions=()
IFS=', ' read -ra interfaces <<<"$(field Interface)"
for i in "${interfaces[@]}"; do
  versions+=("$((10#${i:0:-4})).$((10#${i: -4:2})).$((10#${i: -2}))")
done
wanted=$(printf '%s\n' "${versions[@]}" | jq -Rsc 'split("\n") | map(select(. != ""))')

curse=$(field X-Curse-Project-ID)
if [[ -n $curse ]]; then
  token=${CF_API_TOKEN:?set CF_API_TOKEN to upload to CurseForge}
  ids=$(curl -fsS -H "x-api-token: $token" https://wow.curseforge.com/api/game/wow/versions |
    jq -c --argjson wanted "$wanted" '[.[] | select(.gameVersionTypeID == 88568 and (.name | IN($wanted[]))) | .id]')
  if [[ $ids == '[]' ]]; then
    echo "CurseForge knows none of the Forever versions $wanted" >&2
    exit 1
  fi
  metadata=$(jq -nc \
    --arg name "$addon-$version" \
    --argjson ids "$ids" \
    --arg type "$type" \
    --rawfile changelog "$changelog" \
    --arg required "$(field X-Curse-Required-Dependencies)" \
    '{displayName: $name, gameVersions: $ids, releaseType: $type, changelog: $changelog, changelogType: "markdown"}
    + if $required == "" then {} else
        {relations: {projects: [$required | split(",")[] | gsub(" "; "") | {slug: ., type: "requiredDependency"}]}}
      end')
  curl -sS --fail-with-body -H "x-api-token: $token" \
    --form-string "metadata=$metadata" \
    -F "file=@$zip" \
    "https://wow.curseforge.com/api/projects/$curse/upload-file"
  echo
else
  echo "$toc has no X-Curse-Project-ID, not uploading to CurseForge"
fi

prerelease=()
if [[ $type != release ]]; then
  prerelease=(--prerelease)
fi
gh release create "$tag" "$zip" --title "$addon $version" --notes-file "$changelog" "${prerelease[@]}"
