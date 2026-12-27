{pkgs, ...}: {
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
      intel-compute-runtime
    ];
  };

  hardware.enableRedistributableFirmware = true;
  boot.initrd.kernelModules = ["i915"];
  boot.kernelParams = ["i915.enable_guc=3"];
}
