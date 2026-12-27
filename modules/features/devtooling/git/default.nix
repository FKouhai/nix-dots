{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    git.enable = lib.mkEnableOption "Enable git module";
  };

  config = lib.mkIf config.git.enable {
    programs = {

      git = {
        enable = true;
        package = pkgs.git;
        signing.format = "ssh";
        settings = {
          user = {
            name = "FKouhai";
            email = "frandres00@gmail.com";
            signingkey = "~/.ssh/bw.pub";
          };

          credential."https://git.fkouhailabs.net" = {
            useHttpPath = true;
            helper = [
              ""
              "!gt auth git-credential --host https://git.fkouhailabs.net"
            ];
          };
          commit.gpgsign = true;
          gpg.format = "ssh";
          alias = {
            lg = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit";
          };
          signing = {
            key = "~/.ssh/bw.pub";
          };
        };
      };
      delta = {
        enable = true;
        options = {
          decorations = {
            commit-decoration-style = "bold yellow box ul";
            file-style = "bold yellow ul";
            file-decoration-style = "none";
            hunk-header-decoration-style = "yellow box";
          };
          interactive = {
            keep-plus-minus-markers = true;
          };
          features = "decorations";
        };
      };
      git-worktree-switcher.enable = true;
    };
  };
}
