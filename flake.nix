{
  nixConfig = {

    extra-substituters = [
      "https://nix-community.cachix.org/"
      "https://cache.nixos.org/"
      "https://cache.numtide.com"
      "https://cache.lantian.pub/lantian"
      "https://noctalia.cachix.org"
      "https://nix.wimpys.world"
    ];

    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
      "nix.wimpys.world-1:fphFHD2f+iEG5G81lFRgU84MB6N9ScHGFvB6D64tLmo="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    luciole.url = "github:noctalia-dev/luciole/cachix";
    nixvim.url = "github:nix-community/nixvim";
    aphelion.url = "github:FKouhai/aphelion";
    frostvim.url = "github:FKouhai/frostvim";
    kanoxo = {
      url = "github:FKouhai/kanoxo-colorscheme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:FKouhai/helium2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix.url = "github:ryantm/agenix";
    llm.url = "github:numtide/llm-agents.nix";
    trigo.url = "github:FKouhai/trigo";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser.url = "github:0xc000022070/zen-browser-flake";
    wallpapers = {
      url = "github:FKouhai/Kanagawa-wallpapers";
    };

    sidra.url = "github:wimpysworld/sidra/latest";
  };

  outputs =
    inputs@{ flake-parts, import-tree, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        (import-tree ./modules/hosts)
        (import-tree ./modules/services)
        (import-tree ./modules/flake-parts)
      ];
      systems = [ "x86_64-linux" ];
    };
}
