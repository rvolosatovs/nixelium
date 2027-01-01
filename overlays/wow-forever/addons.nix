{
  addons,
  lib,
  runCommand,
  unzip,
}:
runCommand "wow-forever-addons"
  {
    nativeBuildInputs = [
      unzip
    ];
  }
  ''
    export LC_ALL=C
    mkdir -p $out/AddOns
    for zip in ${lib.escapeShellArgs addons}; do
      mkdir unpacked
      unzip -q "$zip" -d unpacked
      for dir in unpacked/*/; do
        touch "$dir/.nixelium"
        mv -T "$dir" "$out/AddOns/$(basename "$dir")"
      done
      rm -rf unpacked
    done
    cd $out
    find AddOns -type f -print0 | sort -z | xargs -0 sha256sum > SHA256SUMS
  ''
