{
  nixConfig = {

    extra-substituters = [
      "https://nix-community.cachix.org/"
      "https://cache.nixos.org/"
      "https://cache.numtide.com"
      "https://cache.lantian.pub/lantian"
      "https://noctalia.cachix.org"
    ];

    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    import-tree.url = "github:vic/import-tree";
    luciole.url = "github:noctalia-dev/luciole/cachix";
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    aphelion = {
      url = "github:FKouhai/aphelion";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    frostvim = {
      url = "github:FKouhai/frostvim";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nixvim.follows = "nixvim";
    };
    kanoxo = {
      url = "github:FKouhai/kanoxo-colorscheme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    helium = {
      url = "github:FKouhai/helium2nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm.url = "github:numtide/llm-agents.nix";

    trigo = {
      url = "github:FKouhai/trigo";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel";
    neovim-nightly-overlay.url = "github:nix-community/neovim-nightly-overlay";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    wallpapers = {
      url = "github:FKouhai/Kanagawa-wallpapers";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{ import-tree, nixpkgs, ... }:
    let
      lib = nixpkgs.lib;
      inherit (inputs) self;
      files =
        (import-tree.map import).leaves ./modules/hosts
        ++ (import-tree.map import).leaves ./modules/services
        ++ (import-tree.map import).leaves ./modules/flake;
      mods = map (m: m { inherit lib inputs self; }) files;
    in
    lib.foldl' lib.recursiveUpdate { } mods;
}
