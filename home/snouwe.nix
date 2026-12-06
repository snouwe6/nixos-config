# snouwe's home. Configs that apps edit themselves are linked straight to this repo (out-of-store),
# so changes apply live and show up in git; everything else is plain Home Manager.
{ config, ... }:

let
  repo = "/etc/nixos/home/configs";
  link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/${path}";
in
{
  home.stateVersion = "26.05";

  # Umbriel (with Noctalia autostart, monitor layout). Edit here or in ~/.config/umbriel: same file.
  xdg.configFile."umbriel/config.toml".source = link "umbriel/config.toml";

  # Niri + iNiR session: monitors, binds, focus. Whole folder linked so iNiR's atomic rewrites stay in the repo.
  # iNiR's own settings (~/.config/inir) stay local: they hold a hotspot password and API keys.
  xdg.configFile."niri".source = link "niri";

  # Hyprland: bare Lua base for our own dots (0.57+ reads Lua only).
  xdg.configFile."hypr/hyprland.lua".source = link "hypr/hyprland.lua";

  programs.git = {
    enable = true;
    settings.user = {
      name = "snouwe6";
      email = "365773886+snouwe6@users.noreply.github.com"; # GitHub no-reply: no real email in public commits
    };
  };
}
