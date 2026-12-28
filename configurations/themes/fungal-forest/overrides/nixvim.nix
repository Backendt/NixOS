{ ... }:

{
    stylix.targets.nixvim.transparentBackground = {
        main = true;
        signColumn = true;
        numberLine = true;
    };

    programs.nixvim.highlightOverride.NormalNC.bg = "none";
}
