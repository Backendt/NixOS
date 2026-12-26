{ pkgs, ... }:

{
    home.packages = with pkgs; [
        (python313.withPackages (ps: [ ps.requests ]))
        jetbrains.idea
        jdk
        cargo
        rustc
        gcc
        gnumake
        rustfmt
        vscodium
    ];

    programs.yarn.enable = true;
}
