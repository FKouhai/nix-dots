{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    fish.enable = lib.mkEnableOption "Enable fish module";
  };

  config = lib.mkIf config.fish.enable {
    programs.fish = {
      enable = true;
      shellInit = ''
        set -U fish_term24bit 1
        set -gx SSH_AUTH_SOCK /home/franky/.bitwarden-ssh-agent.sock
        fish_vi_key_bindings
        function last_history_item; echo $history[1]; end
        export GEMINI_API_KEY=$(cat {$XDG_RUNTIME_DIR}/agenix/gemini)
        for line in (cat $XDG_RUNTIME_DIR/agenix/grafana)
          export $line
        end
        abbr -a !! --position anywhere --function last_history_item
      '';

      shellAliases =
        (import ../aliases.nix)
        // {
          # Fish-native command substitution; the zsh-style $(...) form
          # does not work in fish.
          seshc = "sesh connect (sesh list -i | gum filter --limit 1 --placeholder 'Pick a sesh' --prompt='⚡')";
        };

      # Thin wrapper around the shared kanoxo prompt (../prompt.sh).
      # The script emits zsh-safe output, so strip the %{...%} markers
      # and un-double %% back to %.
      functions = {
        fish_prompt = "bash ${config.home.homeDirectory}/.config/kanoxo/prompt.sh $status | string replace -a '%{' '' | string replace -a '%}' '' | string replace -a '%%' '%'";
      };
    };
  };
}
