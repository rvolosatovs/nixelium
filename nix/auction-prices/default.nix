{
  runCommand,
  zip,
}:
runCommand "AuctionPrices.zip"
  {
    nativeBuildInputs = [
      zip
    ];
  }
  ''
    cp -r ${../../AuctionPrices} AuctionPrices
    chmod -R u+w AuctionPrices
    cp ${../../LICENSE} AuctionPrices/LICENSE
    zip -qr $out AuctionPrices
  ''
