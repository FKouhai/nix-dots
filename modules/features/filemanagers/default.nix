{ lib, config, ... }:
{
  imports = [
    ./nemo
    ./luciole
  ];

  options = {
    filemanagers.enable = lib.mkEnableOption "Enable file managers module";
  };

  config = lib.mkMerge [
    {
      filemanagers.enable = lib.mkDefault true;
    }
    (lib.mkIf config.filemanagers.enable {
      filemanagers.nemo.enable = lib.mkDefault false;
      filemanagers.luciole.enable = lib.mkDefault true;
    })
  ];
}
