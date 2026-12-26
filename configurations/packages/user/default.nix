{ config, lib, inputs, pkgs, settings, ... }:

{
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        backupFileExtension = "old";
        overwriteBackup = true;
	    extraSpecialArgs = { inherit inputs; inherit settings; hostname = config.networking.hostName; };
        sharedModules = [
            settings.theme.overrides
            ./git.nix
            ./bash.nix
	        ./nixvim.nix
            ./firefox.nix
            ./programming.nix
            ./alacritty.nix
            ./pentest.nix
            ./gpg.nix
            ./ssh.nix
            ./joplin.nix
            ./walker.nix
            ./direnv.nix
            ./claude-code/default.nix
            ./podman.nix
            ./vesktop.nix
            {
                home = {
                    stateVersion = "26.05";
                    packages = with pkgs; [
                        gimp
                        onlyoffice-desktopeditors
                        vlc
                        feh
                        spotify
                        ungoogled-chromium
                        playerctl
                        brightnessctl
                        zip
                        unzip
                        dust
                        tree
                        jq
                        wirelesstools
                        imv
                        obsidian
                        htop
                        nerd-fonts.jetbrains-mono
                    ];
                    pointerCursor = lib.mkForce {
                        enable = true;
                        gtk.enable = true;
                        package = pkgs.phinger-cursors;
                        name = "phinger-cursors-light";
                        size = 32;
                    };
                    sessionVariables = {
                        QT_QPA_PLATFORM = "wayland;xcb";
                        NIXOS_OZONE_WL = "1";
                    };
                };
            }
        ];
    };
}
