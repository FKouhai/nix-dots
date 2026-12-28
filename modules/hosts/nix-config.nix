_: {
  nixosModules.nixConfig = _: {
    nix = {
      settings = {
        substituters = [
          "https://cache.fkouhailabs.net/nix-cache"
          "https://nix-community.cachix.org/"
          "https://cache.nixos.org/"
          "https://cache.numtide.com"
          "https://cache.lantian.pub/lantian"
          "https://noctalia.cachix.org"
        ];

        trusted-public-keys = [
          "circus-1:agt2bH8qL7nOXFh1RwCh3QGgGwVQkH235fKs+h09kNo="
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
          "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
          "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
        ];

        experimental-features = [
          "nix-command"
          "flakes"
        ];

        trusted-users = [
          "root"
          "franky"
          "@wheel"
        ];

      };

      optimise.automatic = true;

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 3d";
      };

      distributedBuilds = true;

      buildMachines = [
        {
          hostName = "vulkan.fkouhailabs.net";
          system = "aarch64-linux";
          sshUser = "nixos";
          maxJobs = 1;
          supportedFeatures = [ "big-parallel" ];
        }
      ];

    };
  };
}
