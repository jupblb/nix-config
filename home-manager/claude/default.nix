{ config, lib, llm-agents, pkgs, ... }:

let
  chromeDevtoolsPlugin =
    let
      manifest = pkgs.writeText "plugin.json" (builtins.toJSON({
        inherit (pkgs.chrome-devtools-mcp) version;
        mcpServers = {
          chrome-devtools = { command = lib.getExe pkgs.chrome-devtools-mcp; };
        };
        name       = "chrome-devtools-mcp";
      }));
    in pkgs.runCommand "chrome-devtools-plugin" { } ''
      mkdir -p $out/.claude-plugin
      cp ${manifest} $out/.claude-plugin/plugin.json
      cp -r ${pkgs.chrome-devtools-mcp}/lib/chrome-devtools-mcp/skills $out
      chmod -R u+w $out/skills
      for skill in chrome-devtools chrome-devtools-cli cookie-debugging; do
        { echo; cat ${./chrome-devtools-profile.md}; } \
          >> $out/skills/$skill/SKILL.md
      done
    '';

  idHook = pkgs.writeShellApplication {
    name          = "claude-id-hook";
    runtimeInputs = [ pkgs.jq ];
    text          = builtins.readFile ./id-hook.sh;
  };

  mcpExcalidraw = pkgs.callPackage ./mcp-excalidraw.nix { };
in {
  home.packages = [ pkgs.chrome-devtools-mcp ];

  launchd.agents.excalidraw-canvas = {
    config = {
      EnvironmentVariables = {
        EXCALIDRAW_DATA_DIR = "${config.xdg.dataHome}/excalidraw-canvas";
      };
      KeepAlive            = true;
      ProgramArguments     =
        [ "${mcpExcalidraw}/bin/excalidraw-canvas-server" ];
      RunAtLoad            = true;
      StandardErrorPath    = "${config.home.homeDirectory}/Library/Logs"
        + "/excalidraw-canvas.log";
      StandardOutPath      = "${config.home.homeDirectory}/Library/Logs"
        + "/excalidraw-canvas.log";
    };
    enable = true;
  };

  programs.claude-code = {
    enable          = true;
    mutableSettings = true;
    package         = lib.mkDefault llm-agents.claude-code;
    plugins         = {
      chrome-devtools-mcp = chromeDevtoolsPlugin;
      subagent-effort     = ./plugins/subagent-effort;
    };
    rules           = {
      engineering = ./rules/engineering.md;
      workflow    = ./rules/workflow.md;
    };
    settings        = {
      alwaysThinkingEnabled             = true;
      attribution                       = { commit = ""; pr = ""; };
      autoCompactEnabled                = true;
      autoCompactWindow                 = 500000;
      autoMemoryEnabled                 = false;
      editorMode                        = "normal";
      hooks                             = {
        UserPromptExpansion = [{
          hooks   = [{ command = lib.getExe idHook; type = "command"; }];
          matcher = "id";
        }];
      };
      model                             = "claude-opus-5-5[1m]";
      modelSettings                     = {
        "claude-opus-5-5" = { effortLevel = "xhigh"; };
      };
      outputStyle                       = "Concise";
      permissions                       = {
        defaultMode = "auto";
        deny        = [
          "CronCreate"
          "CronList"
          "CronDelete"
          "NotebookEdit"
          "ScheduleWakeup"
        ];
      };
      preferredNotifChannel             = "auto";
      skipDangerousModePermissionPrompt = true;
      skipWebFetchPreflight             = true;
      skipWorkflowUsageWarning          = true;
      theme                            = "light";
      tui                               = "fullscreen";
      ultracode                         = false;
    };
    skills          = {
      excalidraw-skill = "${mcpExcalidraw}/lib/node_modules"
        + "/mcp-excalidraw-server/skills/excalidraw-skill";
      id               = ./skills/id;
      read-thread      = ./skills/read-thread;
    };
  };

  xdg.configFile = {
    "cd4a/config.json".text = builtins.toJSON({ autoConnect = true; });
  };
}
