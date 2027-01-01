{
  description = "World of Warcraft: Forever addons";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.questie.flake = false;
  inputs.questie.url = "file+https://github.com/Questie/Questie/releases/download/bundle/v12.19.0%2Bv1.1.12/Questie-v12.19.0%2Bv1.1.12.zip";

  outputs =
    {
      self,
      nixpkgs,
      questie,
    }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-darwin"
        "x86_64-linux"
      ];
    in
    {
      overlays.default = import ./nix/overlay.nix { inherit questie; };

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
        in
        {
          auction-prices = pkgs.wow-forever-auction-prices;
          auto-sell-junk = pkgs.wow-forever-auto-sell-junk;
          loot-roll-tooltip = pkgs.wow-forever-loot-roll-tooltip;
          nameplate-class-icons = pkgs.wow-forever-nameplate-class-icons;
          quest-giver-map = pkgs.wow-forever-quest-giver-map;
          recipe-skill-levels = pkgs.wow-forever-recipe-skill-levels;
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
