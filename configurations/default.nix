{ settings, ... }:

{
    networking.hostName = "mbec-nixos";
    boot.kernel.sysctl."kernel.sysrq" = 64; # Trigger OOM Killer with Alt+Print+F

    boot.tmp.cleanOnBoot = true;
    boot.loader = {
        systemd-boot.enable = true;
        systemd-boot.configurationLimit = 10;
        efi.canTouchEfiVariables = true;
        timeout = 1;
    };
    hardware.graphics.enable = true;

    networking = {
        wireless = {
            enable = true;
            userControlled = true;
        };
        networkmanager.enable = true;
        nameservers = [ "9.9.9.9" "149.112.112.112" ]; # Quad9
    };

    # Make hosts file writable (Edits are not persistent)
    environment.etc.hosts.mode = "0644";

    time.timeZone = "Europe/Brussels";
    i18n = {
        defaultLocale = "en_US.UTF-8";
        extraLocaleSettings = {
            LC_ADDRESS = "fr_FR.UTF-8";
            LC_IDENTIFICATION = "fr_FR.UTF-8";
            LC_MEASUREMENT = "fr_FR.UTF-8";
            LC_MONETARY = "fr_FR.UTF-8";
            LC_NAME = "fr_FR.UTF-8";
            LC_NUMERIC = "fr_FR.UTF-8";
            LC_PAPER = "fr_FR.UTF-8";
            LC_TELEPHONE = "fr_FR.UTF-8";
            LC_TIME = "fr_FR.UTF-8";
        };
    };

    # Configure keymap in X11
    services.xserver.xkb.layout = "be";

    # Configure console keymap
    console.keyMap = "be-latin1";

    imports =
        [
            ./packages/user # Default user packages (with home-manager)
            ./packages/system # Default system packages
            settings.desktop
            ./hardware-configuration.nix
        ];

    zramSwap.enable = true;

    # Power management
    services.upower.enable = true;

    # Define a user account. Don't forget to set a password with ‘passwd’.
    users.users.${settings.username} = {
        isNormalUser = true;
        description = settings.username;
        extraGroups = [ "networkmanager" "wheel" "libvirtd" "wireshark" ];
    };

    nix.settings.experimental-features = [ "nix-command" "flakes" ];
    nix.gc = {
        automatic = true;
        options = "--delete-older-than 14d";
    };
    # WARNING Don't change when updating, only change inputs
    system.stateVersion = "24.11"; # Did you read the comment?
}
