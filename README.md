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
    - `wsl` - NixOS-WSL with World of Warcraft: Forever addons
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

Install them on any system with Nix, including WSL, by passing the folder
containing `_forever_`:

```sh
nix run github:rvolosatovs/nixelium#wow-forever-addons-install -- "<World of Warcraft folder>"
```

On macOS, `nixelium.wow.forever.enable = true` does so on activation. On
NixOS-WSL, the `wsl` host does so on activation and on every start:

```sh
sudo nixos-rebuild switch --flake github:rvolosatovs/nixelium#wsl
journalctl -u wow-forever-addons
```

Close the game first. Addons installed by other means are left alone, unless
they share a folder name, in which case they are moved to `AddOns.bak`.
