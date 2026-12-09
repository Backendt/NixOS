{ ... }:

{
    imports = [ ../../packages/system/stylix.nix ];

    stylix = {
        polarity = "dark";
        image = ../wallpapers/night-nature.jpg;
        base16Scheme = ./style.yaml;

        opacity = {
            terminal = 0.5;
            desktop = 0.4;
        };
    };
}
