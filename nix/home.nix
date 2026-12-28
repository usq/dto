{ config, ... }:
let
  dtoFile = relativePath:
    config.lib.file.mkOutOfStoreSymlink
      "${config.home.homeDirectory}/dto/${relativePath}";
in
{
  home.stateVersion = "26.11";

  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  home.file.".tmux.conf".source = dtoFile "tmux/.tmux.conf";
  home.file.".spacemacs".source = dtoFile "emacs/.spacemacs";
  home.file.".vimrc".source = dtoFile "vim/.vimrc";
  home.file.".zshrc".source = dtoFile "zsh/.zshrc";
}
