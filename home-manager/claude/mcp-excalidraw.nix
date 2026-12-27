{ buildNpmPackage, fetchFromGitHub, lib, makeBinaryWrapper, nodejs }:

buildNpmPackage {
  pname   = "mcp-excalidraw-server";
  version = "2.2.0-unstable-2026-12-23";

  src = fetchFromGitHub {
    owner = "yctimlin";
    repo  = "mcp_excalidraw";
    rev   = "891b02d3425c4bda09b70dcc1232da5eb06b5180";
    hash  = "sha256-/zYBuxj06+VbUjdpJ5JNiD1cLJw8NluGLne5TaSgerA=";
  };

  npmDepsHash = "sha256-xAIUi3GQ1WvnVxFpTNf/VGYKww1UIusoA82x52wM1ao=";

  nativeBuildInputs = [ makeBinaryWrapper ];

  postPatch =
    let
      cli   = "$out/bin/excalidraw-canvas";
      skill = "skills/excalidraw-skill";
    in ''
      substituteInPlace ${skill}/SKILL.md --replace-fail \
        ' (first `npx` run downloads the package). If the CLI is installed globally (`npm i -g mcp-excalidraw-server`), the shorter alias `excalidraw-canvas <command>` works too.' \
        '.'
      substituteInPlace ${skill}/references/cheatsheet.md --replace-fail \
        '`npx -y mcp-excalidraw-server <command>` (or `excalidraw-canvas <command>` after `npm i -g`).' \
        "\`${cli} <command>\`."
      substituteInPlace \
        ${skill}/SKILL.md ${skill}/references/cheatsheet.md \
        ${skill}/evals/evals.json \
        --replace-fail 'npx -y mcp-excalidraw-server' "${cli}"
    '';

  postInstall = ''
    makeWrapper ${lib.getExe nodejs} $out/bin/excalidraw-canvas-server \
      --add-flags \
      $out/lib/node_modules/mcp-excalidraw-server/dist/server.js
  '';

  meta = {
    description = "Excalidraw MCP server, CLI and live canvas for AI agents";
    homepage    = "https://github.com/yctimlin/mcp_excalidraw";
    license     = lib.licenses.mit;
    mainProgram = "mcp-excalidraw-server";
  };
}
