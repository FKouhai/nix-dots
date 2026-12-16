{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
{
  options = {
    kubernetes.enable = lib.mkEnableOption "Enable kubernetes option";
  };
  config = lib.mkIf config.kubernetes.enable {
    home.packages = with pkgs; [
      kubectl
      kubectx
      kubelogin-oidc
      (writeShellScriptBin "oidc-login" ''
        exec ${kubelogin-oidc}/bin/kubectl-oidc_login "$@"
      '')
    ];
    programs.k9s = {
      enable = true;
    };

    programs.kubecolor =
      let
        p = (import ../../terminals/kanoxo-palettes.nix).palettes.${config.theme.variant};
      in
      {
        enable = true;
        settings = {
          theme = {
            base = {
              info = p.blue;
              success = p.green;
              warning = p.yellow;
              danger = p.red;
            };
          };
        };
      };
  };
}
