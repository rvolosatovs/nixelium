# Nix-powered Linux and Darwin systems

## Architecture

- `checks` contains tests to run with `nix flake check`
- `darwinConfigurations` contains all Darwin system definitions
    - `iridium` - MacBook Pro (M5 Max)
- `darwinModules` contains all Darwin modules
- `homeModules` contains all home-manager modules
- `nixosConfigurations` contains all NixOS system definitions
    - `cobalt` - Lenovo x395
    - `osmium` - System76 Galago Pro (galp6)
- `nixosModules` contains all NixOS modules
- `overlays` contains nixpkgs overlays (e.g. tooling scripts)
    - `images` - install ISOs
    - `infrastructure` - bootstrap infra setup scripts (e.g. TLS)
    - `install` - install scripts
    - `neovim` - `neovim` configuration
    - `quake3` - quake3e with HD textures and sounds
    - `scripts` - day-to-day scripts

## World of Warcraft: Forever addons

`overlays/wow-forever/default.nix` lists the addons. Every install prints the
same fingerprint if, and only if, it installed the same files.

- macOS: `nixelium.wow.forever.enable = true`
- WSL, by default to `C:\Program Files (x86)\World of Warcraft`:

    ```sh
    nix run github:rvolosatovs/nixelium#wow-forever-addons-install
    nix run github:rvolosatovs/nixelium#wow-forever-addons-install -- "/mnt/d/World of Warcraft"
    ```

- Windows without Nix: build `.#wow-forever-addons-windows` elsewhere, copy
  `result/wow-forever-addons.zip` over, extract it and run in the extracted
  folder:

    ```powershell
    powershell -ExecutionPolicy Bypass -File install.ps1
    powershell -ExecutionPolicy Bypass -File install.ps1 -Wow "D:\World of Warcraft"
    ```

Close the game first. Addons installed by other means are left alone, unless
they share a folder name, in which case they are moved to `AddOns.bak`.
