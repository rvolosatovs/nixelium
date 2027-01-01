{
  description = "Network infrastructure à la Roman. Do not try this at home.";

  nixConfig.extra-substituters = [
    "https://rvolosatovs.cachix.org"
    "https://nixify.cachix.org"
    "https://bytecodealliance.cachix.org"
    "https://crane.cachix.org"
    "https://nix-community.cachix.org"
    "https://install.determinate.systems"
    "https://cache.flakehub.com"
  ];
  nixConfig.extra-trusted-substituters = [
    "https://rvolosatovs.cachix.org"
    "https://nixify.cachix.org"
    "https://bytecodealliance.cachix.org"
    "https://crane.cachix.org"
    "https://nix-community.cachix.org"
    "https://install.determinate.systems"
    "https://cache.flakehub.com"
  ];
  nixConfig.extra-trusted-public-keys = [
    "rvolosatovs.cachix.org-1:eRYUO4OXTSmpDFWu4wX3/X08MsP01baqGKi9GsoAmQ8="
    "nixify.cachix.org-1:95SiUQuf8Ij0hwDweALJsLtnMyv/otZamWNRp1Q1pXw="
    "bytecodealliance.cachix.org-1:0SBgh//n2n0heh0sDFhTm+ZKBRy2sInakzFGfzN531Y="
    "crane.cachix.org-1:8Scfpmn9w+hGdXH/Q9tTLiYAE/2dnJYRJP7kl80GuRk="
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    "cache.flakehub.com-3:hJuILl5sVK4iKm86JzgdXW12Y2Hwd5G07qKtHTOcDCM="
  ];

  inputs.bopad.flake = false;
  inputs.bopad.url = "file+https://mediafilez.forgecdn.net/files/10527/546/BoPad-0.5.0.zip";
  inputs.claude-code-nix.inputs.nixpkgs.follows = "nixpkgs-unstable";
  inputs.claude-code-nix.url = "github:sadjow/claude-code-nix";
  inputs.codex-cli-nix.inputs.flake-utils.follows = "flake-utils";
  inputs.codex-cli-nix.inputs.nixpkgs.follows = "nixpkgs-unstable";
  inputs.codex-cli-nix.url = "github:sadjow/codex-cli-nix";
  inputs.determinate.url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
  inputs.fenix.url = "github:nix-community/fenix";
  inputs.firefox-addons.inputs.nixpkgs.follows = "nixpkgs-unstable";
  inputs.firefox-addons.url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
  inputs.flake-utils.url = "github:numtide/flake-utils";
  inputs.home-manager.inputs.nixpkgs.follows = "nixpkgs-nixos";
  inputs.home-manager.url = "github:nix-community/home-manager/release-26.05";
  inputs.improved-forever.flake = false;
  inputs.improved-forever.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Core-v1.0.1/ImprovedForever-1.0.1.zip";
  inputs.improved-forever-auction.flake = false;
  inputs.improved-forever-auction.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Auction-v1.0.0/ImprovedForever_Auction-1.0.0.zip";
  inputs.improved-forever-camp.flake = false;
  inputs.improved-forever-camp.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Camp-v0.2.1/ImprovedForever_Camp-0.2.1.zip";
  inputs.improved-forever-chat.flake = false;
  inputs.improved-forever-chat.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Chat-v0.7.0/ImprovedForever_Chat-0.7.0.zip";
  inputs.improved-forever-fishing.flake = false;
  inputs.improved-forever-fishing.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Fishing-v1.0.0/ImprovedForever_Fishing-1.0.0.zip";
  inputs.improved-forever-journal.flake = false;
  inputs.improved-forever-journal.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Journal-v0.1.0/ImprovedForever_Journal-0.1.0.zip";
  inputs.improved-forever-junk.flake = false;
  inputs.improved-forever-junk.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Junk-v1.0.2/ImprovedForever_Junk-1.0.2.zip";
  inputs.improved-forever-map.flake = false;
  inputs.improved-forever-map.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Map-v0.8.2/ImprovedForever_Map-0.8.2.zip";
  inputs.improved-forever-minimap.flake = false;
  inputs.improved-forever-minimap.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Minimap-v0.7.2/ImprovedForever_Minimap-0.7.2.zip";
  inputs.improved-forever-quest-tracker.flake = false;
  inputs.improved-forever-quest-tracker.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/QuestTracker-v1.0.2/ImprovedForever_QuestTracker-1.0.2.zip";
  inputs.improved-forever-vibration.flake = false;
  inputs.improved-forever-vibration.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Vibration-v0.7.1/ImprovedForever_Vibration-0.7.1.zip";
  inputs.improved-forever-wheel.flake = false;
  inputs.improved-forever-wheel.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Wheel-v0.13.7/ImprovedForever_Wheel-0.13.7.zip";
  inputs.improved-forever-wiki.flake = false;
  inputs.improved-forever-wiki.url = "file+https://github.com/markgravity/ImprovedForever/releases/download/Wiki-v1.0.0/ImprovedForever_Wiki-1.0.0.zip";
  inputs.ioquake3-mac-install.flake = false;
  inputs.ioquake3-mac-install.url = "github:rvolosatovs/ioquake3-mac-install";
  inputs.lanzaboote.url = "github:nix-community/lanzaboote/v1.1.0";
  inputs.lueur.flake = false;
  inputs.lueur.url = "file+https://mediafilez.forgecdn.net/files/10084/248/Lueur-2.2.1.zip";
  inputs.need.flake = false;
  inputs.need.url = "file+https://mediafilez.forgecdn.net/files/10210/69/Need-0.9.13.zip";
  inputs.nix-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
  inputs.nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
  inputs.nix-flake-tests.url = "github:antifuchs/nix-flake-tests";
  inputs.nixify.inputs.nixlib.follows = "nixlib";
  inputs.nixify.inputs.nixpkgs-darwin.follows = "nixpkgs-darwin";
  inputs.nixify.inputs.nixpkgs-nixos.follows = "nixpkgs-nixos";
  inputs.nixify.url = "github:rvolosatovs/nixify";
  inputs.nixlib.url = "github:nix-community/nixpkgs.lib";
  inputs.nixos-hardware.url = "github:NixOS/nixos-hardware";
  inputs.nixos-wsl.inputs.nixpkgs.follows = "nixpkgs-nixos";
  inputs.nixos-wsl.url = "github:nix-community/NixOS-WSL/release-26.05";
  inputs.nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
  inputs.nixpkgs-nixos.url = "github:NixOS/nixpkgs/nixos-26.05";
  inputs.nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.nixvm.inputs.nixify.follows = "nixify";
  inputs.nixvm.url = "github:rvolosatovs/nixvm";
  inputs.opcows-buff-reminder.flake = false;
  inputs.opcows-buff-reminder.url = "file+https://mediafilez.forgecdn.net/files/10317/391/OpcowsBuffReminder-v2.23-forever.zip";
  inputs.pawn.flake = false;
  inputs.pawn.url = "file+https://github.com/VgerMods/Pawn/releases/download/Pawn-2.14.12/Pawn-2.14.12-Forever.zip";
  inputs.questie.flake = false;
  inputs.questie.url = "file+https://github.com/Questie/Questie/releases/download/bundle/v12.23.0%2Bv1.1.18/Questie-v12.23.0%2Bv1.1.18.zip";
  inputs.slack-darwin-aarch64.flake = false;
  inputs.slack-darwin-aarch64.url = "file+https://slack.com/ssb/download-osx-silicon";
  inputs.sops-nix.inputs.nixpkgs.follows = "nixpkgs-unstable";
  inputs.sops-nix.url = "github:Mic92/sops-nix";
  inputs.spotify-darwin-aarch64.flake = false;
  inputs.spotify-darwin-aarch64.url = "file+https://download.scdn.co/SpotifyARM64.dmg";
  inputs.tinted-shell.flake = false;
  inputs.tinted-shell.url = "github:tinted-theming/tinted-shell";
  inputs.tree-sitter-cedar.flake = false;
  inputs.tree-sitter-cedar.url = "github:DuskSystems/tree-sitter-cedar";
  inputs.wit-deps.url = "github:bytecodealliance/wit-deps/v0.6.0";
  inputs.yabai-status.inputs.nixpkgs.follows = "nixpkgs-darwin";
  inputs.yabai-status.url = "github:rvolosatovs/yabai-status/v0.1.0";

  outputs =
    inputs@{
      self,
      nixify,
      wit-deps,
      ...
    }:
    with nixify.lib;
    let
      flake = mkFlake {
        nixpkgsConfig = import ./nixpkgs/config.nix;

        withOverlays = { overlays, ... }: overlays // import ./overlays inputs;
        overlays = [
          self.overlays.default
          wit-deps.overlays.default
        ];

        excludePaths = [
          ".envrc"
          ".github"
          ".gitignore"
          "flake.nix"
          "LICENSE"
          "README.md"
        ];

        withDevShells =
          { devShells, pkgs, ... }:
          extendDerivations {
            buildInputs = [
              pkgs.age
              pkgs.nixos-rebuild
              pkgs.openssh
              pkgs.openssl
              pkgs.sops
              pkgs.ssh-to-age
              pkgs.yubikey-manager
              pkgs.yubikey-personalization

              pkgs.bootstrap
              pkgs.bootstrap-ca
              pkgs.host-key
              pkgs.ssh-for-each
            ];
          } devShells;

        withChecks = { checks, pkgs, ... }: checks // import ./checks inputs pkgs;

        withPackages =
          { pkgs, packages, ... }:
          packages
          // {
            inherit (pkgs)
              firefox
              host-key
              # TODO: port install ISOs
              #install-iso-aarch64-linux
              #install-iso-x86_64-linux
              neovim
              nix-flake-update-releases
              partition-osmium
              ssh-for-each
              wow-forever-addons
              wow-forever-addons-install
              ;
          };
      };
    in
    flake
    // {
      darwinConfigurations = import ./darwinConfigurations inputs;
      darwinModules = import ./darwinModules inputs;
      homeModules = import ./homeModules inputs;
      lib = import ./lib inputs;
      nixosConfigurations = import ./nixosConfigurations inputs;
      nixosModules = import ./nixosModules inputs;
    };
}
