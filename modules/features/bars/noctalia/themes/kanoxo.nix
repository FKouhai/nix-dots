{
  lib,
  config,
  ...
}:
let
  # Derives from modules/features/terminals/kanoxo-palettes.nix
  # mapped to Noctalia palette JSON v2
  # (https://docs.noctalia.dev/noctalia/theming/palette/).
  # Terminal ANSI slots follow kitty/ghostty: normal white = fg_dim,
  # bright black = fg_dark, bright white = fg.
  mkTerminal = p: {
    background = p.bg;
    foreground = p.fg;
    cursor = p.fg;
    cursor_text = p.bg;
    selection_bg = p.bg_sel;
    selection_fg = p.fg;
    normal = {
      black = p.black;
      red = p.red;
      green = p.green;
      yellow = p.yellow;
      blue = p.blue;
      magenta = p.purple;
      cyan = p.teal;
      white = p.fg_dim;
    };
    bright = {
      black = p.fg_dark;
      red = p.red_br;
      green = p.green_br;
      yellow = p.yellow_br;
      blue = p.blue_br;
      magenta = p.purple_br;
      cyan = p.teal_br;
      white = p.white;
    };
  };

  mkDark = p: {
    primary = p.blue;
    on_primary = p.black;
    secondary = p.purple;
    on_secondary = p.black;
    tertiary = p.teal;
    on_tertiary = p.black;
    error = p.red;
    on_error = p.black;
    surface = p.bg;
    on_surface = p.fg;
    surface_container = p.bg_sel;
    on_surface_variant = p.fg_dim;
    outline_variant = p.border;
    shadow = p.black;
    hover = p.border;
    on_hover = p.fg;
    terminal = mkTerminal p;
  };

  kanoxoPalettes = import ../../../terminals/kanoxo-palettes.nix;
  wave = kanoxoPalettes.palettes.wave;
  dragon = kanoxoPalettes.palettes.dragon;
in
{
  options.bars.noctalia.themes.kanoxo.enable =
    lib.mkEnableOption "kanoxo static palettes for noctalia"
    // {
      default = true;
    };

  config = lib.mkIf (config.bars.noctalia.enable && config.bars.noctalia.themes.kanoxo.enable) {
    programs.noctalia.customPalettes = {
      "kanoxo-wave" = {
        version = 2;
        base = "kanoxo";
        dark = mkDark wave;
      };
      "kanoxo-dragon" = {
        version = 2;
        base = "kanoxo";
        dark = mkDark dragon;
      };
    };
  };
}
