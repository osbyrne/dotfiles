# Baseline x86_64 hardware configuration for `air`.
# After booting the NixOS installer on `air`, you can inspect hardware-specific kernel
# modules / CPU microcode with:
#   nixos-generate-config --no-filesystems --show-hardware-config
# and merge any laptop-specific modules here (keep filesystems managed by ./disko.nix).
{
  lib,
  modulesPath,
  ...
}:
{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot = {
    initrd = {
      availableKernelModules = [
        "xhci_pci"
        "ehci_pci"
        "ahci"
        "nvme"
        "usbhid"
        "usb_storage"
        "sd_mod"
        "rtsx_pci_sdmmc"
      ];
      kernelModules = [ ];
    };
    kernelModules = [ ];
    extraModulePackages = [ ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.enableRedistributableFirmware = lib.mkDefault true;
}
