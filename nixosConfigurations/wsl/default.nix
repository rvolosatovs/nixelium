{
  self,
  flake-utils,
  nixos-wsl,
  nixpkgs-nixos,
  ...
}:
with flake-utils.lib.system;
nixpkgs-nixos.lib.nixosSystem {
  system = x86_64-linux;
  modules = [
    nixos-wsl.nixosModules.default
    (
      {
        config,
        pkgs,
        ...
      }:
      {
        networking.hostName = "wsl";

        nix.settings.experimental-features = [
          "flakes"
          "nix-command"
        ];

        nixpkgs.overlays = [ self.overlays.wow-forever ];

        system.stateVersion = "26.05";

        systemd.services.wow-forever-addons = {
          description = "Install World of Warcraft: Forever addons";
          wantedBy = [ "multi-user.target" ];
          script = ''
            ${pkgs.wow-forever-addons-install}/bin/wow-forever-addons-install "/mnt/c/Program Files (x86)/World of Warcraft"
          '';
          serviceConfig.RemainAfterExit = true;
          serviceConfig.Type = "oneshot";
          serviceConfig.User = config.wsl.defaultUser;
        };

        wsl.enable = true;
      }
    )
  ];
}
