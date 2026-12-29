{ self }:

{ config, lib, pkgs, ... }:

let
  cfg = config.programs.quill;
in
{
  options.programs.quill = {
    enable = lib.mkEnableOption "Quill code editor";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "quill.packages.${pkgs.stdenv.hostPlatform.system}.default";
      description = "The Quill package to install.";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ cfg.package ];
  };
}
