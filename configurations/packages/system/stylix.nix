{ config, inputs, lib, pkgs, ... }:

{
    imports = [ inputs.stylix.nixosModules.stylix ];

    stylix = {
        enable = true;
        autoEnable = true;

        fonts = {
            monospace = {
                package = pkgs.jetbrains-mono;
                name = "JetBrains Mono";
            };

            sansSerif = {
                package = pkgs.gyre-fonts;
                name = "TeX Gyre Heros";
            };
        };
    };

    # Stylix only puts the emoji font under "emoji"; append it so fallback (Alacritty goes through sans-serif) hits colour emoji before monochrome glyphs.
    fonts.fontconfig.defaultFonts = lib.genAttrs [ "monospace" "sansSerif" ] (_: lib.mkAfter [ config.stylix.fonts.emoji.name ]);
}
