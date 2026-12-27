{ llm-agents, ... }: {
  programs.claude-code = { enable = true; package = llm-agents.claude-code; };
}
