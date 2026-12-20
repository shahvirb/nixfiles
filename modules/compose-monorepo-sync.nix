# Keep this host's working checkout of compose-monorepo on the latest main.
# Fast-forward only: never resets, stashes, commits or pushes, so app edits
# (e.g. Frigate's config.yml) and agent edits are never discarded. A
# conflicting upstream change or local commits make the run fail; a human
# resolves it. See compose-monorepo
# slopdocs/plans/20261218-keep-host-checkouts-current.md.
{ config, lib, pkgs, userSettings, systemSettings, ... }:
let
  cfg = config.homelab.compose-monorepo-sync;
in
{
  options.homelab.compose-monorepo-sync = {
    enable = lib.mkEnableOption "periodic git pull --ff-only of the compose-monorepo checkout";
    checkout = lib.mkOption {
      type = lib.types.str;
      default = "/home/${userSettings.username}/gitsource/compose-monorepo";
      description = "The host's working checkout of compose-monorepo.";
    };
    user = lib.mkOption {
      type = lib.types.str;
      default = userSettings.username;
      description = "Owner of the checkout; its git and gh credentials are used.";
    };
    host = lib.mkOption {
      type = lib.types.str;
      # Not networking.hostName: it is empty on the LXC hosts (manageHostName = false).
      default = systemSettings.hostname;
      description = "This host's folder name under hosts/ in compose-monorepo.";
    };
    onCalendar = lib.mkOption {
      type = lib.types.str;
      default = "*:0/15";
      description = "systemd OnCalendar expression for the sync timer.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.compose-monorepo-sync = {
      description = "Fast-forward the compose-monorepo checkout";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      path = [ pkgs.git pkgs.gh pkgs.coreutils ];
      serviceConfig = {
        Type = "oneshot";
        User = cfg.user; # sets HOME, so ~/.gitconfig and the gh credential helper apply
        WorkingDirectory = cfg.checkout;
        Nice = 10;
        IOSchedulingClass = "idle";
        TimeoutStartSec = "2min";
      };
      script = ''
        set -euo pipefail
        before=$(git rev-parse HEAD)
        git pull --ff-only --quiet
        after=$(git rev-parse HEAD)
        if [ "$before" = "$after" ]; then
          echo "up to date at ''${after:0:7}"
          exit 0
        fi
        echo "fast-forwarded ''${before:0:7}..''${after:0:7}"
        # Config an app reads from the checkout lives in hosts/<host>/ or
        # stacks/<stack>/config/ (e.g. Frigate, since 2026-12-20).
        changed=$(git diff --name-only "$before" "$after" -- "hosts/${cfg.host}/" ":(glob)stacks/*/config/**")
        if [ -n "$changed" ]; then
          echo "changed under hosts/${cfg.host}/ or stacks/*/config/ (restart any app that mounts one of these from the checkout):"
          echo "$changed"
        fi
      '';
    };
    systemd.timers.compose-monorepo-sync = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = cfg.onCalendar;
        Persistent = true;
        RandomizedDelaySec = "1min";
      };
    };
  };
}
