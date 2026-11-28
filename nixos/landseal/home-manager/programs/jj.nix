{ gitUser, gitEmail}:
{ config, lib, ... }:
let
  # jj 0.47.1 replaced the `git.sign-on-push` boolean with the
  # `revsets.git-sign-on-push` revset (old option deprecated).
  newSignOnPush = lib.versionAtLeast config.programs.jujutsu.package.version "0.47.1";
in
{
  programs.jujutsu = {
    enable = true;
    settings = {
      user = {
        name = gitUser;
        email = gitEmail;
      };
      signing = {
        behavior = "drop";
        backend = "ssh";
        key = "~/.ssh/id_ed25519-singing.pub";
      };
    } // (if newSignOnPush
      then { revsets.git-sign-on-push = "~signed() & mine()"; }
      else { git.sign-on-push = true; });
  };

}
