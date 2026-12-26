{ ... }:

{
    programs.hyprlock = {
        enable = true;
        settings = {
            general = {
                hide_cursor = true;
                no_fade_in = false;
            };
        };
    };

    services.hypridle = {
        enable = true;
        settings = {
            general = {
                lock_cmd = "pidof hyprlock || hyprlock";
                before_sleep_cmd = "loginctl lock-session";
            };
            listener = [
                {
                    timeout = 600; # In seconds
                    on-timeout = "loginctl lock-session";
                }
            ];
        };
    };
}
