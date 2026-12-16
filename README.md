# NixOS dotfiles

This repo contains the NixOS + Home Manager configurations for my main workstations.

## Screenshots

![Glance](./assets/glance.png)
![image ](./assets/tmux_btop.png)
![image](./assets/tmux_nvim.png)
![image](./assets/nitch_full_screen.png)
![Image](https://github.com/user-attachments/assets/27fbc144-2977-4a9e-bd4c-798ed0e07922)

## Hosts

| Host | Type | Resolution | Bar | Kernel |
|------|------|------------|-----|--------|
| **franktory** | Laptop | 1920×1080 | noctalia | linux-latest |
| **kraken** | Desktop (dual monitor) | 2×2560×1440 | noctalia | CachyOS |

## Commands

```bash
# Rebuild and switch the full system
nh os switch ~/.config/home-manager

# Rebuild with flake update
nh os switch ~/.config/home-manager --update

# Home Manager only (user-space changes, faster)
home-manager switch

# Format all Nix files
treefmt

# Garbage collect old generations
nh clean all -v
```

## Architecture

The config uses the **dendritic pattern** with [flake-parts](https://github.com/hercules-ci/flake-parts) and [import-tree](https://github.com/vic/import-tree).

- `flake.nix` is a minimal wrapper; `import-tree` auto-discovers modules from three directories:
  - `modules/hosts/` — shared base (`nixosModules.common`, `hostOptions`, `envPackages`, `nixConfig`, `fishConfig`), per-host configs (`nixosModules.franktory` / `nixosModules.kraken` + `*Hardware`) and system definitions (`nixosConfigurations.*`)
  - `modules/services/` — reusable NixOS service modules (`gpu`, `greeter`, `filePicker`, `ollama`, `otel`, `prometheus`) → `flake.nixosModules.*`
  - `modules/flake-parts/` — flake-level outputs: the `homeManagerModules.*` export walker and shared `udev` rules
- Host-specific data is exposed via typed NixOS options at `options.host.*` (`greeter`, `gpuType`, `mainMonitor`, `secondaryMonitor`); only Hyprland reads them via `osConfig`, every other HM module is standalone-safe
- Shared HM feature modules live in `modules/features/`, are imported explicitly by `modules/home.nix`, and are re-exported for other flakes via `flake.homeManagerModules.*` (each bundle under `default`, sub-features beside it)

## Structure

```
.
|--README.md
|--flake.lock
|--flake.nix
|--assets
|--modules
|   |--features
|   |   |--bars
|   |   |   |--default.nix
|   |   |   L__noctalia
|   |   |       |--default.nix
|   |   |       |--settings
|   |   |       |   |--bar.nix
|   |   |       |   L__default.nix
|   |   |       L__themes
|   |   |           |--bat.nix
|   |   |           |--cider.nix
|   |   |           |--default.nix
|   |   |           |--k9s.nix
|   |   |           |--kanoxo.nix
|   |   |           |--kitty.nix
|   |   |           |--lazygit.nix
|   |   |           L__tmux.nix
|   |   |--desktops
|   |   |   L__hyprland
|   |   |       |--assets
|   |   |       |   L__GS27QA.icm
|   |   |       |--config
|   |   |       |   |--animations.nix
|   |   |       |   |--bindings.nix
|   |   |       |   |--decoration.nix
|   |   |       |   |--exec.nix
|   |   |       |   |--general.nix
|   |   |       |   |--gestures.nix
|   |   |       |   L__windowrules.nix
|   |   |       |--default.nix
|   |   |       L__hypr.nix
|   |   |--devtooling
|   |   |   |--default.nix
|   |   |   |--git
|   |   |   |   L__default.nix
|   |   |   |--go
|   |   |   |   L__default.nix
|   |   |   |--herdr
|   |   |   |   L__default.nix
|   |   |   |--kubernetes
|   |   |   |   L__default.nix
|   |   |   |--nixvim
|   |   |   |   L__default.nix
|   |   |   |--rust
|   |   |   |   L__default.nix
|   |   |   L__tmux
|   |   |       L__default.nix
|   |   |--filemanagers
|   |   |   |--default.nix
|   |   |   |--luciole
|   |   |   |   L__default.nix
|   |   |   L__nemo
|   |   |       L__default.nix
|   |   |--flameshot
|   |   |   L__default.nix
|   |   |--gtk
|   |   |   L__default.nix
|   |   |--mpv
|   |   |   L__default.nix
|   |   |--shelltools
|   |   |   |--atuin
|   |   |   |   L__default.nix
|   |   |   |--bat
|   |   |   |   L__default.nix
|   |   |   |--default.nix
|   |   |   |--direnv
|   |   |   |   L__default.nix
|   |   |   |--fish
|   |   |   |   L__default.nix
|   |   |   |--fzf
|   |   |   |   L__default.nix
|   |   |   |--prompt.sh
|   |   |   |--yazi
|   |   |   |   L__default.nix
|   |   |   |--zoxide
|   |   |   |   L__default.nix
|   |   |   L__zsh
|   |   |       L__default.nix
|   |   |--sidra
|   |   |   L__default.nix
|   |   |--terminals
|   |   |   |--default.nix
|   |   |   |--ghostty
|   |   |   |   L__default.nix
|   |   |   |--kanoxo-palettes.nix
|   |   |   L__kitty
|   |   |       L__default.nix
|   |   L__theme
|   |       L__default.nix
|   |--flake-parts
|   |   |--homeManagerModules.nix
|   |   L__udev.nix
|   |--home.nix
|   |--hosts
|   |   |--common.nix
|   |   |--env-packages.nix
|   |   |--fish-config.nix
|   |   |--host-options.nix
|   |   |--nix-config.nix
|   |   |--franktory
|   |   |   |--configuration.nix
|   |   |   |--default.nix
|   |   |   L__hardware-configuration.nix
|   |   L__kraken
|   |       |--configuration.nix
|   |       |--default.nix
|   |       L__hardware-configuration.nix
|   |--packages.nix
|   L__services
|       |--file-picker.nix
|       |--gpu.nix
|       |--greeter.nix
|       |--ollama.nix
|       |--otel.nix
|       L__prometheus.nix
|--secrets
|   |--gemini.age
|   |--grafana.age
|   |--ollama.age
|   L__secrets.nix
L__treefmt.toml
```

## Key concepts

### Host options (`options.host.*`)

Each host sets these in its `configuration.nix`. Only Hyprland reads them via `osConfig.host.*` (with standalone fallbacks); every other HM module is standalone-safe.

| Option | Type | Description |
|--------|------|-------------|
| `host.greeter` | `enum [sddm greetd noctalia-greet]` | Display manager / greeter (default: `greetd`) |
| `host.gpuType` | `enum [amd nvidia none]` | GPU vendor for driver + tool selection (default: `none`) |
| `host.mainMonitor` | `{ name, width, height, refresh }` | Primary monitor |
| `host.secondaryMonitor` | `{ name, width, height, refresh }` | Secondary monitor |

Shared host config (locale, PipeWire, fonts, base packages, user skeleton, nix settings) lives in `modules/hosts/common.nix`; host `configuration.nix` files hold only host-specific deltas.

### Reusable NixOS modules (`flake.nixosModules.*`)

Shared host modules in `modules/hosts/` and generic service modules in `modules/services/` can be included in any host's `default.nix`:

| Module | What it provides |
|--------|-----------------|
| `nixosModules.common` | Timezone/locale, systemd-boot, PipeWire, blueman, fwupd, tailscale + openssh base, zsh/nh/hyprland, fonts, franky user skeleton |
| `nixosModules.hostOptions` | The `options.host.*` definitions above |
| `nixosModules.envPackages` | Non-nixpkgs system packages (zen-browser, helium, agenix, llm tools, wallpapers, noctalia) |
| `nixosModules.nixConfig` | Substituters, trusted keys, GC, experimental features |
| `nixosModules.fishConfig` | System fish + babelfish |
| `nixosModules.gpu` | `hardware.amdgpu` + `lact` + `nvtopPackages.amd` when `gpuType = "amd"`; `hardware.nvidia` + `nvtopPackages.nvidia` when `gpuType = "nvidia"`; `hardware.graphics` always |
| `nixosModules.greeter` | tuigreet when `greeter = "greetd"`; SDDM astronaut theme when `greeter = "sddm"`; noctalia-greeter when `greeter = "noctalia-greet"` |
| `nixosModules.filePicker` | xdg-desktop-portal FileChooser order: luciole, termfilechooser, gtk |
| `nixosModules.ollama` | Ollama service; selects `ollama-rocm` / `ollama-cuda` / `ollama` based on `gpuType` |
| `nixosModules.otel` | OpenTelemetry collector (exports to `otelcollector.fkouhailabs.net`) |
| `nixosModules.prometheus` | Prometheus node exporter + Alloy (ships journals to Loki, uses `host.hostName` as log label) |
| `nixosModules.udev` | ZSA/QMK/controller udev rules + plugdev group |

### Themes

One variant rules everything: `theme.variant` in `modules/home.nix` (`wave`/`dragon`, default `wave`). The source of truth is `modules/features/terminals/kanoxo-palettes.nix`; every consumer derives from it:

| Consumer | How |
|----------|-----|
| kitty, ghostty, Sidra (`custom-theme.json`), mpv, kubecolor | Static themes generated from the palette at build time |
| nixvim, Noctalia bar (`custom_palette`), Hyprland borders, Noctalia fallback seed | Read `theme.variant` at eval time |
| bat, k9s, lazygit, vesktop (Discord), yazi, GTK 3/4 | Noctalia templates render the active kanoxo custom palette (see `programs.noctalia.settings.theme.templates` for the enabled `builtin_ids`/`community_ids`) |
| opencode, herdr | Follow the terminal via their `System`/`terminal` themes — no config needed |

### Home Manager modules (`flake.homeManagerModules.*`)

All HM feature modules are exported for reuse by other flakes. Add them to `home-manager.sharedModules` or `home-manager.users.<name>`:

| Module | What it provides |
|--------|-----------------|
| `homeManagerModules.bars` / `.bars.noctalia` | Noctalia shell bar + theme generators (bat, k9s, lazygit, tmux, kitty-disable, kanoxo palettes) |
| `homeManagerModules.desktops` / `.desktops.hyprland` | Hyprland (Lua config); monitors from `osConfig.host` with standalone fallbacks |
| `homeManagerModules.devtooling` | git, go, herdr, kubernetes (+kubecolor), nixvim (kanoxo), rust, tmux |
| `homeManagerModules.shelltools` | atuin, bat, direnv, fish, fzf, yazi, zoxide, zsh (`ff` alias = microfetch) |
| `homeManagerModules.filemanagers` | luciole (default browser + portal picker), nemo |
| `homeManagerModules.terminals` | kitty + ghostty (static kanoxo themes) |
| `homeManagerModules.theme` | The `theme.variant` option |
| `homeManagerModules.sidra` | Sidra Apple Music client + kanoxo `custom-theme.json` |
| `homeManagerModules.mpv` | mpv with kanoxo colors |
| `homeManagerModules.gtk` | GTK base (adw-gtk3-dark), Kanagawa icons, dark scheme, Hack font (colors via Noctalia templates) |
| `homeManagerModules.flameshot` | Screenshot tool (SUPER+S → `flameshot gui`) |

> **Note:** only `desktops.hyprland` reads `osConfig.host.*` (monitors); every other module evaluates standalone. When used as a NixOS module, `osConfig` is always available.

> **Note:** `nix flake show` displays `homeManagerModules: unknown` — this is expected; `homeManagerModules` is not a standard flake output type that nix knows how to introspect. The modules are accessible and functional. Verify with: `nix eval .#homeManagerModules --apply builtins.attrNames`

### Module pattern

Every feature module follows this structure:

```nix
{ lib, config, ... }: {
  options.MODULE.enable = lib.mkEnableOption "...";
  config = lib.mkMerge [
    { MODULE.enable = lib.mkDefault true; }
    (lib.mkIf config.MODULE.enable { ... })
  ];
}
```

Parent modules import sub-modules and enable them by default when the parent is enabled. Use `lib.mkMerge` (not `//`) for the conditional so self-references evaluate lazily.

### Flake-provided packages

Non-nixpkgs packages injected via `modules/hosts/env-packages.nix` (all resolved for `pkgs.stdenv.hostPlatform.system`):

| Input | Package |
|-------|---------|
| `zen-browser` | Browser |
| `helium` | Helium browser |
| `agenix` | Secret management CLI |
| `llm` | `opencode2` AI coding assistant, `herdr` |
| `wallpapers` | Wallpaper collection |
| `trigo` | File tree CLI (`trigo`) |
| `aphelion` | TUI for basic ops on NixOS microVMs connected to a hypervisor |
| `noctalia` | Noctalia shell (nixpkgs) |

### Secrets

Encrypted with [agenix](https://github.com/ryantm/agenix). Files in `secrets/` are `.age` blobs. `secrets/secrets.nix` declares which SSH public keys can decrypt each secret. Decryption requires the corresponding private key at runtime.
