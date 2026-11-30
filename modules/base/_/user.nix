{
  lib,
  config,
  ...
}: let
  cfg = config.preferences;
in {
  options.preferences = {
    user.name = lib.mkOption {
      type = lib.types.str;
      default = "dark1zin";
      description = "Primary user account name.";
    };

    # Plain strings on purpose: flake-relative Nix paths are copied into the
    # store, which would break mutable out-of-store symlinks.
    flakePath = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.user.name}/nixos";
      defaultText = lib.literalExpression ''"/home/''${config.preferences.user.name}/nixos"'';
      description = "Absolute path of the mutable flake checkout.";
    };

    user.assetsRoot = lib.mkOption {
      type = lib.types.str;
      default = "${cfg.flakePath}/modules/users/${cfg.user.name}/assets";
      defaultText = lib.literalExpression ''"''${config.preferences.flakePath}/modules/users/''${config.preferences.user.name}/assets"'';
      description = "Absolute path of the user's assets, targeted by out-of-store symlinks.";
    };
  };
}
