{
  lib,
  config,
  inputs,
  pkgs,
  osConfig,
  ...
}:
{
  options = {
    nixvim.enable = lib.mkEnableOption "Enable nixvim module";
  };

  config = lib.mkIf config.nixvim.enable {
    programs.nixvim = {
      enable = true;
      # Use host (system) pkgs instead of nixvim's pinned nixpkgs.
      # nixvim's pin is at 0.12.5; system pkgs is at 0.12.6 (same as
      # frostvim's standalone build). Without this, frostvim's
      # `package = pkgs.neovim-unwrapped` resolves against the old pin.
      # NOTE: do NOT set programs.nixvim.nixpkgs.config/overlays with this;
      # assertions require them empty. Global allowUnfree + kanoxo overlay
      # are already set in modules/hosts/kraken/configuration.nix.
      nixpkgs.useGlobalPackages = true;
      imports = [
        inputs.frostvim.nixvimModules.base
        inputs.frostvim.nixvimModules.blink
        inputs.frostvim.nixvimModules.clipboard-image
        inputs.frostvim.nixvimModules.dashboard
        inputs.frostvim.nixvimModules.git
        inputs.frostvim.nixvimModules.go
        inputs.frostvim.nixvimModules.images
        inputs.frostvim.nixvimModules.lint
        inputs.frostvim.nixvimModules.lsp
        inputs.frostvim.nixvimModules.lualine
        inputs.frostvim.nixvimModules.luasnip
        inputs.frostvim.nixvimModules.markdown-preview
        inputs.frostvim.nixvimModules.mini
        inputs.frostvim.nixvimModules.noice
        inputs.frostvim.nixvimModules.oil
        inputs.frostvim.nixvimModules.presence
        inputs.frostvim.nixvimModules.quicker
        inputs.frostvim.nixvimModules.snacks
        inputs.frostvim.nixvimModules.telekasten
        inputs.frostvim.nixvimModules.tree-sitter
        inputs.frostvim.nixvimModules.trouble
        inputs.frostvim.nixvimModules.web-devicons
        inputs.frostvim.nixvimModules.which-key
        inputs.frostvim.nixvimModules.kanoxo
      ];

      kanoxo = {
        enable = true;
        variant = "wave";
        transparent = true;
        terminalColors = true;
      };
      # WORKAROUND 2026-12-01: pkgs.hadolint 2.15.1 is currently broken on
      # nixos-unstable. Its Haskell dep language-docker-16.0.0 requires
      # time >=1.12.2 && <1.14, but GHC 9.12.4 ships time-1.14, so configure
      # fails with [Cabal-8010]. frostvim's lint module unconditionally adds
      # pkgs.hadolint to extraPackages. Force it out until upstream fixes the
      # bound; keep revive + tflint so Go/Terraform linting still works.
      # TODO: drop this once `nix build .#nixosConfigurations.kraken.pkgs.hadolint` succeeds again.
      extraPackages = lib.mkForce (
        with pkgs;
        [
          revive
          tflint
        ]
      );
      keymaps = [
        {
          mode = "n";
          key = "<leader>nv";
          action = ":vertical new <CR>";

        }
        {
          mode = "n";
          key = "<leader>nh";
          action = ":horizontal new <CR>";

        }
        {
          mode = "n";
          key = "<leader>pb";
          action = ":bprev <CR>";

        }
        {
          mode = "n";
          key = "<leader>pn";
          action = ":bnext <CR>";

        }
        {
          mode = "t";
          action = "<C-\\><C-n>:wincmd h<CR>";
          key = "<c-h>";
          options = {
            noremap = true;
            silent = true;
          };
        }
        {
          mode = "t";
          action = "<C-\\><C-n>:wincmd l<CR>";
          key = "<c-l>";
          options = {
            noremap = true;
            silent = true;
          };
        }
        {
          mode = "t";
          action = "<C-\\><C-n>:wincmd j<CR>";
          key = "<c-j>";
          options = {
            noremap = true;
            silent = true;
          };
        }
        {
          mode = "t";
          action = "<C-\\><C-n>:wincmd k<CR>";
          key = "<c-k>";
          options = {
            noremap = true;
            silent = true;
          };
        }
      ];

      plugins = {
        # hadolint binary is unavailable (see extraPackages workaround above),
        # so disable the dockerfile linter entry that frostvim sets.
        lint.lintersByFt.dockerfile = lib.mkForce [ ];
        lsp.servers.nixd.settings =
          let
            flake = ''(builtins.getFlake "${inputs.self}")'';
          in
          {
            nixpkgs.expr = "import ${flake}.inputs.nixpkgs {}";
            nixos.expr = "${flake}.nixosConfigurations.${osConfig.networking.hostName}.options";
          };
      };
    };
  };
}
