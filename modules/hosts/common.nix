_: {
  flake.nixosModules.common =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      nixpkgs.config.allowUnfree = true;
      nixpkgs.overlays = [ inputs.kanoxo.overlays.default ];

      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      networking.search = [ "universe.home" ];

      time.timeZone = "Europe/Madrid";
      i18n.defaultLocale = "en_US.UTF-8";
      i18n.extraLocaleSettings = {
        LC_ADDRESS = "es_ES.UTF-8";
        LC_IDENTIFICATION = "es_ES.UTF-8";
        LC_MEASUREMENT = "es_ES.UTF-8";
        LC_MONETARY = "es_ES.UTF-8";
        LC_NAME = "es_ES.UTF-8";
        LC_NUMERIC = "es_ES.UTF-8";
        LC_PAPER = "es_ES.UTF-8";
        LC_TELEPHONE = "es_ES.UTF-8";
        LC_TIME = "es_ES.UTF-8";
      };

      services = {
        blueman.enable = true;
        fwupd.enable = true;
        tailscale.enable = true;
        openssh = {
          enable = true;
          settings = {
            UseDns = false;
            PasswordAuthentication = true;
          };
        };
        pipewire = {
          enable = true;
          alsa.enable = true;
          alsa.support32Bit = true;
          pulse.enable = true;
          wireplumber.enable = true;
        };
        xserver = {
          enable = false;
          xkb = {
            layout = "us";
            variant = "";
          };
        };
      };

      programs = {
        zsh.enable = true;
        nh.enable = true;
        hyprland = {
          enable = true;
          xwayland.enable = true;
        };
      };

      security.rtkit.enable = true;

      fonts = {
        packages = [
          pkgs.nerd-fonts.hack
          pkgs.noto-fonts-cjk-sans
        ];
        fontconfig.defaultFonts = {
          sansSerif = [
            "DejaVu Sans"
            "Noto Sans CJK JP"
          ];
          serif = [
            "DejaVu Serif"
            "Noto Serif CJK JP"
          ];
          monospace = [
            "DejaVu Sans Mono"
            "Noto Sans Mono CJK JP"
          ];
        };
      };

      users = {
        defaultUserShell = pkgs.fish;
        users.franky = {
          isNormalUser = true;
          description = "franky";
          extraGroups = [
            "networkmanager"
            "wheel"
            "plugdev"
          ];
        };
      };
    };
}
