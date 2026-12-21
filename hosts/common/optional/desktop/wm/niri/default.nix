{ pkgs, config, lib, inputs, ... }: {
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };

  services.dbus.enable = true;

  # Screen locker for the quickshell power menu's LOCK button. Without the PAM
  # service, swaylock falls back to the deny-all "other" policy and rejects
  # every password.
  security.pam.services.swaylock = { };
  
  # Wayland environment variables
  environment.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    WLR_NO_HARDWARE_CURSORS = "1";
    XDG_SESSION_TYPE = "wayland";
    XDG_SESSION_DESKTOP = "niri";
    XDG_CURRENT_DESKTOP = "niri";
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    CLUTTER_BACKEND = "wayland";
    SDL_VIDEODRIVER = "wayland";
    # Portal-specific variables
    GTK_USE_PORTAL = "1";
  };

  # XDG portal for screen sharing and other desktop integration
  xdg.portal = {
    enable = true;
    wlr.enable = false;  # Niri is not wlroots-based
    extraPortals = with pkgs; [ 
      xdg-desktop-portal-gnome  # Required for Niri file pickers and screensharing
      xdg-desktop-portal-gtk    # Fallback portal
    ];
    config = {
      common = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];  # Use GTK for file chooser as fallback
      };
      niri = {
        default = [ "gnome" "gtk" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "gnome" ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "gnome" ];
        "org.freedesktop.impl.portal.FileChooser" = [ "gtk" ];  # Use GTK file chooser for Niri
        "org.freedesktop.impl.portal.Settings" = [ "gnome" ];
        "org.freedesktop.impl.portal.Secret" = [ "gnome" ];
      };
    };
  };

  # Essential Wayland packages
  environment.systemPackages = with pkgs; [
    libsForQt5.qt5ct
    libva
    light
    wget
    imagemagick
    xwayland-satellite  # X11 compatibility
    inputs.noctalia.packages.${system}.default
    inputs.quickshell.packages.${system}.default
    polkit_gnome  # Polkit authentication agent
    swaylock  # Screen locker (quickshell LOCK button runs `swaylock -f`)
  ];
}