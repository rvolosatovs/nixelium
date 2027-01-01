{
  runCommand,
  wow-forever-addons,
  zip,
}:
runCommand "wow-forever-addons-windows"
  {
    nativeBuildInputs = [
      zip
    ];
  }
  ''
    mkdir $out
    cp -r --no-preserve=mode ${wow-forever-addons} wow-forever-addons
    cp ${./install.ps1} wow-forever-addons/install.ps1
    zip -qrX $out/wow-forever-addons.zip wow-forever-addons
  ''
