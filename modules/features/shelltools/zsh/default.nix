{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    zsh.enable = lib.mkEnableOption "Enable zsh module";
  };

  config = lib.mkIf config.zsh.enable {
    programs.zsh = {
      enable = true;
      autocd = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      initContent = ''
        source <(kubectl completion zsh)
        source "$(fzf-share)/key-bindings.zsh"
        source "$(fzf-share)/completion.zsh"
        source <(fzf --zsh)
        export GEMINI_API_KEY=$(cat ${config.age.secrets.gemini.path})
        export SSH_AUTH_SOCK=/home/franky/.bitwarden-ssh-agent.sock

        # Thin wrapper around the shared kanoxo prompt (../prompt.sh),
        # which emits zsh-ready output (width-safe %{...%} escapes).
        autoload -U add-zsh-hook
        _kanoxo_prompt() {
          local rc=$?
          PROMPT=$(bash ${config.home.homeDirectory}/.config/kanoxo/prompt.sh $rc)
        }
        add-zsh-hook precmd _kanoxo_prompt
      '';
      plugins = [
        {
          name = "vi-mode";
          src = pkgs.zsh-vi-mode;
          file = "share/zsh-vi-mode/zsh-vi-mode.plugin.zsh";
        }
      ];

      shellAliases = import ../aliases.nix;
      history = {
        expireDuplicatesFirst = true;
        ignoreSpace = true;
        save = 10000;
      };
    };
  };
}
