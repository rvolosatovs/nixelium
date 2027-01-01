{
  runCommand,
  zip,
}:
runCommand "LootRollTooltip.zip"
  {
    nativeBuildInputs = [
      zip
    ];
  }
  ''
    cp -r ${../../LootRollTooltip} LootRollTooltip
    chmod -R u+w LootRollTooltip
    cp ${../../LICENSE} LootRollTooltip/LICENSE
    zip -qr $out LootRollTooltip
  ''
