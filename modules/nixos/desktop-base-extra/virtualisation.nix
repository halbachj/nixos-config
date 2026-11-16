# SPDX-License-Identifier: MIT
#
# KVM/QEMU virtualisation with libvirt + virt-manager.
# Used to run Windows-only software (e.g. MS Project 2021) in a guest VM.
{ pkgs, lib, ... }:
{
  virtualisation.libvirtd.enable = true;

  # Run qemu as the invoking user so VMs keep normal file ownership.
  virtualisation.libvirtd.qemu.runAsRoot = false;

  programs.virt-manager.enable = true;

  environment.systemPackages = with pkgs; [
    qemu_kvm
    virt-manager
    virt-viewer
    spice-gtk
    guestfs-tools # virt-copy-in / virt-customize for injecting files into guests
  ];

  # Allow the desktop user to talk to the system libvirt socket.
  users.users.twostone.extraGroups = [ "libvirtd" ];
}
