_: {
  flake.nixosModules.franktory =
    {
      pkgs,
      lib,
      ...
    }:
    {
      host = {
        greeter = "noctalia-greet";
        mainMonitor = {
          name = "eDP-1";
          width = "1920";
          height = "1080";
          refresh = "60";
        };
        secondaryMonitor = {
          name = "HDMI-A-2";
          width = "1920";
          height = "1080";
          refresh = "60";
        };
      };

      boot.kernelPackages = pkgs.linuxPackages_latest;

      networking = {
        hostName = "franktory";
        nameservers = [
          "192.168.0.2"
          "1.1.1.1"
        ];
        wireless.enable = lib.mkDefault false;
        networkmanager.enable = true;
      };

      services = {
        upower.enable = true;
        power-profiles-daemon.enable = true;
      };

      system.stateVersion = "24.11";
    };
}
