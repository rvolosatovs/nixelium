{
  coreutils,
  diffutils,
  findutils,
  wow-forever-addons,
  writeShellApplication,
}:
writeShellApplication {
  name = "wow-forever-addons-install";
  runtimeInputs = [
    coreutils
    diffutils
    findutils
  ];
  text = ''
    src=${wow-forever-addons}
    if [ $# -ne 1 ] || [ ! -d "$1/_forever_" ]; then
      echo "usage: wow-forever-addons-install <World of Warcraft folder, containing _forever_>" >&2
      exit 1
    fi
    interface=$1/_forever_/Interface
    addons=$interface/AddOns
    backup=$interface/AddOns.bak

    mkdir -p "$addons"
    find "$addons" -maxdepth 1 -type l -lname '/nix/store/*' -delete
    rm -rf "$addons"/.*.nixelium
    for marker in "$addons"/*/.nixelium; do
      [ -e "$marker" ] || continue
      dir=$(dirname "$marker")
      if ! diff -rq "$dir" "$src/AddOns/$(basename "$dir")" >/dev/null 2>&1; then
        rm -rf "$dir"
      fi
    done
    for addon in "$src"/AddOns/*; do
      name=$(basename "$addon")
      [ -e "$addons/$name/.nixelium" ] && continue
      tmp=$addons/.$name.nixelium
      cp -r --no-preserve=mode "$addon" "$tmp"
      if [ -e "$addons/$name" ] || [ -L "$addons/$name" ]; then
        mkdir -p "$backup"
        dest=$backup/$name.$(date +%Y%m%d%H%M%S)
        echo "moving existing WoW Forever addon $addons/$name to $dest" >&2
        mv "$addons/$name" "$dest"
      fi
      mv "$tmp" "$addons/$name"
    done

    (cd "$interface" && sha256sum --check --quiet "$src/SHA256SUMS")
    echo "WoW Forever addons verified, fingerprint $(sha256sum < "$src/SHA256SUMS" | cut -d ' ' -f 1)"
  '';
}
