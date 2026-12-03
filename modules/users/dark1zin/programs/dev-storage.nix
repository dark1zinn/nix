# Keep development caches and container storage on the data SSD instead of
# the system NVMe. Workspaces stay in ~/.repos.
{...}: {
  flake.nixosModules.dark1zin-dev-storage = _: let
    # btrfs subvolume on the SATA SSD (see hosts/midas/hardware.nix). If the
    # disk is missing, /mnt/data is a root-owned empty mount point, so tools
    # fail loudly instead of filling the NVMe.
    devRoot = "/mnt/data/dev";
  in {
    # Set through PAM so terminals, direnv shells and GUI apps all see them.
    environment.sessionVariables = {
      CARGO_HOME = "${devRoot}/cargo";
      SCCACHE_DIR = "${devRoot}/cache/sccache";
      BUN_INSTALL_CACHE_DIR = "${devRoot}/cache/bun";
      UV_CACHE_DIR = "${devRoot}/cache/uv";
      npm_config_cache = "${devRoot}/cache/npm";
      PLAYWRIGHT_BROWSERS_PATH = "${devRoot}/cache/ms-playwright";
    };

    # Rootless Podman images, containers and volumes.
    virtualisation.containers.storage.rootless.settings.storage.graphroot = "${devRoot}/containers/storage";
  };
}
