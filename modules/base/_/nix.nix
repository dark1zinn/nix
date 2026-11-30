{
  inputs,
  pkgs,
  config,
  ...
}: {
  imports = [
    inputs.nix-index-database.nixosModules.nix-index
  ];

  programs.nix-index-database.comma.enable = true;

  programs.direnv = {
    enable = true;
    silent = false;
    loadInNixShell = true;
    direnvrcExtra = "";
    nix-direnv.enable = true;
  };

  nix.settings = {
    experimental-features = ["nix-command" "flakes"];
    # Declared system-wide so the daemon uses them without trusting users.
    extra-substituters = [
      "https://nix-community.cachix.org"
      "https://cache.numtide.com"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
    ];
  };
  programs.nix-ld.enable = true;

  # Rebuild helper: `nh os switch` shows a diff and uses this checkout.
  programs.nh = {
    enable = true;
    flake = config.preferences.flakePath;
  };

  # System builds (nixos-rebuild, environment.systemPackages, HM useGlobalPkgs).
  nixpkgs.config.allowUnfree = true;

  # Ad-hoc nix-shell / nix-env / nix-build — they do not read NixOS config.
  environment.variables.NIXPKGS_ALLOW_UNFREE = "1";

  environment.systemPackages = with pkgs; [
    nil
    nixd
    statix
    alejandra
    manix
    nix-inspect
  ];
}
