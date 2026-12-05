{ config, lib, ... }:

(lib.mkIf config.misha.system.tailscale.enable { services.tailscale.enable = true; })
