{
  description = "World of Warcraft: Forever addons";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.questie.flake = false;
  inputs.questie.url = "file+https://github.com/Questie/Questie/releases/download/bundle/v12.15.0%2Bv1.1.6/Questie-v12.15.0%2Bv1.1.6.zip";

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
      overlays.default = final: prev: {
        wow-forever-nameplate-class-icons = final.callPackage ./nix/nameplate-class-icons { };
        wow-forever-quest-giver-map = final.callPackage ./nix/quest-giver-map { inherit questie; };
        wow-forever-recipe-skill-levels = final.callPackage ./nix/recipe-skill-levels { };
      };

      packages = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system}.extend self.overlays.default;
        in
        {
          nameplate-class-icons = pkgs.wow-forever-nameplate-class-icons;
          quest-giver-map = pkgs.wow-forever-quest-giver-map;
          recipe-skill-levels = pkgs.wow-forever-recipe-skill-levels;
        }
      );

      formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
