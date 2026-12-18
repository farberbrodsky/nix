{
  misha-gram = {
    home = {
      home.username = "misha";
      home.homeDirectory = "/home/misha";
    };
    system = {
      imports = [ ./hardware-configuration/misha-gram.nix ];
      networking.hostName = "misha-gram";
    };
    # From: options.nix
    misha = {
      desktop.enable = true;
      desktop.autologin.enable = true;
      desktop.laptop.enable = true;
      desktop.personal.enable = true;
      desktop.gaming.enable = true;
      desktop.gaming.minecraft.enable = true;
      desktop.office.enable = true;
      system.btrfsImpermanence.enable = true;
      system.btrfsImpermanence.mainUser.hashedPasswordFile = "/persist/passwords/misha";
      system.nix-ld.enable = true;
      system.tailscale.enable = true;
      system.libvirt.enable = true;
      system.libvirt.virt-manager.enable = true;
      shell.llms.enable = true;
      shell.llms.codex.enable = true;
      shell.lsp = {
        rust = true;
        java = true;
        nix = true;
        clangd = true;
        shell = true;
        zig = true;
        python = true;
      };
    };
  };
  vps = {
    home = {
      home.username = "user";
      home.homeDirectory = "/home/user";
    };
    misha = {
      flake.dir = "/home/user/nix";
      shell.llms.enable = true;
      shell.llms.chromeDevtoolsMcp.enable = false;
      shell.lsp = {
        nix = true;
        shell = true;
        python = true;
      };
    };
  };
}
