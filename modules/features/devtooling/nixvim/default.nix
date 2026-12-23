{
  lib,
  config,
  inputs,
  pkgs,
  ...
}:
{
  options = {
    nixvim.enable = lib.mkEnableOption "Enable nixvim module";
  };

  config = lib.mkIf config.nixvim.enable {
    programs.nixvim = {
      enable = true;
      package =
        lib.mkForce
          inputs.neovim-nightly-overlay.packages.${pkgs.stdenv.hostPlatform.system}.default;
      nixpkgs.useGlobalPackages = true;
      imports = [
        inputs.frostvim.nixvimModules.base
        inputs.frostvim.nixvimModules.blink
        inputs.frostvim.nixvimModules.clipboard-image
        inputs.frostvim.nixvimModules.git
        inputs.frostvim.nixvimModules.go
        inputs.frostvim.nixvimModules.lint
        inputs.frostvim.nixvimModules.lsp
        inputs.frostvim.nixvimModules.lualine
        inputs.frostvim.nixvimModules.markdown-preview
        inputs.frostvim.nixvimModules.mini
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
        inputs.frostvim.nixvimModules.lzn
      ];

      kanoxo = {
        enable = true;
        variant = config.theme.variant;
        transparent = true;
        terminalColors = true;
      };
      extraConfigLuaPost = builtins.readFile ./project-picker.lua;
      keymaps = [
        {
          mode = "n";
          key = "<leader>op";
          action.__raw = "function() ProjectPicker.open() end";
          options = {
            desc = "Open project (Snacks picker, restore layout)";
            silent = true;
          };
        }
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
          key = "<leader>tp";
          action = ":tabprev <CR>";

        }
        {
          mode = "n";
          key = "<leader>tn";
          action = ":tabnext <CR>";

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
          mode = "n";
          key = "<leader>lsp";
          action = ":Git stash push<CR>";
          options = {
            desc = "Git stash push";
            silent = true;
          };
        }
        {
          mode = "n";
          key = "<leader>lsP";
          action = ":Git stash pop<CR>";
          options = {
            desc = "Git stash pop";
            silent = true;
          };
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
    };
  };
}
