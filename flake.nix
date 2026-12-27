{
  description = "Nix configurations";

  inputs = {
    agenix         = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-nixos";
    };
    home-manager   = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-nixos";
    };
    llm-agents     = { url = "github:numtide/llm-agents.nix"; };
    nixpkgs-nixos  = { url = "github:NixOS/nixpkgs/nixos-26.11"; };
    nixpkgs-darwin = { url = "github:NixOS/nixpkgs/nixpkgs-26.11"; };
    rex            = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
    };
  };

  outputs = {
    self, agenix, home-manager, llm-agents, nixpkgs-darwin,
    nixpkgs-nixos, ...
  }@inputs: {
    devShells =
      let mkDevShell = pkgs: pkgs.mkShell {
        buildInputs  = with pkgs; [
          agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
          lua-language-server mcp-nixos vim-language-server
        ];
        NVIM_LAZYDEV = "${pkgs.vimPlugins.lazydev-nvim}";
      };
      in {
        aarch64-darwin.default = mkDevShell(
          import nixpkgs-darwin { system = "aarch64-darwin"; }
        );
        x86_64-linux.default   = mkDevShell(
          import nixpkgs-nixos { system = "x86_64-linux"; }
        );
      };

    homeConfigurations = {
      nyx = home-manager.lib.homeManagerConfiguration({
        extraSpecialArgs = { inherit inputs; };
        modules          = [ ./hosts/nyx.nix ];
        pkgs             = import nixpkgs-darwin { system = "aarch64-darwin"; };
      });
    };

    nixosConfigurations  = {
      dionysus = nixpkgs-nixos.lib.nixosSystem({
        modules     = [ ./hosts/dionysus.nix ];
        specialArgs = { inherit inputs; };
        system      = "x86_64-linux";
      });
    };
  };
}
