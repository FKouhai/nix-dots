{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    filemanagers.nemo.enable = lib.mkEnableOption "Enable nemo file manager";
  };

  config = lib.mkIf config.filemanagers.nemo.enable {
    home.packages = [
      (pkgs.nemo-with-extensions.override {
        extensions = with pkgs; [
          nemo-preview
          nemo-seahorse
        ];
      })
      pkgs.file-roller
      pkgs.ffmpegthumbnailer # video + audio covers
      pkgs.evince # pdf, postscript, djvu, tiff, xps, comics
      pkgs.gnome-epub-thumbnailer # epub + mobi
    ];

  };
}
