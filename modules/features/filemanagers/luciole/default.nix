{
  inputs,
  lib,
  config,
  ...
}:
{
  imports = [ inputs.luciole.homeModules.default ];

  options = {
    filemanagers.luciole.enable = lib.mkEnableOption "Enable luciole file manager";
  };

  config = lib.mkIf config.filemanagers.luciole.enable {
    programs.luciole = {
      enable = true;
      settings = {
        browser = {
          view_mode = "grid";
          show_hidden = false;
        };
      };
    };

  };
}
