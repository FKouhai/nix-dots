# Aliases shared by the fish and zsh modules. Shell-specific extras stay in
# each shell's own `shellAliases` merged on top of this set.
{
  ll = "ls -lh --color=auto -F";
  cat = "bat";
  ff = "microfetch";
  ns = "nix-search-tv print | fzf --preview 'nix-search-tv preview {}' --scheme history";
  hms = "home-manager switch";
  k = "kubectl";
  fzfcheckout = "git branch | fzf | xargs git checkout";
  rebuild = "nh os switch ~/.config/home-manager";
  upgrade = "nh os switch ~/.config/home-manager --update";
  cleanup = "nh clean all -v";
  oc = "opencode";
}
