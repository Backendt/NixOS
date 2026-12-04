{ ... }:

{
    programs.git = {
        enable = true;
        settings = {
            init.defaultBranch = "main";
            pull.rebase = true;
            push.autoSetupRemote = true;
        };
    };
}
