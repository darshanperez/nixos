# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ inputs, config, lib, pkgs, ... }:

{
################
# CHAGE LABEL! #
################
# =======================
  system.nixos.label = "tailscale-no-logs";
# ======================

  imports =
    [
    ./nixos/hardware-configuration.nix 
      ./pkgs/pkgs.nix
      ./pkgs/hardware.nix 
      ./pkgs/languages.nix
    ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.channel.enable = false;

# == ESENTIAL CONFIGURATION ====================================


# BOOT =-----------------------------=

  boot.loader.systemd-boot.enable = true;
  boot.loader.timeout = 1;
  boot.loader.efi.canTouchEfiVariables = true;

  services.displayManager.ly.enable = true;
  services.displayManager.ly.settings = {
    battery_id = "BAT1";
    brightness_down_key = null;
    brightness_up_key = null;
    hide_version_string = true;
  };


# DESKTOP =---------------------------=

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

# Interactions
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

# Force Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

# Hyprlock
  security.pam.services.hyprlock = {};

  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchDocked = "ignore";
    HoldoffTimeoutSec = "5s";
  };

# USERS =----------------------------=

  users.users.axolt = {
    isNormalUser = true;
#description = "Axolotl principal";
    extraGroups = [ "wheel" "networkmanager" "dialout" "uucp" "plugdev" "docker" "libvirtd" "kvm"];
    shell = pkgs.zsh;
    home = "/home/axolt";
  };  


# SUDO =------------------------------=

  security.sudo.enable = true;


# == APPS CONFIGURATION ========================================

# Docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };

# File manager PCMANFM autoMounting
  services.gvfs.enable = true;

# TouchScreen
  services.libinput.enable = true;

# Cup (Prints screens)
  services.printing.enable = true;

# Steam configuration
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
      localNetworkGameTransfers.openFirewall = true; # Open ports in the firewall for Steam Local Network Game Transfers
      gamescopeSession.enable = true;
  };
  programs.gamemode.enable = true;
  programs.gamescope.enable = true;

  environment.sessionVariables = {
    STEAM_EXTRA_COMPAT_TOOLS_PATHS = "/home/axolt/.steam/root/compatibilitytools.d";
  };

# Fonts 
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.roboto-mono
    monocraft
    atkinson-hyperlegible-next
  ];

# Flatpak
  services.flatpak.enable = true;
  systemd.services.flatpak-repo = {
    wantedBy = [ "multi-user.target" ];
    path = [ pkgs.flatpak ];
    script = ''
      flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
      '';
  };

# Enable ZSH
  programs.zsh.enable = true;

# Gnome Keyring
  services.gnome.gnome-keyring.enable = true;

# Tiailscale
  services.tailscale = {
    enable = true;
    disableUpstreamLogging = true;
  };

# LocalSend
  programs.localsend.enable = true; 

# VIRTUALIZATION
  virtualisation.libvirtd = {
    enable = true;
    qemu.swtpm.enable = true;   # TPM 2.0 for windows 11
  };
  programs.virt-manager.enable = true;
  systemd.services.libvirtd.wantedBy = lib.mkForce [ ];
  systemd.services.libvirt-guests.wantedBy = lib.mkForce [ ];

# PROGRAMS =--------------------------=
  environment.systemPackages = with pkgs; [
# they are on pkgs.nix
  ];

# NIX GARBAGE COLLECTOR

  nix.settings.auto-optimise-store = true;
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  boot.loader.systemd-boot.configurationLimit = 10;

  system.stateVersion = "25.05"; # Did you read the comment?
}
