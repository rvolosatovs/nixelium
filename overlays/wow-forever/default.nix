{
  bopad,
  improved-forever,
  improved-forever-auction,
  improved-forever-camp,
  improved-forever-chat,
  improved-forever-fishing,
  improved-forever-journal,
  improved-forever-junk,
  improved-forever-map,
  improved-forever-minimap,
  improved-forever-quest-tracker,
  improved-forever-vibration,
  improved-forever-wheel,
  improved-forever-wiki,
  lueur,
  need,
  opcows-buff-reminder,
  pawn,
  questie,
  ...
}:
final: prev:
import ../../wow-addons/nix/overlay.nix { inherit questie; } final prev
// {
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
        patch -p1 < ${./improved-forever-tracking-mounts.patch}
        zip -qr $out ImprovedForever
      '';

  wow-forever-questie-db =
    final.runCommand "QuestieDB.zip"
      {
        nativeBuildInputs = [
          final.unzip
          final.zip
        ];
      }
      ''
        unzip -q ${questie} 'QuestieDB/*'
        zip -qr $out QuestieDB
      '';

  wow-forever-addons = final.callPackage ./addons.nix {
    addons = [
      bopad
      final.wow-forever-improved-forever
      improved-forever-auction
      improved-forever-camp
      improved-forever-chat
      improved-forever-fishing
      improved-forever-journal
      improved-forever-junk
      improved-forever-map
      improved-forever-minimap
      improved-forever-quest-tracker
      improved-forever-vibration
      improved-forever-wheel
      improved-forever-wiki
      lueur
      need
      opcows-buff-reminder
      pawn
      final.wow-forever-auction-prices
      final.wow-forever-auto-sell-junk
      final.wow-forever-loot-roll-tooltip
      final.wow-forever-nameplate-class-icons
      final.wow-forever-quest-giver-map
      final.wow-forever-questie-db
      final.wow-forever-recipe-skill-levels
    ];
  };

  wow-forever-addons-install = final.callPackage ./install.nix { };

  wow-forever-addons-windows = final.callPackage ./windows.nix { };
}
