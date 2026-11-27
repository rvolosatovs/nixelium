{ questie }:
final: prev: {
  wow-forever-nameplate-class-icons = final.callPackage ./nameplate-class-icons { };
  wow-forever-quest-giver-map = final.callPackage ./quest-giver-map { inherit questie; };
  wow-forever-recipe-skill-levels = final.callPackage ./recipe-skill-levels { };
}
