{ lib, ... }:

{
    programs.alacritty = {
        enable = true;
        settings = {
            cursor.style.shape = "beam";
            window = {
                padding = {
                    x = 20;
                    y = 20;
                };
                blur = true;
            };
            font.normal.style = lib.mkForce "SemiBold";
        };
    };
}
