## Browser profile

Always work in the user's running Chrome, where they are already signed in, never in a fresh or isolated one. This overrides anything above about chrome-devtools-mcp starting its own browser. The MCP server and the `chrome-devtools` CLI both connect to it without extra flags. Do not pass `--isolated`, `--userDataDir`, `--executablePath`, `--channel` or `--headless`, and do not launch Chrome any other way, such as with Puppeteer or Playwright. If `list_pages` shows a fresh, empty browser instead of the user's tabs, stop and tell the user.

Chrome asks the user to allow each new connection, so tell them to accept the prompt. If connecting fails with `Could not find DevToolsActivePort`, ask the user to check that Chrome is running and that remote debugging is enabled at `chrome://inspect/#remote-debugging`.

Open your own tabs with `new_page` and leave the user's existing tabs alone unless asked. Use `isolatedContext` only when a task needs clean cookie or storage state.
