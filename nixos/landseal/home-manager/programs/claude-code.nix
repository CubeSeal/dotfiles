{ pkgs, inputs, ... }:
{
  programs.claude-code = {
    enable = true;
    # point it at the flake's package so you keep the hourly-updated build:
    package = inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default;

    settings = {
      theme = "dark";
      includeCoAuthoredBy = true;
      editorMode = "vim";
      model = "opus";
      permissions = {
        allow = [ "Bash(git diff:*)" ];
        # ask = [ "Bash(git push:*)" ];
        # A line-number sed edit that misses still succeeds and ships the slip; use the Edit tool,
        # whose exact-text match fails loudly.
        deny = [ "Bash(sed)" "Bash(sed *)" "Bash(xargs *sed *)" ];
      };
    };
  };
}
