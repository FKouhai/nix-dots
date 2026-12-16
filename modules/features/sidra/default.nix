{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
let
  kanoxo = import ../terminals/kanoxo-palettes.nix;
  p = kanoxo.palettes.${config.theme.variant};

  mkSidraTheme = palette: {
    dark = {
      base = palette.bg;
      mantle = palette.bg_dim;
      crust = palette.bg_dark;
      surface0 = palette.bg_float;
      surface1 = palette.bg_sel;
      surface2 = palette.border;
      overlay = palette.fg_dark;
      text = palette.fg;
      subtext1 = palette.fg_dim;
      subtext0 = palette.fg_dim;
      accent = palette.blue;
      accentHover = palette.blue_br;
    };
  };
in
{
  options.sidra.enable = lib.mkEnableOption "Enable Sidra Apple Music client with kanoxo theme";

  config = lib.mkMerge [
    { sidra.enable = lib.mkDefault true; }
    (lib.mkIf config.sidra.enable {
      home.packages = [
        inputs.sidra.packages.${pkgs.stdenv.hostPlatform.system}.sidra
      ];

      xdg.configFile."Sidra/custom-theme.json".text = builtins.toJSON (mkSidraTheme p);
    })
  ];
}
