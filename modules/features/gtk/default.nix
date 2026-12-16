{
  pkgs,
  lib,
  config,
  ...
}:
{
  options.gtk-conf.enable = lib.mkEnableOption "Enable gtk module";

  config = lib.mkMerge [
    { gtk-conf.enable = lib.mkDefault true; }
    (lib.mkIf config.gtk-conf.enable {
      gtk = {
        enable = true;
        iconTheme = {
          package = pkgs.kanagawa-icon-theme;
          name = "Kanagawa";
        };
        gtk3.theme = {
          package = pkgs.adw-gtk3;
          name = "adw-gtk3-dark";
        };
        colorScheme = "dark";
        gtk4.theme = null;
        font = {
          name = "Hack Nerd Font";
          size = 10;
        };
      };
    })
  ];
}
