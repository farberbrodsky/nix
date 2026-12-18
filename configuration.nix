# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./options.nix
    ./system/btrfs-impermanence.nix
    ./system/containers.nix
    ./system/desktop.nix
    ./system/fonts.nix
    ./system/gaming.nix
    ./system/flake-utils.nix
    ./system/nix-ld.nix
    ./system/tailscale.nix
    ./system/virtualization.nix
    inputs.impermanence.nixosModules.impermanence
  ];

  nixpkgs = {
    overlays = [
      inputs.self.overlays.additions
      inputs.self.overlays.modifications
    ];
    config.allowUnfree = true;
  };

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # from flake-utils.nix
  nix.generateNixPathFromInputs = true;
  nix.generateRegistryFromInputs = true;
  nix.linkInputs = true;

  environment.systemPackages = with pkgs; [
    vim
    neovim
    wget
    killall
    distrobox
    htop
    man-pages
    man-pages-posix
    lsof
  ];

  programs.git = {
    enable = true;
    config = {
      safe.directory = config.misha.flake.dir;
    };
  };

  documentation.dev.enable = true;

  environment.variables.EDITOR = "nvim";

  networking.networkmanager.enable = true;
  systemd.services.NetworkManager-wait-online.enable = false;

  # Set your time zone.
  time.timeZone = "Asia/Jerusalem";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable ‘sudo’ for the user.
  misha.system.user.extraGroups = [ "wheel" ];

  users.users.misha = {
    isNormalUser = true;
    extraGroups = config.misha.system.user.extraGroups;
    # packages = with pkgs; [
    #   tree
    # ];
    uid = config.misha.uid;
    group = "misha";
    subGidRanges = [
      {
        count = 65536;
        startGid = 100000;
      }
    ];
    subUidRanges = [
      {
        count = 65536;
        startUid = 100000;
      }
    ];
    # impermanence support
    # file exists: assertion in btrfs-impermanence.nix
    hashedPasswordFile = lib.mkIf config.misha.system.btrfsImpermanence.enable config.misha.system.btrfsImpermanence.mainUser.hashedPasswordFile;
  };
  # impermanence support
  users.mutableUsers = !config.misha.system.btrfsImpermanence.enable;

  users.groups.misha = {
    gid = 1000;
  };

  # fix for xdg-document-portal.service
  programs.fuse.enable = true;

  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;

  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ 22 ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "25.05"; # Did you read the comment?
}
