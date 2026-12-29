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

    services.gvfs.enable = true; # Trash, removable drives and network shares
    services.tumbler.enable = true; # Thumbnails
    environment.systemPackages = [ pkgs.file-roller ]; # Used by thunar-archive-plugin

    environment.sessionVariables = env;

    home-manager.sharedModules = [
        {
            home.sessionVariables = env;
        }
    ];
}
