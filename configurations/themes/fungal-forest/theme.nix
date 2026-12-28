{ ... }:

{
    imports = [ ../../packages/system/stylix.nix ../../packages/system/live-wallpaper.nix ];

    stylix = {
        polarity = "dark";
        base16Scheme = ./style.yaml;

        opacity = {
            terminal = 0.5;
            desktop = 0.4;
        };
    };

    services.mpvpaper.wallpaper = ../wallpapers/cats-mushrooms.mp4;
}
