{ pkgs, settings, ... }:

{
    imports = [
        settings.theme.module
        ./doas.nix
        ./git.nix
        ./docker.nix
        ./firewall.nix
        ./bluetooth.nix
        ./pipewire
        ./printer.nix
        ./kde-connect.nix
        ./wireguard.nix
        ./virtualization.nix
        ./firejail.nix
        ./fingerprint.nix
        ./nfc.nix
        ./gaming.nix
        ./thunar.nix
    ];

    environment.systemPackages = with pkgs; [
        wget
        samba
        libnotify
        killall
        pfetch-rs
        ntfs3g
        lsof
        usbutils
        rustdesk
    ];

    fonts.packages = with pkgs; [
        material-icons
        font-awesome
    ];

    services.fwupd.enable = true;

    programs.wireshark = {
        enable = true;
        package = pkgs.wireshark; # Defaults to the CLI only
    };
}
