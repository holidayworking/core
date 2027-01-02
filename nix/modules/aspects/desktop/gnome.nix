{
  den.aspects.desktop = {
    nixos = { pkgs, ... }: {
      environment.gnome.excludePackages = with pkgs; [
        baobab
        decibels
        epiphany
        gnome-calculator
        gnome-calendar
        gnome-characters
        gnome-clocks
        gnome-connections
        gnome-console
        gnome-contacts
        gnome-font-viewer
        gnome-logs
        gnome-maps
        gnome-music
        gnome-system-monitor
        gnome-tecla
        gnome-text-editor
        gnome-tour
        gnome-user-docs
        gnome-weather
        showtime
        simple-scan
        snapshot
        yelp
      ];

      # Aurora enables it on every desktop image.
      programs.firefox.enable = false;
    };

    homeManager = { lib, pkgs, ... }: {
      config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
        dconf.settings = {
          "org/gnome/desktop/interface".color-scheme = "prefer-dark";

          "org/gnome/shell".enabled-extensions = [ "aurora-topbar@aurorasilicon.org" ];
        };

        programs.gnome-shell = {
          enable = true;

          extensions = map (package: { inherit package; }) (
            with pkgs.gnomeExtensions;
            [
              appindicator
              kimpanel
              xremap
            ]
          );
        };
      };
    };
  };
}
