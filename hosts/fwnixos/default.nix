{ config, pkgs, lib, hyprland, ... }:
{
  imports = [
    # Hyprland modules
    ../rvbee/system.nix
    ./hardware-configuration.nix
    ./mounts.nix
  ];

  config = {
    hyprvibe.user = "samh";

    # Grub boot loader
    # https://nixos.wiki/wiki/Dual_Booting_NixOS_and_Windows
    boot.loader.efi.canTouchEfiVariables = true;
    boot.loader.grub.enable = true;
    boot.loader.grub.device = "nodev";
    boot.loader.grub.efiSupport = true;
    boot.loader.grub.useOSProber = true;
    boot.loader.grub.configurationLimit = 25;
    # Try to boot Windows by default. Another option would be to set to
    # "saved" to boot the previously-used option.
    boot.loader.grub.default = 2;

    users.users.samh = {
      uid = 1000;
      isNormalUser = true;
      extraGroups = [
        "wheel"
        "audio"
        "dialout" # for USB serial devices (e.g. ESP32 for ESPHome)
        "multimedia"
        "networkmanager"
        # Scanner support - https://nixos.wiki/wiki/Scanners
        "scanner"
        "lp"
      ];
      # Note: stored in /etc/ssh/authorized_keys.d/, not ~/.ssh/authorized_keys
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFUXbz1JybJ80kgBWGFG8a0QOjmeMfpCH7l4uZTZTCo7 fedora2020desktop-2022-02-05"
      ];
      # mkDefault (which is mkOverride 1000) doesn't work here; looks like
      # it conflicts with the built-in default user shell.
      shell = lib.mkOverride 999 pkgs.fish;

      # Generally I want to be able to start user services at boot
      linger = lib.mkDefault true;
    };

  };
}