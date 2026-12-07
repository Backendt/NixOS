{ config, ... }:

{
    imports = [
        ../wayland-utils.nix
        ./hyprlock.nix
    ];

    services.hyprpolkitagent.enable = true;

    wayland.windowManager.hyprland = {
        enable = true;
        systemd.enable = false; # We use UWSM instead
        xwayland.enable = true;
        configType = "lua";
        extraLuaFiles = {
            "general" = ./config/general.lua;
            "visual" = ./config/visual.lua;
            "monitors" = ./config/monitors.lua;
            "workspaces" = ./config/workspaces.lua;
            "keybindings" = ./config/keybindings.lua;
        };
    };

    xdg.configFile."uwsm/env".source = "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh";
    xdg.configFile."uwsm/env-hyprland".text = ''
        export XCURSOR_SIZE=24
    '';
}
