# vim: set tabstop=2 shiftwidth=2 expandtab:
# Antigravity Remote Control server: a long-running `agy remote-control serve`
# that the Antigravity web dashboard / phone connect to (outbound only, no open
# ports). Importing this module enables it.
#
# `agy remote-control start` would register its own systemd user unit; this is
# that unit made declarative. Its template (in the agy binary) is Type=simple,
# Restart=on-failure, RestartSec=10s, StartLimitIntervalSec=0, running `serve`.
#
# Not declarative (one-time, by hand, as landseal):
#   - `agy`, then sign in with Google (serve refuses with "not signed in"
#     until then).
#   - Don't also run `agy remote-control start`: that registers a second copy
#     under ~/.config/systemd/user. If one was, `agy remote-control stop`.
{ pkgs, lib, inputs, ... }:
let
  # Same package as home-manager/programs/antigravity-cli.nix -- keep in sync.
  agy = inputs.antigravity-cli.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  # Kept here even though home-manager/programs/antigravity-cli.nix also
  # installs it: keeps this module self-contained (for the one-time sign-in
  # and service PATH), and buildEnv deduplicates the identical store path.
  users.users.landseal.packages = [ agy ];

  # Start landseal's systemd user manager at boot (and keep it after logout),
  # so the user service below runs without anyone logged in.
  users.users.landseal.linger = true;

  systemd.user.services.agy-rc = {
    description = "Antigravity Remote Control server";
    wantedBy = [ "default.target" ];
    after = [ "network.target" ];
    # Upstream's own unit never gives up restarting.
    unitConfig = {
      # NixOS user units are installed for every user; only run for landseal.
      ConditionUser = "landseal";
      StartLimitIntervalSec = 0;
    };
    # Give sessions the same tools as an interactive login (HM profile + system).
    environment.PATH = lib.mkForce
      "/etc/profiles/per-user/landseal/bin:/run/wrappers/bin:/run/current-system/sw/bin";
    serviceConfig = {
      Type = "simple";
      WorkingDirectory = "%h/Documents/Programming";
      # Instance name: agy's default. `start --name` exists; whether `serve`
      # takes --name is unchecked (it stops at the sign-in check before flags).
      ExecStart = "${agy}/bin/agy remote-control serve";
      Restart = "on-failure";
      RestartSec = "10s";
      TimeoutStopSec = "30s";
    };
  };
}
