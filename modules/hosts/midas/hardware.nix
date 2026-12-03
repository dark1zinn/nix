{self, ...}: {
  flake.nixosModules.midas-hardware = {
    config,
    lib,
    pkgs,
    modulesPath,
    ...
  }: let
    # 512 GB SATA SSD (btrfs, label "data"). nofail: boot never waits on it.
    dataDisk = subvol: {
      device = "/dev/disk/by-uuid/b07cb0af-e19f-4312-8df1-a6f4587cd43a";
      fsType = "btrfs";
      options = ["subvol=${subvol}" "compress=zstd:1" "noatime" "nofail"];
    };
  in {
    imports = [
      (modulesPath + "/installer/scan/not-detected.nix")
    ];

    boot.initrd.availableKernelModules = ["nvme" "xhci_pci" "ahci" "usbhid" "usb_storage" "sd_mod"];
    boot.kernelModules = ["kvm-amd"];

    fileSystems."/" = {
      device = "/dev/disk/by-uuid/c3680daa-fae9-40ae-85e2-dc1bc3e749d2";
      fsType = "ext4";
    };

    fileSystems."/boot" = {
      device = "/dev/disk/by-uuid/77A3-A9AC";
      fsType = "vfat";
      options = ["fmask=0077" "dmask=0077"];
    };

    fileSystems."/mnt/data" = dataDisk "@data";
    fileSystems."/mnt/data/Games" = dataDisk "@games";

    swapDevices = [
      {device = "/dev/disk/by-uuid/ef444739-6868-4a30-841f-6675b215c033";}
    ];

    networking.useDHCP = lib.mkDefault true;
    nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
    hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  };
}
