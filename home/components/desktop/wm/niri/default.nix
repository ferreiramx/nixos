{ config, inputs, pkgs, vars, ... }: 
let
  colors = config.colorScheme.palette;
  nix-colors-lib = inputs.nix-colors.lib-contrib { inherit pkgs; };
in
{
  # Plasma 6 ships an XDG autostart entry for xwaylandvideobridge. Outside
  # KDE it just shows up as an empty tiled window, so skip it under niri.
  xdg.configFile."autostart/org.kde.xwaylandvideobridge.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Xwayland Video Bridge
    Exec=xwaylandvideobridge
    NoDisplay=true
    NotShowIn=niri;
  '';

  # Write Niri configuration in KDL format
  xdg.configFile."niri/config.kdl".text = ''
    // Input configuration
    input {
      keyboard {
        xkb {
          layout "us"
          options "grp:alt_shift_toggle"
        }
        repeat-delay 200
        repeat-rate 30
      }
      
      mouse {
        accel-speed 0.0
        accel-profile "adaptive"
      }
      
      touchpad {
        tap
        natural-scroll
        accel-speed 0.0
        accel-profile "adaptive"
        scroll-method "two-finger"
      }
      
      // Don't scroll the view when the pointer lands on a partially
      // off-screen window at the edge; only focus fully visible ones.
      focus-follows-mouse max-scroll-amount="0%"
    }

    // Outputs configuration
    output "${vars.screen.name}" {
      mode "${toString vars.screen.width}x${toString vars.screen.height}@${toString vars.screen.refresh}"
    }

    // Layout configuration
    layout {
      gaps 6
      center-focused-column "on-overflow"
      always-center-single-column
      
      focus-ring {
        width 2
        active-color "#${colors.base0D}"
        inactive-color "#${colors.base03}"
      }
      
      border {
        width 2
        active-color "#${colors.base0D}"
        inactive-color "#${colors.base03}"
      }
      
      preset-column-widths {
        proportion 0.33333
        proportion 0.5
        proportion 0.25
      }
      
      default-column-width { proportion 0.33333; }
    }

    // Spawn at startup
    spawn-at-startup "quickshell" "-p" "/home/aferreira/projects/quickshell/shell.qml"
    spawn-at-startup "xwayland-satellite"
    environment {
       	DISPLAY ":0"
    }
    spawn-at-startup "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
    // Finish initializing the gnome-keyring daemon PAM started and unlocked at
    // login. GNOME's autostart entry does this, but it's OnlyShowIn=GNOME, so
    // without it the unlocked daemon is lost and apps get a locked one + prompt.
    spawn-at-startup "/run/wrappers/bin/gnome-keyring-daemon" "--start" "--components=secrets"

    // No client-side decorations
    prefer-no-csd

    // Apply rounded corners to all windows
    window-rule {
      geometry-corner-radius 12
      clip-to-geometry true
    }

    // Window Rules    
    window-rule {
      match app-id="firefox"
      default-column-width { proportion 0.4; }
    }
    
    window-rule {
      match app-id="chromium-browser"
      default-column-width { proportion 0.4; }
    }
    
    window-rule {
      match app-id="org.telegram.desktop"
      default-column-width { proportion 0.3; }
    }
    
    window-rule {
      match app-id="discord"
      default-column-width { proportion 0.3; }
    }

    // Proton game overlays (e.g. Endfield's account linking) request fullscreen,
    // which keeps niri from floating them above the game.
    window-rule {
      match app-id="^steam_app_" title="^UIPlatform$"
      open-floating true
      open-fullscreen false
      open-focused true
    }

    window-rule {
      geometry-corner-radius 20
      clip-to-geometry true
    }

    layer-rule {
        match namespace="^quickshell-wallpaper$"
    }

    layer-rule {
        match namespace="^quickshell-overview$"
        place-within-backdrop true
    }

    // Keybindings
    binds {
      // Essential bindings
      Mod+Return { spawn "${pkgs.kitty}/bin/kitty"; }
      Mod+D { spawn "sh" "-c" "echo 'launcher.toggle' > /tmp/kikaiju-shell.pipe"; }
      Mod+Space { spawn "sh" "-c" "echo 'dashboard.toggle' > /tmp/kikaiju-shell.pipe"; }
      Mod+N { spawn "sh" "-c" "echo 'notifications.toggle' > /tmp/kikaiju-shell.pipe"; }
      Mod+Escape { spawn "sh" "-c" "echo 'power.menu' > /tmp/kikaiju-shell.pipe"; }
      Mod+Tab { spawn "sh" "-c" "echo 'settings.open' > /tmp/kikaiju-shell.pipe"; }
      Mod+Shift+E { quit; }
      Mod+Q { close-window; }
        
      // Focus movement
      Mod+H { focus-column-left; }
      Mod+J { focus-window-down; }
      Mod+K { focus-window-up; }
      Mod+L { focus-column-right; }
      Mod+Left { focus-column-left; }
      Mod+Down { focus-window-down; }
      Mod+Up { focus-window-up; }
      Mod+Right { focus-column-right; }
      MouseForward { focus-column-right; }
      MouseBack { focus-column-left; }
        
      // Window movement
      Mod+Shift+H { move-column-left; }
      Mod+Shift+J { move-window-down; }
      Mod+Shift+K { move-window-up; }
      Mod+Shift+L { move-column-right; }
      Mod+Shift+Left { move-column-left; }
      Mod+Shift+Down { move-window-down; }
      Mod+Shift+Up { move-window-up; }
      Mod+Shift+Right { move-column-right; }
        
      // Focus monitor
      Mod+Shift+Ctrl+H { focus-monitor-left; }
      Mod+Shift+Ctrl+J { focus-monitor-down; }
      Mod+Shift+Ctrl+K { focus-monitor-up; }
      Mod+Shift+Ctrl+L { focus-monitor-right; }
        
      // Move to monitor
      Mod+Shift+Ctrl+Left { move-column-to-monitor-left; }
      Mod+Shift+Ctrl+Down { move-column-to-monitor-down; }
      Mod+Shift+Ctrl+Up { move-column-to-monitor-up; }
      Mod+Shift+Ctrl+Right { move-column-to-monitor-right; }
        
      // Workspace switching
      Mod+1 { focus-workspace 1; }
      Mod+2 { focus-workspace 2; }
      Mod+3 { focus-workspace 3; }
      Mod+4 { focus-workspace 4; }
      Mod+5 { focus-workspace 5; }
      Mod+6 { focus-workspace 6; }
      Mod+7 { focus-workspace 7; }
      Mod+8 { focus-workspace 8; }
      Mod+9 { focus-workspace 9; }
      
      // Additional workspace navigation
      Mod+O { focus-workspace-down; }
      Mod+P { focus-workspace-up; }
        
      // Move to workspace
      Mod+Shift+1 { move-column-to-workspace 1; }
      Mod+Shift+2 { move-column-to-workspace 2; }
      Mod+Shift+3 { move-column-to-workspace 3; }
      Mod+Shift+4 { move-column-to-workspace 4; }
      Mod+Shift+5 { move-column-to-workspace 5; }
      Mod+Shift+6 { move-column-to-workspace 6; }
      Mod+Shift+7 { move-column-to-workspace 7; }
      Mod+Shift+8 { move-column-to-workspace 8; }
      Mod+Shift+9 { move-column-to-workspace 9; }
        
      // Column and window management
      Mod+Comma { consume-window-into-column; }
      Mod+Period { expel-window-from-column; }
      Mod+BracketLeft { consume-or-expel-window-left; }
      Mod+BracketRight { consume-or-expel-window-right; }
        
      // Resizing
      Mod+R { switch-preset-column-width; }
      Mod+Shift+R { reset-window-height; }
      Mod+F { maximize-column; }
      Mod+Shift+F { fullscreen-window; }
      Mod+C { center-column; }
        
      // Scrolling
      Mod+WheelScrollDown cooldown-ms=150 { focus-workspace-down; }
      Mod+WheelScrollUp cooldown-ms=150 { focus-workspace-up; }
      Mod+Ctrl+WheelScrollDown cooldown-ms=150 { move-column-to-workspace-down; }
      Mod+Ctrl+WheelScrollUp cooldown-ms=150 { move-column-to-workspace-up; }
      
      Mod+WheelScrollRight { focus-column-right; }
      Mod+WheelScrollLeft { focus-column-left; }
      Mod+Shift+WheelScrollRight { move-column-right; }
      Mod+Shift+WheelScrollLeft { move-column-left; }
        
      // Screenshots
      Mod+Shift+S { screenshot; }
      Print { screenshot-screen; }
      Ctrl+Print { screenshot-window; }
      
      // Misc
      Mod+Shift+P { power-off-monitors; }
    }

    // Animations
    animations {
      slowdown 1.0
      
      workspace-switch {
        spring damping-ratio=1.0 stiffness=1000 epsilon=0.0001
      }
      
      horizontal-view-movement {
        spring damping-ratio=1.0 stiffness=800 epsilon=0.0001
      }
      
      window-open {
        duration-ms 150
        curve "ease-out-expo"
      }
      
      config-notification-open-close {
        duration-ms 250
        curve "ease-out-cubic"
      }
    }

    // Screenshot path
    screenshot-path "~/Pictures/Screenshots/Screenshot_%Y-%m-%d_%H-%M-%S.png"

    // Hotkey overlay
    hotkey-overlay {
      skip-at-startup
    }
  '';
}