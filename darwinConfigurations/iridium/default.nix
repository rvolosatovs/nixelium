{
  self,
  bopad,
  flake-utils,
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
  nix-darwin,
  opcows-buff-reminder,
  pawn,
  ...
}:
with flake-utils.lib.system;
nix-darwin.lib.darwinSystem {
  system = aarch64-darwin;
  modules = [
    (
      { pkgs, ... }:
      {
        imports = [ self.darwinModules.default ];

        networking.hostName = "iridium";

        networking.knownNetworkServices = [
          "Thunderbolt Bridge"
          "Wi-Fi"
        ];

        home-manager.sharedModules = [ { home.stateVersion = "26.05"; } ];

        nixelium.profile.dev.enable = true;
        nixelium.profile.laptop.enable = true;
        nixelium.wow.forever.addons = [
          bopad
          pkgs.wow-forever-improved-forever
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
          pkgs.wow-forever-auction-prices
          pkgs.wow-forever-auto-sell-junk
          pkgs.wow-forever-loot-roll-tooltip
          pkgs.wow-forever-nameplate-class-icons
          pkgs.wow-forever-quest-giver-map
          pkgs.wow-forever-questie-db
          pkgs.wow-forever-recipe-skill-levels
        ];

        system.stateVersion = 6;
      }
    )
  ];
}
