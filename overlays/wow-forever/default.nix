{ craft-profit, questie, ... }:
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
}
