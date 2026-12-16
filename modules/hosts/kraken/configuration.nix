_: {
  flake.nixosModules.kraken =
    {
      pkgs,
      inputs,
      ...
    }:
    {
      nixpkgs.overlays = [
        inputs.nix-cachyos-kernel.overlays.pinned
      ];

      host = {
        greeter = "noctalia-greet";
        gpuType = "amd";
        mainMonitor = {
          name = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. GS27QA 24286B001135";
          width = "2560";
          height = "1440";
          refresh = "180";
        };
        secondaryMonitor = {
          name = "desc:GIGA-BYTE TECHNOLOGY CO. LTD. GS27QA 24286B001081";
          width = "2560";
          height = "1440";
          refresh = "144";
        };
      };

      boot = {
        kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
        plymouth.enable = true;
        extraModulePackages =
          let
            cachyKernel = pkgs.cachyosKernels.linuxPackages-cachyos-latest.kernel;
          in
          [
            # nixpkgs' r8125 used to install r8125.ko without a kmodigest sidecar
            # (r8125.ko.cer), which recent kernels' aggregateModules step expects
            # for every external module and failed with:
            #   cat: kernel/drivers/net/ethernet/realtek/r8125.ko.cer: No such file or directory
            # Upstream now installs via standard modules_install with
            # kernelModuleMakeFlags' cmd_sign=kmodigest, so the SIGN step already
            # emits r8125.ko.cer and no override is needed.
            (pkgs.linuxPackagesFor cachyKernel).r8125
          ];
        # r8169 incorrectly binds to the RTL8125 2.5GbE NIC; r8125 is the proper driver
        blacklistedKernelModules = [ "r8169" ];
        kernelModules = [ "r8125" ];
        kernelParams = [
          "nvme_core.default_ps_max_latency_us=0"
          "libata.force=4:norst"
        ];
      };

      boot.kernel.sysctl = {
        "net.core.netdev_max_backlog" = 5000;
        "net.core.netdev_budget" = 600;
        "net.core.netdev_budget_usecs" = 8000;
        "net.core.rps_sock_flow_entries" = 32768;
      };

      services.irqbalance.enable = true;

      systemd.services = {
        dhcpd.enable = false;
        rps-enp10s0 = {
          description = "Enable RPS for enp10s0";
          after = [ "network.target" ];
          wantedBy = [ "multi-user.target" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            ExecStart = "${pkgs.bash}/bin/bash -c 'echo ffff > /sys/class/net/enp10s0/queues/rx-0/rps_cpus && echo 2048 > /sys/class/net/enp10s0/queues/rx-0/rps_flow_cnt'";
          };
        };

      };

      networking = {
        firewall.allowedTCPPorts = [
          22
          10767
        ];
        useDHCP = false;
        hostName = "kraken";
        nameservers = [
          "192.168.0.2"
          "192.168.0.1"
        ];
        interfaces.enp10s0.ipv4.addresses = [
          {
            address = "192.168.0.38";
            prefixLength = 24;
          }
        ];
        defaultGateway = {
          address = "192.168.0.1";
          interface = "enp10s0";
        };
        networkmanager.enable = false;
      };

      services = {
        journald.settings.Journal.SystemMaxUse = "50M";
        pulseaudio.enable = false;
        gvfs.enable = true;
        openssh = {
          ports = [ 22 ];
          settings.X11Forwarding = false;
        };
        tailscale.useRoutingFeatures = "client";
        rpcbind.enable = true;
      };

      virtualisation = {
        docker.enable = true;
        libvirtd.enable = true;
      };

      hardware = {
        i2c.enable = true;
      };

      services.udev.extraRules =
        let
          aceHelper = pkgs.writeShellScript "sonos-ace-bt-helper" ''
            LOG=/tmp/sonos-ace-bt.log
            MAC=80:4A:F2:05:67:F3
            BT=${pkgs.bluez}/bin/bluetoothctl
            echo "$(date '+%F %T') event=$1" >> $LOG
            if [ "$1" = add ]; then
              $BT disconnect $MAC >> $LOG 2>&1 || true
            else
              (
                sleep 8
                $BT disconnect $MAC >> $LOG 2>&1 || true
                sleep 3
                for i in 1 2 3; do
                  $BT connect $MAC >> $LOG 2>&1 || true
                  sleep 6
                  $BT info $MAC 2>/dev/null | grep -q "Connected: yes" && break
                done
                echo "$(date '+%F %T') done" >> $LOG
              ) &
            fi
          '';
        in
        ''
          ACTION=="add", SUBSYSTEM=="usb", ENV{PRODUCT}=="483/5730/*", RUN+="${aceHelper} add"
          ACTION=="remove", SUBSYSTEM=="usb", ENV{PRODUCT}=="483/5730/*", RUN+="${aceHelper} remove"
        '';

      programs = {
        dconf.enable = true;
        steam.enable = true;
      };

      security.pam.services.gdm.enableGnomeKeyring = true;

      users.users.franky = {
        extraGroups = [
          "qemu-libvirtd"
          "libvirtd"
          "dialout"
          "audio"
          "disk"
          "docker"
          "i2c"
          "video"
        ];
        packages = with pkgs; [
          openssl
          nfs-utils
          wireguard-tools
        ];
      };

      system.stateVersion = "24.11";
    };
}
