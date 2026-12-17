{ config, lib, pkgs, systemSettings, userSettings, ... }:
with lib;
{
  config = mkMerge [
    {
      home.username = userSettings.username;
      home.homeDirectory = userSettings.homeDirectory;
      
      home.packages = with pkgs; [
        dig
        micro
        uv
        wget
      ];

      programs.bash = {
        enable = true;
        bashrcExtra = ''
          [ -f /etc/nixos/op-service-account.secrets ] && source /etc/nixos/op-service-account.secrets
        '';
        initExtra = ''
          nixclean() {
            sudo nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than "$1"
            sudo nix-collect-garbage --delete-older-than "$1"
          }
        '';
      };

      programs.git = {
        enable = true;
        # extraConfig = {
        #   credential.helper = "oauth";
        # };
        settings = {
          user.name = userSettings.gitUserName;
          user.email = userSettings.gitUserEmail;
        };
      };

      # gh as git's credential helper for github.com on headless hosts
      # (graphical hosts use git-credential-oauth below).
      programs.gh = {
        enable = true;
        gitCredentialHelper.enable = systemSettings.profile != "graphical";
      };

      programs.home-manager.enable = true;

      services.home-manager.autoExpire = {
        enable = true;
        frequency = "weekly";
        timestamp = "-30 days";
      };
    }
    (mkIf (systemSettings.profile == "graphical") {
      home.packages = with pkgs; [
        brave
        git-credential-oauth
        google-chrome
        joplin-desktop
        legcord
        libreoffice-qt
        protonvpn-gui
        spotify
        sublime4
        tilix
        vscode
      ];

      programs.git.settings = {
        credential.helper = "oauth";
      };
    })
  ];
}
