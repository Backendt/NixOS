{ inputs, pkgs, ... }:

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
                package = pkgs.jetbrains-mono;
                name = "TeX Gyre Heros";
            };
        };
    };
}
