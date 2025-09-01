{ pkgs, config, lib, ... }: {
  programs.niri = {
    enable = true;
    package = pkgs.niri;
  };

  services.dbus.enable = true;
  security.pam.services.swaylock = { };
  
  # Wayland environment variables
  environment.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    GDK_BACKEND = "wayland,x11";
    WLR_NO_HARDWARE_CURSORS = "1";
    XDG_SESSION_TYPE = "wayland";
    NIXOS_OZONE_WL = "1";
    ELECTRON_OZONE_PLATFORM_HINT = "wayland";
    CLUTTER_BACKEND = "wayland";
    SDL_VIDEODRIVER = "wayland";
  };

  # XDG portal for screen sharing and other desktop integration
  xdg.portal = {
    enable = true;
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  # Essential Wayland packages
  environment.systemPackages = with pkgs; [
    libsForQt5.qt5ct
    libva
    swaylock
    grim
    slurp
    wl-clipboard
    swww  # Wallpaper daemon for Wayland
    mako  # Notification daemon
    fuzzel  # Application launcher
    light
    wget
    imagemagick
    xwayland  # X11 compatibility
  ];
}