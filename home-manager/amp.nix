{ config, llm-agents, pkgs, ... }: {
  home.packages =
    let
      amp = pkgs.symlinkJoin({
        name        = "amp";
        paths       = [ llm-agents.amp ];
        buildInputs = with pkgs; [ makeWrapper ];
        postBuild   =
          let path = with pkgs; [ gnused ];
          in ''
            wrapProgram $out/bin/amp \
              --prefix PATH : ${pkgs.lib.makeBinPath(path)} \
              --prefix PATH : ${config.xdg.dataHome}/amp/bin
          '';
      });
    in [ amp ];

  xdg.configFile = {
    "amp/settings.json".text = builtins.toJSON({
      "amp.dangerouslyAllowAll"            = true;
      "amp.defaultVisibility"              = "private";
      "amp.git.commit.ampThread.enabled"   = false;
      "amp.git.commit.coauthor.enabled"    = false;
      "amp.skills.disableClaudeCodeSkills" = true;
      "amp.updates.mode"                   = "disabled";
    });
  };
}
