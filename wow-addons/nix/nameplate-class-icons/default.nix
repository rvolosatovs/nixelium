{
  runCommand,
  zip,
}:
runCommand "NameplateClassIcons.zip"
  {
    nativeBuildInputs = [
      zip
    ];
  }
  ''
    cp -r ${../../NameplateClassIcons} NameplateClassIcons
    chmod -R u+w NameplateClassIcons
    cp ${../../LICENSE} NameplateClassIcons/LICENSE
    zip -qr $out NameplateClassIcons
  ''
