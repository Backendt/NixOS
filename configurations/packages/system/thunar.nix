{ pkgs, ... }:

let
    env = {
        FILE_MANAGER = "thunar";
    };
in {
    programs.thunar = {
        enable = true;
        plugins = with pkgs; [ thunar-archive-plugin thunar-volman thunar-media-tags-plugin ];
    };

    environment.sessionVariables = env;

    home-manager.sharedModules = [
        {
            home.sessionVariables = env;
        }
    ];
}
