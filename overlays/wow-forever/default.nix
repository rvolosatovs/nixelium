{
  craft-profit,
  improved-forever,
  questie,
  ...
}:
final: prev:
import ../../wow-addons/nix/overlay.nix { inherit questie; } final prev
// {
  wow-forever-craft-profit =
    final.runCommand "CraftProfit.zip"
      {
        nativeBuildInputs = [
          final.zip
        ];
      }
      ''
        cp -r ${craft-profit} CraftProfit
        chmod -R u+w CraftProfit
        zip -qr $out CraftProfit
      '';

  wow-forever-improved-forever =
    final.runCommand "ImprovedForever.zip"
      {
        nativeBuildInputs = [
          final.unzip
          final.zip
        ];
      }
      ''
        unzip -q ${improved-forever}
        patch -p1 < ${./improved-forever-bank.patch}
        zip -qr $out ImprovedForever
      '';
}
