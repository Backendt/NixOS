{
    username = "mat";
    system = "x86_64-linux";
    flake-directory = "~/.dotfiles";

    desktop = ./configurations/desktop-environment/hyprland.nix;
    theme = import ./configurations/themes/fungal-forest/default.nix;
}
