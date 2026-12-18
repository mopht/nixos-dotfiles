{ inputs, lib, ... }:

{
  imports = [
    inputs.flake-parts.flakeModules.modules
  ];

  options.meta.username = lib.mkOption {
    type = lib.types.str;
    default = "mopht";
    description = "Primary desktop user and default NixOS host name.";
  };

  config = {
    systems = [ "x86_64-linux" ];
  };
}
