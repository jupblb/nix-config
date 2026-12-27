{ ... }: {
  programs.codex = {
    enable          = true;
    mutableSettings = true;
    settings        = {
      model_reasoning_effort     = "xhigh";
      model_verbosity            = "low";
      plan_mode_reasoning_effort = "xhigh";
      tui                        = { theme = "gruvbox-light"; };
      web_search                 = "live";
    };
  };
}
