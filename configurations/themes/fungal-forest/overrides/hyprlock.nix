{ lib, ... }:

let
    wallpaper = "${../../wallpapers/no-im-not-locked.jpg}";
in {
    programs.hyprlock.settings = {
        background = lib.mkForce [
            {
                path = wallpaper;
            }
        ];

        input-field = lib.mkForce [
            {
                position = "400, -150";
                inner_color = "rgb(0, 0, 0)";
                outer_color = "rgb(58, 78, 69)";
                font_color = "rgb(141, 183, 154)";
                dots_rounding = 0;
                rounding = 0;
                fail_text = "<b>You LIAR</b>";
                placeholder_text = "...";
                fail_transition = 0;
            }
        ];
    };
}
