{ pkgs, ... }:

{
    programs.joplin-desktop = {
        enable = true;
        package = pkgs.unstable.joplin-desktop;
        settings.editor = "nvim";
    };
}
