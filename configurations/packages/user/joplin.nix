{ pkgs, ... }:

{
    programs.joplin-desktop = {
        enable = true;
        package = pkgs.joplin-desktop.override {
            electron = pkgs.electron_43;
        };
        settings.editor = "nvim";
    };
}
