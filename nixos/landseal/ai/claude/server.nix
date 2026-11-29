# vim: set tabstop=2 shiftwidth=2 expandtab:
# Claude Code Remote Control server: a long-running `claude remote-control`
# that claude.ai / the Claude app connect to (outbound HTTPS only, no open ports).
# Importing this module enables it.
#
# Not declarative (one-time, by hand, as landseal):
#   - `claude` then /login              -> ~/.claude/.credentials.json
#   - `claude remote-control` once in ~/Documents/Programming to answer the
#     "Enable Remote Control?" and "Trust <dir>?" prompts.
{ pkgs, lib, inputs, ... }:
let
  # Same package as home-manager/programs/claude-code.nix -- keep in sync.
  claude = inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  imports = [ ./cache.nix ];

  # Start landseal's systemd user manager at boot (and keep it after logout),
  # so the user service below runs without anyone logged in.
  users.users.landseal.linger = true;

  systemd.user.services.claude-rc = {
    description = "Claude Code Remote Control server";
    wantedBy = [ "default.target" ];
    # NixOS user units are installed for every user; only run for landseal.
    unitConfig.ConditionUser = "landseal";
    # Give sessions the same tools as an interactive login (HM profile + system).
    environment.PATH = lib.mkForce
      "/etc/profiles/per-user/landseal/bin:/run/wrappers/bin:/run/current-system/sw/bin";
    serviceConfig = {
      WorkingDirectory = "%h/Documents/Programming";
      ExecStart = "${claude}/bin/claude remote-control --name steambox";
      # Server mode exits after ~10 min without network; bring it back.
      Restart = "always";
      RestartSec = 30;
      # Server mode redraws its status screen ~1/s; with no TTY each redraw
      # lands in the journal. Drop stdout, keep stderr (errors) in the journal.
      StandardOutput = "null";
    };
  };
}
