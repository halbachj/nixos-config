{ pkgs, ... }: {
  environment.systemPackages = [ pkgs.dfu-util ];

  # DFU bootloaders for the SpeedyBee F405 WING
  services.udev.extraRules = ''
    # STM32 ROM DFU bootloader, used by the SpeedyBee F405 Wing.
    SUBSYSTEM=="usb", ATTR{idVendor}=="0483", ATTR{idProduct}=="df11", MODE="0660", GROUP="plugdev"
  '';
}
