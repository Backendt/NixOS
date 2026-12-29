{ pkgs, lib, ... }:

let
    ponytail_version = "v5.3.2";
    ponytail_hash = "sha256-IJlhfkdXI6pMZZCZO7XBRg88LBiNfzc5Gnm4ofGybL8=";
    sandboxed_wrapper = ./claude-sandboxed-wrapper.sh;
    claude_bin = "${pkgs.unstable.claude-code}/bin/claude";
    wrapper_bin = pkgs.writeShellApplication {
        name = "claude";
        derivationArgs.version = pkgs.unstable.claude-code.version; # Home Manager picks its plugin mode from it
        runtimeInputs = [ pkgs.bubblewrap pkgs.git pkgs.util-linux pkgs.passt pkgs.docker-compose ];
        text = (
            builtins.replaceStrings
                [ "@CLAUDE@" "@CONTAINERS_CONF@" ]
                [ "${claude_bin}" "${./containers}" ]
            (builtins.readFile sandboxed_wrapper)
        );
    };
in {
    programs.claude-code = {
        enable = true;
        package = wrapper_bin;
        settings.enabledPlugins = {
            "superpowers@claude-plugins-official" = true;
            "context7@claude-plugins-official" = true;
            "modern-web-guidance@claude-plugins-official" = true;
            "ponytail@ponytail" = true;
            # LSPs
            "typescript-lsp@claude-plugins-official" = true;
            "rust-analyzer-lsp@claude-plugins-official" = true;
        };

        settings.attribution = {
            commit = "";
            pr = "";
            sessionUrl = false;
        };

        marketplaces = {
            ponytail = pkgs.fetchFromGitHub {
                owner = "dietrichgebert";
                repo = "ponytail";
                rev = ponytail_version;
                hash = ponytail_hash;
            };
        };

        mcpServers = {
            nixos = {
                type = "stdio";
                command = lib.getExe pkgs.mcp-nixos;
            };
        };

        skills.git-workflow = ./git-workflow.skill;
    };

    home.packages = [
        (pkgs.writeShellScriptBin "claude-unsafe" ''
          # Never share a config with the sandbox, it could plant hooks that would run here
          export CLAUDE_CONFIG_DIR="$HOME/.claude-unsafe"
          exec ${claude_bin} "$@"
        '')
        pkgs.typescript-language-server
        pkgs.nodejs
    ];
}
