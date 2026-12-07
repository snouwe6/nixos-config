# snouwe's home. Configs that apps edit themselves are linked straight to this repo (out-of-store),
# so changes apply live and show up in git; everything else is plain Home Manager.
{ config, pkgs, ... }:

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

  # Fastfetch: iNiR Material You themed greeting, edit here or in ~/.config/fastfetch.
  xdg.configFile."fastfetch/config.jsonc".source = link "fastfetch/config.jsonc";
  # Wrapper re-tints the config from iNiR's generated palette on every run.
  home.file.".local/bin/fastfetch".source = link "fastfetch/fastfetch";

  # iNiR has its own Bluetooth and network panels: stop the tray applets its package pulls in (~170 MB).
  xdg.configFile."autostart/blueman.desktop".text = "[Desktop Entry]\nHidden=true\n";
  xdg.configFile."autostart/nm-applet.desktop".text = "[Desktop Entry]\nHidden=true\n";

  # One cursor everywhere: GTK, X11 apps, Hyprland (hyprcursor) and the env vars Niri/Umbriel pass on.
  home.pointerCursor = {
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    x11.enable = true;
    hyprcursor.enable = true;
  };
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Bibata-Modern-Classic"; # GTK4/libadwaita apps read the cursor from here
    cursor-size = 24;
  };

  programs.git = {
    enable = true;
    settings.user = {
      name = "snouwe6";
      email = "365773886+snouwe6@users.noreply.github.com"; # GitHub no-reply: no real email in public commits
    };
  };
}
