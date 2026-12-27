{
  improved-forever,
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
}
