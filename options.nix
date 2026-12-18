{
  config,
  my-utils,
  lib,
  ...
}:

{
  options.misha =
    with lib;
    let
      desktopDefault = my-utils.mkDefaultEnableOption config.misha.desktop.enable;
      desktopPersonalDefault = my-utils.mkDefaultEnableOption config.misha.desktop.personal.enable;
    in
    {
      uid = mkOption {
        default = 1000;
        type = lib.types.int;
      };

      # Where this flake lives. Used by the generated helper scripts and aliases.
      flake.dir = mkOption {
        default = "/persist/nix";
        type = lib.types.str;
      };

      # Checkout of updog used by M-up.
      updog.dir = mkOption {
        default = "/home/misha/code/updog";
        type = lib.types.str;
      };

      # Normal desktop stuff
      desktop.enable = mkEnableOption "desktop";
      desktop.laptop.enable = mkEnableOption "laptop";

      # Whether to do auto-login. Intended for systems with disk encryption.
      desktop.autologin.enable = mkEnableOption "autologin";
      # Username for auto-login
      desktop.autologin.user = mkOption {
        default = "misha";
        type = lib.types.str;
      };

      # Things that require personal credentials
      desktop.personal.enable = mkEnableOption "desktop";

      # Gamer moment
      desktop.gaming.enable = mkEnableOption "gaming";
      desktop.gaming.minecraft.enable = mkEnableOption "minecraft";

      desktop.office.enable = mkEnableOption "office";

      # To add keyboard shortcuts to sway
      desktop.keyboardShortcutsMod = mkOption {
        type = lib.types.str;
        default = "";
      };
      desktop.keyboardShortcuts = mkOption {
        type = lib.types.attrsOf lib.types.str;
        default = { };
      };

      desktop.default.browser = mkOption {
        default = "firefox.desktop";
        example = true;
        description = "pick your poison";
        type = lib.types.str;
      };

      desktop.swaylock.enable = desktopDefault "swaylock";

      desktopApps.chromium.enable = desktopDefault "chromium";
      desktopApps.spotify.enable = desktopPersonalDefault "spotify";
      desktopApps.inkscape.enable = desktopPersonalDefault "inkscape";
      desktopApps.keepassxc.enable = desktopPersonalDefault "keepassxc";

      shell.llms.enable = desktopDefault "llms";
      shell.llms.codex.enable = mkEnableOption "OpenAI Codex CLI";
      shell.llms.chromeDevtoolsMcp.enable = mkOption {
        default = true;
        description = "Whether to enable the chrome-devtools MCP server for pi.";
        type = lib.types.bool;
      };

      syncthing.enable = desktopPersonalDefault "syncthing";

      system.btrfsImpermanence.enable = mkEnableOption "btrfs impermanence";
      system.btrfsImpermanence.mainUser.hashedPasswordFile = mkOption {
        default = null;
        type = lib.types.str;
      };

      system.user.extraGroups = mkOption {
        default = [ ];
        type = lib.types.listOf lib.types.str;
      };

      system.nix-ld.enable = mkEnableOption "nix-ld";
      system.tailscale.enable = mkEnableOption "tailscale";
      system.libvirt.enable = mkEnableOption "libvirtd";
      system.libvirt.virt-manager.enable = mkEnableOption "virt-manager";

      shell.lsp.rust = mkEnableOption "rust LSP";
      shell.lsp.java = mkEnableOption "java LSP";
      shell.lsp.nix = mkEnableOption "nix LSP";
      shell.lsp.clangd = mkEnableOption "clangd LSP";
      shell.lsp.shell = mkEnableOption "shellcheck/shfmt LSP";
      shell.lsp.zig = mkEnableOption "zig LSP (uses the project's zls, does not install it)";
      shell.lsp.python = mkEnableOption "python LSP";
    };
}
