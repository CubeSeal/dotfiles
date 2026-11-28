{ lib, options, ... }:
{
  programs.nushell = {
    enable = true;
    settings = {
      show_banner = false;
      edit_mode = "vi";
      cursor_shape = {
        vi_insert = "line";
        vi_normal = "block";
      };
    };
  } // lib.optionalAttrs (options.programs.nushell ? loadSessionVariables) {
    # Option only exists in newer home-manager (laptop/unstable), not 26.05 (steambox).
    loadSessionVariables = true;
  };

  # Other programs integrations
  programs.direnv.enableNushellIntegration = true; 
  programs.zoxide.enableNushellIntegration = true;
}
