{
  lib,
  config,
  ...
}:
let
  kanoxo = import ../terminals/kanoxo-palettes.nix;
  p = kanoxo.palettes.${config.theme.variant};
in
{
  options.mpv.enable = lib.mkEnableOption "Enable mpv with kanoxo colors";

  config = lib.mkMerge [
    { mpv.enable = lib.mkDefault true; }
    (lib.mkIf config.mpv.enable {
      programs.mpv = {
        enable = true;
        config = {
          border-background = p.bg_dark;
          sub-color = p.fg;
          sub-border-color = p.bg_dark;
          osd-color = p.fg;
          osd-border-color = p.bg_dark;
        };
      };
    })
  ];
}
