{
  config,
  inputs,
  hostname,
  ...
}:
{
  imports = [ inputs.optnix.homeModules.optnix ];
  programs.optnix = {
    enable = true;
    settings = {
      scopes = {
        home-manager = {
          description = "home-manager configuration for this system";
          options-list-cmd = ''
            nix eval "${config.misha.flake.dir}#homeConfigurations.${config.home.username}@${hostname}" --json --apply 'input: let
              inherit (input) options pkgs;

              optionsList = builtins.filter
                (v: v.visible && !v.internal)
                (pkgs.lib.optionAttrSetToDocList options);
            in
              optionsList'
          '';
          # options-list-file = optnixLib.mkOptionsList {
          #   inherit options;
          #   transform = o:
          #     o
          #     // {
          #       name = lib.removePrefix "home-manager.users.${config.home.username}." o.name;
          #     };
          # };
          evaluator = "nix eval ${config.misha.flake.dir}#homeConfigurations.${config.home.username}@${hostname}.config.{{ .Option }}";
        };
        nixos = {
          description = "nixos flake configuration for this system";
          options-list-cmd = ''
            nix eval "${config.misha.flake.dir}#nixosConfigurations.${hostname}" --json --apply 'input: let
              inherit (input) options pkgs;

              optionsList = builtins.filter
                (v: v.visible && !v.internal)
                (pkgs.lib.optionAttrSetToDocList options);
            in
              optionsList'
          '';
          evaluator = "nix eval ${config.misha.flake.dir}#nixosConfigurations.${hostname}.config.{{ .Option }}";
        };
      };
    };
  };
}
