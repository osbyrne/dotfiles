# MacBook Air 2017 internal Broadcom BCM4360 (14e4:43a0) Wi-Fi workaround.
#
# NOTE: broadcom-sta is unmaintained upstream and carries unpatched Wi-Fi CVEs
# (CVE-2019-9501, CVE-2019-9502). Keep the explicit versioned entry below
# (do NOT switch to allowInsecurePredicate) so kernel upgrades force a conscious
# check. Delete this file and its import if you switch to Ethernet or a
# Linux-native USB Wi-Fi dongle (e.g. MediaTek mt76).
{
  config,
  ...
}:
{
  nixpkgs.config.permittedInsecurePackages = [
    "broadcom-sta-6.30.223.271-63-6.18.66"
  ];

  boot = {
    extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
    kernelModules = [ "wl" ];
    blacklistedKernelModules = [
      "b43"
      "bcma"
      "ssb"
      "brcmsmac"
    ];
  };
}
