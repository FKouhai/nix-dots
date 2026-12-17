{
  lib,
  pkgs,
  osConfig ? { },
  config,
  inputs,
  ...
}:
{
  options = {
    hypr.enable = lib.mkEnableOption "Enable hypr module";
  };
  config = lib.mkIf config.hypr.enable (
    let
      recordPlayerSrc = "alsa_input.usb-BurrBrown_from_Texas_Instruments_USB_AUDIO_CODEC-00.analog-stereo";
      recordPlayerLoopback = pkgs.writeShellApplication {
        name = "record-player-loopback";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnugrep
          pkgs.pipewire
        ];
        text = ''
          # Wait for the record-player source to appear (boot/replug)
          while ! pw-dump 2>/dev/null | grep -q "\"node.name\": \"${recordPlayerSrc}\""; do
            sleep 2
          done
          exec pw-loopback -n record-player -C ${recordPlayerSrc}
        '';
      };
      isKraken =
        osConfig ? networking && osConfig.networking ? hostName && osConfig.networking.hostName == "kraken";
      hasHost = osConfig ? host && osConfig.host ? mainMonitor;
      cfg = config.desktops.hyprland;
      bar = "noctalia";
      mainMonitor =
        if cfg.monitors != null && cfg.monitors.main.name != "" then
          cfg.monitors.main
        else if hasHost then
          osConfig.host.mainMonitor
        else
          {
            name = "";
            width = "1920";
            height = "1080";
            refresh = "60";
          };
      secondaryMonitor =
        if cfg.monitors != null && cfg.monitors.secondary.name != "" then
          cfg.monitors.secondary
        else if hasHost then
          osConfig.host.secondaryMonitor
        else
          {
            name = "";
            width = "1920";
            height = "1080";
            refresh = "60";
          };
    in
    {
      home.packages = [
        pkgs.hyprsunset
      ];

      home.file.".config/hypr/icc/GS27QA.icm".source = ./assets/GS27QA.icm;
      dbus.packages = [
        # pkgs.gcr
        pkgs.gnome-settings-daemon
        pkgs.libsecret
      ];

      wayland.windowManager.hyprland = {
        enable = true;
        configType = "lua";
        portalPackage = pkgs.xdg-desktop-portal-hyprland;

        extraConfig =
          let
            execOnce = [
              "hyprsunset &"
            ]
            ++ [ "wl-paste --watch cliphist store &" ];
          in
          ''
            hl.on("hyprland.start", function()
            ${lib.concatMapStrings (cmd: "  hl.exec_cmd(\"${cmd}\")\n") execOnce}end)
          '';

        settings =
          let
            # Kanoxo base16 slots (mirrors the scheme previously generated
            # by stylix from kanoxo-palettes.nix + theme.variant).
            c =
              let
                p = (import ../../terminals/kanoxo-palettes.nix).palettes.${config.theme.variant};
                strip = color: lib.removePrefix "#" color;
              in
              {
                base00 = strip p.bg;
                base03 = strip p.fg_dark;
                base05 = strip p.fg;
                base0C = strip p.teal;
                base0D = strip p.blue;
              };
            rgb = color: "rgb(${color})";
            rgba = color: alpha: "rgba(${color}${alpha})";
          in
          lib.foldl' lib.recursiveUpdate
            {
              config = {
                input = {
                  kb_layout = "us";
                  kb_variant = "altgr-intl";
                  touchpad = {
                    clickfinger_behavior = true;
                    natural_scroll = true;
                  };
                };
                general = {
                  "col.active_border" = rgb c.base0D;
                  "col.inactive_border" = rgb c.base03;
                };
                decoration.shadow.color = rgba c.base00 "99";
                misc.background_color = rgb c.base00;
                group = {
                  "col.border_active" = rgb c.base0D;
                  "col.border_inactive" = rgb c.base03;
                  "col.border_locked_active" = rgb c.base0C;
                  groupbar = {
                    "col.active" = rgb c.base0D;
                    "col.inactive" = rgb c.base03;
                    text_color = rgb c.base05;
                  };
                };
              };

              monitor = [
                {
                  output = mainMonitor.name;
                  mode = "${mainMonitor.width}x${mainMonitor.height}@${mainMonitor.refresh}";
                  position = "0x0";
                  scale = 1;
                  cm = "srgb";
                  icc = "${config.home.homeDirectory}/.config/hypr/icc/GS27QA.icm";
                }
                {
                  output = secondaryMonitor.name;
                  mode = "${secondaryMonitor.width}x${secondaryMonitor.height}@${secondaryMonitor.refresh}";
                  position = "2560x0";
                  scale = 1;
                  cm = "srgb";
                  icc = "${config.home.homeDirectory}/.config/hypr/icc/GS27QA.icm";
                }
              ];

              env = [
                {
                  _args = [
                    "BROWSER"
                    "helium"
                  ];
                }
                {
                  _args = [
                    "XDG_CONFIG_HOME"
                    "/home/franky/.config"
                  ];
                }
                {
                  _args = [
                    "XDG_SESSION_TYPE"
                    "wayland"
                  ];
                }
                {
                  _args = [
                    "XCURSOR_SIZE"
                    "22"
                  ];
                }
                {
                  _args = [
                    "EDITOR"
                    "nvim"
                  ];
                }
                {
                  _args = [
                    "QT_STYLE_OVERRIDE"
                    ""
                  ];
                }
              ];
            }
            [
              (import ./config/general.nix)
              (import ./config/gestures.nix { inherit lib; })
              (import ./config/decoration.nix)
              (import ./config/animations.nix)
              (import ./config/windowrules.nix)
              (import ./config/bindings.nix {
                inherit lib;
              })
            ];
      };
    }
    // lib.optionalAttrs isKraken {
      systemd.user.services.record-player-loopback = {
        Unit = {
          Description = "Record player (PCM2900C) loopback to default sink";
          After = [
            "pipewire.service"
            "pipewire-pulse.service"
            "wireplumber.service"
          ];
          Wants = [
            "pipewire.service"
            "wireplumber.service"
          ];
        };
        Service = {
          ExecStart = "${lib.getExe recordPlayerLoopback}";
          Restart = "always";
          RestartSec = 2;
        };
        Install.WantedBy = [ "default.target" ];
      };
    }
  );
}
