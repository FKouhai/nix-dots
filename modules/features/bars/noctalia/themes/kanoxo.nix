{
  lib,
  config,
  ...
}:
let
  # Mirrors modules/features/terminals/kanoxo-palettes.nix (HEAD e60e88d)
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

  wave = {
    bg = "#1c1c24";
    bg_sel = "#2a2740";
    border = "#3f3b5c";
    fg = "#dcd7ba";
    fg_dim = "#c8c4a0";
    fg_dark = "#76718d";
    red = "#e5486a";
    yellow = "#d9a656";
    green = "#5cc070";
    teal = "#3fd0c9";
    blue = "#80aaff";
    purple = "#b08cf0";
    red_br = "#f06080";
    green_br = "#72d888";
    yellow_br = "#e8bc6a";
    blue_br = "#9abcff";
    purple_br = "#c49cf8";
    teal_br = "#5fe0d8";
    white = "#dcd7ba";
    black = "#101014";
  };

  dragon = {
    bg = "#181616";
    bg_sel = "#2d2a2a";
    border = "#453b3b";
    fg = "#cac8c0";
    fg_dim = "#b8b4ac";
    fg_dark = "#7c6c6c";
    red = "#c07070";
    yellow = "#c4a882";
    green = "#8aaa8a";
    teal = "#6f9a8d";
    blue = "#8aa3b8";
    purple = "#9c8ec2";
    red_br = "#d48888";
    green_br = "#a3bfa3";
    yellow_br = "#d8bc98";
    blue_br = "#a3b8cc";
    purple_br = "#b3a6d4";
    teal_br = "#8ab5a8";
    white = "#cac8c0";
    black = "#0e0c0c";
  };
in
{
  options.bars.noctalia.themes.kanoxo.enable = lib.mkEnableOption "kanoxo static palettes for noctalia" // {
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
