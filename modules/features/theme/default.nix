{ lib, ... }:
{
  options.theme.variant = lib.mkOption {
    type = lib.types.enum [
      "dragon"
      "wave"
    ];
    default = "wave";
    description = "Kanoxo colorscheme variant used across terminals, editor, bar and app themes.";
  };
}
