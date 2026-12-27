final: prev: {
  chrome-devtools-mcp = final.stdenvNoCC.mkDerivation(rec {
    pname             = "chrome-devtools-mcp";
    version           = "1.17.0";
    src               = final.fetchurl({
      url  = "https://registry.npmjs.org/${pname}/-/${pname}-${version}.tgz";
      hash = "sha256-wdc528GzNFveQIXM5tke1N5Md8wIDQIBln7tlBvZoAM=";
    });
    nativeBuildInputs = [ final.makeWrapper ];
    installPhase      = ''
      mkdir -p $out/bin $out/lib
      cp -r . $out/lib/${pname}
      for bin in chrome-devtools chrome-devtools-mcp; do
        makeWrapper ${final.lib.getExe final.nodejs} $out/bin/$bin \
          --add-flags $out/lib/${pname}/out/Default/gen/src/bin/$bin.js \
          --set CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS 1
      done
    '';
    meta              = { mainProgram = pname; };
  });
  fishPlugins = prev.fishPlugins // {
    async-prompt = prev.fishPlugins.async-prompt.overrideAttrs(old: {
      # https://github.com/acomagu/fish-async-prompt/pull/95
      src     = final.applyPatches({
        src     = old.src;
        patches = [
          (final.fetchpatch {
            url  = "https://github.com/acomagu/fish-async-prompt/pull/95.patch";
            hash = "sha256-+IaFHqlro0XAQ8e7pVkwNHyMQ9fI95jQffL1zIytZvk=";
          })
        ];
      });
    });
    nix-env      = {
      pname   = "nix-env";
      src     = final.fetchFromGitHub {
        owner  = "lilyball";
        repo   = "nix-env.fish";
        rev    = "7b65bd228429e852c8fdfa07601159130a818cfa";
        sha256 = "sha256-RG/0rfhgq6aEKNZ0XwIqOaZ6K5S4+/Y5EEMnIdtfPhk=";
      };
      version = "2021-11-29";
    };
  };
  fortune     = prev.fortune.override({ withOffensive = true; });
  vimPlugins  = prev.vimPlugins // {
    zoekt-nvim = final.vimUtils.buildVimPlugin(rec {
      pname   = "zoekt.nvim";
      src     = final.fetchFromGitHub({
        owner  = "jupblb";
        repo   = pname;
        rev    = "5d943d3e6aee297b23020a035a23785f7ec45737";
        sha256 = "sha256-l6zNoKVmC2hw+YDa4aj28zlFvaxF91QlVOGo/fwIqu0=";
      });
      version = "2025-09-22";
    });
  };
}
