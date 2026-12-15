_: {
  flake.nixosModules.filePicker =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      xdg.portal = {
        extraPortals = [
          pkgs.xdg-desktop-portal-termfilechooser
          inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        ];
        config.common."org.freedesktop.impl.portal.FileChooser" = [
          "luciole"
          "termfilechooser"
          "gtk"
        ];
      };
    };
}
