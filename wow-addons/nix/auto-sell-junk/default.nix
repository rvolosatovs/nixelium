{
  runCommand,
  zip,
}:
runCommand "AutoSellJunk.zip"
  {
    nativeBuildInputs = [
      zip
    ];
  }
  ''
    cp -r ${../../AutoSellJunk} AutoSellJunk
    chmod -R u+w AutoSellJunk
    cp ${../../LICENSE} AutoSellJunk/LICENSE
    zip -qr $out AutoSellJunk
  ''
