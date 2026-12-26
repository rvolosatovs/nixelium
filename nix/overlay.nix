{ questie }:
final: prev: {
  wow-forever-auction-prices = final.callPackage ./auction-prices { };
  wow-forever-auto-sell-junk = final.callPackage ./auto-sell-junk { };
  wow-forever-nameplate-class-icons = final.callPackage ./nameplate-class-icons { };
  wow-forever-quest-giver-map = final.callPackage ./quest-giver-map { inherit questie; };
  wow-forever-recipe-skill-levels = final.callPackage ./recipe-skill-levels { };
}
