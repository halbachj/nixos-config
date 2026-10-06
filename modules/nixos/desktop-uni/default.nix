{...}: {
  # Mission Planner uses MAVLink on UDP 14550.
  networking.firewall.allowedUDPPorts = [14550];

  imports = [
    ./flexoptix.nix
    ./digilent.nix
    ./keysight.nix
    ./rtlsdr.nix
    ./ardupilot.nix
  ];
}
