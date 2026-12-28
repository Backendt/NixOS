{ config, lib, pkgs, ... }:

let
    cfg = config.services.mpvpaper;
in {
    options.services.mpvpaper = {
        wallpaper = lib.mkOption {
            type = lib.types.nullOr lib.types.path;
            default = null;
            description = "Path to the video wallpaper file.";
        };
        enableStylixImage = lib.mkEnableOption "If the wallpaper should be passed to stylix to apply its color scheme.";
    };

    config = lib.mkIf (cfg.wallpaper != null) {
        stylix.image = lib.mkIf cfg.enableStylixImage (pkgs.runCommand "wallpaper-frame.png" { } ''
            ${lib.getExe pkgs.ffmpeg} -ss 00:00:01 -i "${cfg.wallpaper}" -vframes 1 -f image2 -c:v png "$out"
        '');

        home-manager.sharedModules = [
            (
                { config, ... }:
                {
                    programs.mpvpaper.enable = true;
                    # Disable stylix wallpaper service
                    stylix.targets = {
                            hyprland.hyprpaper.enable = false;
                            hyprpaper.enable = false;
                    };

                    systemd.user.services.mpvpaper = {
                        Unit = {
                            Description = "Live wallpaper";
                            PartOf = [ "graphical-session.target" ];
                            After = [ "graphical-session.target" ];
                        };
                        Service = {
                            ExecStart = ''${lib.getExe config.programs.mpvpaper.package} -p -o "no-config no-audio loop hwdec=auto-safe panscan=1.0" ALL "${cfg.wallpaper}"'';
                            Restart = "on-failure";
                        };
                        Install.WantedBy = [ "graphical-session.target" ];
                    };
                }
            )
        ];
    };
}
