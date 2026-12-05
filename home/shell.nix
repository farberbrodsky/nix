{ config, pkgs, ... }:

{
  home.packages = with pkgs; [
    file
    unzip
    ripgrep
    gh
    python3
    jq
    tmux
    zoxide
    nurl
    python3Packages.markitdown
    eza
    squashfsTools
    btop
    bubblewrap
    gcc
    trash-cli
    zip
  ];
  programs.bash.enable = true;
  programs.bash.shellAliases = {
    "cfg" = "cd ${config.misha.flake.dir}";
    "l" = "eza";
  };
  programs.bash.initExtra = ''
    # Append a directory to PATH, but only if it exists and is not already there.
    # The check keeps PATH free of duplicates when shells are nested (tmux,
    # distrobox, subshells) since PATH is inherited from the parent shell.
    _path_add() {
      local dir="$1"
      [ -d "$dir" ] || return 0
      case ":$PATH:" in
        *":$dir:"*) ;;
        *) PATH="$PATH:$dir" ;;
      esac
    }
    # ~/.nix-profile/bin is missing inside distrobox containers.
    _path_add "$HOME/.local/bin"
    _path_add "$HOME/.npm-global/bin"
    _path_add "$HOME/.nix-profile/bin"
    unset -f _path_add
    command -v zoxide >/dev/null && eval "$(zoxide init bash)"
  ''
  + builtins.readFile ./dotfiles/bashprompt.sh;
  home.file.".gitstatus.sh".source = ./dotfiles/gitstatus.sh;
  services.ssh-agent.enable = true;
  programs.direnv = {
    enable = true;
    enableBashIntegration = true;
    nix-direnv.enable = true;
  };
  programs.lazyworktree = {
    enable = true;
    settings = {
      worktree_dir = "~/worktrees";
      auto_refresh = true;
      icon_set = "nerd-font-v3";
      theme = "gruvbox-light";
    };
  };
  programs.npm = {
    # includes nodejs
    enable = true;
    settings = {
      color = true;
      prefix = "${config.home.homeDirectory}/.npm-global";
    };
  };
}
