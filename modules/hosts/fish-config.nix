_: {
  nixosModules.fishConfig = _: {
    programs.fish = {
      enable = true;
      useBabelfish = true;
    };
  };
}
