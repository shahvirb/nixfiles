{ lib, pkgs, userSettings, ... }:
{
  nixpkgs.config.allowUnfree = true;

  imports = [
    ./hardware-configuration.nix
    ../../modules/doco-cd.nix
    ../../modules/common.nix
    ../../modules/proxmox-vm.nix
    ../../modules/1password.nix
    ../../modules/sshkeys.nix
    ../../modules/compose-monorepo-sync.nix
    (import ../../modules/docker.nix {
      storageDriver = null;
      inherit pkgs userSettings lib;
    })
  ];

  networking.firewall = lib.mkMerge [
    { # hermes: Hindsight memory web UI (no auth, LAN only)
      allowedTCPPorts = [ 19696 ];
    }
  ];

  homelab.compose-monorepo-sync.enable = true;
  system.stateVersion = "26.05";
}
