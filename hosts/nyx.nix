{ inputs, lib, pkgs, ... }: {
  home = {
    homeDirectory = "/Users/jupblb";
    packages      = with pkgs; [ bashInteractive gh utm ];
    stateVersion  = "26.05";
    username      = "jupblb";
  };

  imports = [
    ../home-manager
    ../home-manager/amp.nix
    ../home-manager/apple.nix
    ../home-manager/codex.nix
    ../home-manager/fish
    ../home-manager/lf
    ../home-manager/neovim
    ../home-manager/rex.nix
  ];

  nix = { package = lib.mkDefault pkgs.nix; };

  nixpkgs = {
    config   = { allowUnfree = true; };
    overlays = with inputs.llm-agents.packages.aarch64-darwin;
      [ (_: _: { amp-cli = amp; claude-code = claude-code; codex = codex; }) ];
  };

  programs = {
    home-manager = { enable = true; };

    claude-code = { enable = true; };

    ssh = {
      enable              = true;
      enableDefaultConfig = false;
      settings            = {
        "*"          = {
          ControlMaster  = "auto";
          ControlPath    = "~/.ssh/master-%C";
          ControlPersist = "yes";
        };
        dionysus     = {
          HostName     = "dionysus.kielbowi.cz";
          ProxyCommand =
            "${pkgs.cloudflared}/bin/cloudflared access ssh --hostname %h";
          User         = "jupblb";
        };
      };
    };
  };
}
