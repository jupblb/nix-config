{ config, inputs, lib, pkgs, ... }: {
  age.secrets = {
    authelia_jwt_secret             = {
      file = ./secret/authelia_jwt_secret.age;
    };
    authelia_storage_encryption_key = {
      file = ./secret/authelia_storage_encryption_key.age;
    };
    cloudflared_credentials         = {
      file = ./secret/cloudflared_credentials.age;
    };
    github_runner                   = { file = ./secret/github_runner.age; };
  };

  boot = {
    initrd.availableKernelModules =
      [ "ahci" "nvme" "sd_mod" "usb_storage" "usbhid" "xhci_pci" ];
    kernel               =
      { sysctl = { "fs.inotify.max_user_watches" = "409600"; }; };
    kernelModules        = [ "kvm-intel" ];
    loader               = {
      efi          = { canTouchEfiVariables = true; };
      systemd-boot = { enable = true; };
    };
    supportedFilesystems = [ "zfs" ];
    zfs                  = {
      forceImportRoot              = false;
      requestEncryptionCredentials = false;
    };
  };

  console = {
    earlySetup = true;
    font       = "${pkgs.terminus_font}/share/consolefonts/ter-v32n.psf.gz";
    keyMap     = "pl";
  };

  environment = {
    sessionVariables = {
      LIBVA_DRIVER_NAME    = "iHD";
      NIXPKGS_ALLOW_UNFREE = "1";
    };
    shellAliases     = { fhs = "${pkgs.steam-run}/bin/steam-run \$SHELL"; };
    systemPackages   =
      with pkgs; [ file unzip pciutils usbutils wakeonlan ];
  };

  fileSystems = {
    "/"              = {
      device = "/dev/disk/by-label/nixos";
      fsType = "xfs";
    };
    # zpool create -f -o ashift=12 \
    #   -O encryption=on -O keyformat=passphrase -O xattr=sa
    #   -O acltype=posixacl -m legacy backup mirror \
    #   ata-Lexar_480GB_SSD_K46106J005198 ata-Lexar_480GB_SSD_K46106J005201
    "/backup"        = {
      device  = "backup";
      fsType  = "zfs";
      options = [ "noauto" ];
    };
    "/boot"          = {
      device = "/dev/disk/by-uuid/E668-E8D2";
      fsType = "vfat";
    };
    "/data"          = {
      device = "/dev/disk/by-label/data";
      fsType = "ext4";
    };
  };

  fonts = { enableDefaultPackages = true; };

  hardware = {
    cpu.intel                     = { updateMicrocode = true; };
    enableRedistributableFirmware = true;
    graphics                      = {
      enable        = true;
      extraPackages = with pkgs;
        [ intel-compute-runtime intel-media-driver vpl-gpu-rt ];
    };
  };

  home-manager = {
    extraSpecialArgs = { inherit inputs; };

    users.jupblb = {
      nixpkgs.overlays = [
        (_: _: {
          amp-cli = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.amp;
        })
        (_: _: { codex = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.codex; })
      ];

      home     = {
        file         = {
          ".ssh/id_ed25519".source     = "/etc/ssh/ssh_host_ed25519_key";
          ".ssh/id_ed25519.pub".source = "/etc/ssh/ssh_host_ed25519_key.pub";
        };
        stateVersion = config.system.stateVersion;
      };
      imports  = [
        ../home-manager
        ../home-manager/amp.nix
        ../home-manager/fish
        ../home-manager/lf
        ../home-manager/neovim
        ../home-manager/rex.nix
      ];
      programs = {
        fish.functions = {
          zfs-backup-unlock =
            builtins.readFile ./config/zfs-backup-unlock.fish;
        };

        git-credential-oauth = { extraFlags = [ "-device" ]; };

        rex = { sshGuard = false; };

        ssh = { enable = lib.mkForce false; };
      };
      services = { rex.enable = true; };
    };

    useUserPackages = true;
  };

  i18n = {
    defaultLocale    = "pl_PL.UTF-8";
    supportedLocales = [ "en_US.UTF-8/UTF-8" "pl_PL.UTF-8/UTF-8" ];
  };

  imports = [
    # inputs.determinate.nixosModules.default
    inputs.agenix.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
  ];

  networking = {
    domain      = "kielbowi.cz";
    firewall    =
      let caddy = [ 80 443 ];
      in {
        allowedTCPPorts  = caddy;
        allowedUDPPorts  = caddy;
      };
    hostId      = "ce5e3a09";
    hostName    = "dionysus";
    nameservers = [ "1.1.1.1" "8.8.8.8" ];
    useDHCP     = true;
    wireless    = { enable = false; };
  };

  nix = {
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      trusted-users         = [ "root" "jupblb" ];
    };
  };

  nixpkgs = { config.allowUnfree = true; };

  programs = {
    bash        = {
      completion     = { enable = true; };
      enableLsColors = true;
    };
    fish        = { enable = true; };
    gnupg.agent = {
      enable          = true;
      pinentryPackage = pkgs.pinentry-curses;
    };
    screen      = { enable = true; };
    ssh         = { startAgent = true; };
  };

  security = { rtkit.enable = true; };

  services = {
    acpid.enable = true;

    audiobookshelf = {
      enable = true;
      port   = 8032;
    };

    authelia.instances.default = {
      enable   = true;
      secrets  = {
        jwtSecretFile            = config.age.secrets.authelia_jwt_secret.path;
        storageEncryptionKeyFile =
          config.age.secrets.authelia_storage_encryption_key.path;
      };
      settings = {
        access_control         = {
          default_policy = "one_factor";
          rules          = [ {
            domain   = "linkding.kielbowi.cz";
            policy   = "one_factor"; # Config bug, can't be bypassed at home.
          } {
            domain   = "prowlarr.kielbowi.cz";
            policy   = "bypass";
          } {
            domain    = "files.kielbowi.cz";
            policy    = "bypass";
            # https://github.com/filebrowser/filebrowser/issues/1827#issuecomment-1047777732
            resources = [
              "^/api/public/dl/*" "/share/*" "/static/js/*" "/static/css/*"
              "/static/img/*" "/static/themes/*" "/static/fonts/*"
            ];
          } {
            domain    = "go.kielbowi.cz";
            policy    = "bypass";
            resources = [ "^/.+" ];
          } ];
        };
        authentication_backend = {
          file.path              = "/var/lib/authelia-default/authelia.yaml";
          password_reset.disable = true;
        };
        notifier               = {
          filesystem = { filename = "/var/lib/authelia-default/authelia.log"; };
        };
        server                 = { address = "tcp://:9092/"; };
        session                = { domain = "kielbowi.cz"; };
        storage                = {
          local.path = "/var/lib/authelia-default/authelia.sqlite";
        };
      };
    };

    bazarr = {
      enable = true;
      group  = "users";
      user   = "sonarr";
    };

    caddy = {
      email        = "caddy@kielbowi.cz";
      enable       = true;
      virtualHosts =
        let
          auth_proxy         = ''
            forward_auth http://127.0.0.1:9092 {
                uri /api/verify?rd=https://auth.kielbowi.cz/
                copy_headers Remote-User Remote-Groups Remote-Name Remote-Email
            }
          '';
          reverse_auth_proxy = port: {
            extraConfig = auth_proxy +
              "reverse_proxy http://127.0.0.1:${toString(port)}";
        };
        in {
          "audiobook.kielbowi.cz"    = {
            extraConfig = "reverse_proxy http://127.0.0.1:8032";
          };
          "auth.kielbowi.cz"         = {
            extraConfig = "reverse_proxy http://127.0.0.1:9092";
          };
          "bazarr.kielbowi.cz"       =
            reverse_auth_proxy(config.services.bazarr.settings.general.port);
          "files.kielbowi.cz"        =
            reverse_auth_proxy(config.services.filebrowser.settings.port);
          "go.kielbowi.cz"           =
            reverse_auth_proxy(config.services.chhoto-url.settings.port);
          "komga.kielbowi.cz"        =
            reverse_auth_proxy(config.services.komga.settings.server.port);
          "linkding.kielbowi.cz"     = reverse_auth_proxy(9090);
          "prowlarr.kielbowi.cz"     =
            reverse_auth_proxy(config.services.prowlarr.settings.server.port);
          "radarr.kielbowi.cz"       =
            reverse_auth_proxy(config.services.radarr.settings.server.port);
          "sonarr.kielbowi.cz"       =
            reverse_auth_proxy(config.services.sonarr.settings.server.port);
          "transmission.kielbowi.cz" =
            reverse_auth_proxy(config.services.transmission.settings.rpc-port);
        };
    };

    calibre-web = {
      enable  = true;
      group   = "users";
      options = {
        calibreLibrary       = "/data/calibre";
        enableBookConversion = true;
        enableBookUploading  = true;
      };
    };

    chhoto-url = {
      enable = true;
      settings = {
        port        = 4567;
        public_mode = true;
        site_url    = "https://go.kielbowi.cz";
      };
    };

    cloudflared = {
      enable  = true;
      tunnels = {
        "1aa88ef4-665b-41f7-bb26-81a09be0a462" = {
          credentialsFile =
            config.age.secrets.cloudflared_credentials.path;
          default         = "http_status:404";
          ingress         = {
            "calibre.kielbowi.cz"  = "http://localhost:8083";
            "jellyfin.kielbowi.cz" = "http://localhost:8096";

            "dionysus.kielbowi.cz" = "ssh://localhost:22";
          };
        };
      };
    };

    filebrowser = {
      enable   = true;
      group    = "users";
      settings = {
        noauth = true;
        port   = 8085;
        root   = "/var/lib/filebrowser-root";
      };
    };

    flaresolverr = { enable = true; };

    fstrim = { enable = true; };

    fwupd = { enable = true; };

    github-runners =
      let
        repos  = [ "awesome-neovim-sorted" "invoice" "justee" ];
        runner = name: {
          enable    = true;
          ephemeral = true;
          replace   = true;
          url       = "https://github.com/jupblb/${name}";
          tokenFile = config.age.secrets.github_runner.path;
        };
      in lib.genAttrs repos runner;

    iperf3 = {
      enable       = true;
      openFirewall = true;
    };

    jellyfin = {
      enable       = true;
      group        = "users";
      openFirewall = true;
    };

    komga = {
      enable   = true;
      group    = "users";
      settings = { server.port = 6428; };
    };

    lidarr = {
      enable = true;
      group  = "users";
    };

    openssh = {
      enable   = true;
      settings = {
        PermitRootLogin = "no";
      };
    };

    prowlarr = {
      enable   = true;
      settings = {
        auth   = {
          method   = "External";
          required = "DisabledForLocalAddresses";
        };
      };
    };

    pulseaudio = { enable = false; };

    radarr = {
      enable = true;
      group  = "users";
      user   = "sonarr";
    };

    smartd = {
      autodetect    = false;
      devices       = [
        { device = "/dev/disk/by-id/ata-Lexar_480GB_SSD_K46106J005201"; }
        { device = "/dev/disk/by-id/ata-Lexar_480GB_SSD_K46106J005198"; }
        { device = "/dev/disk/by-id/ata-ST8000VN0022-2EL112_ZA1DT3QD"; }
        { device = "/dev/nvme0n1"; }
      ];
      enable        = true;
      extraOptions  = [ "--interval=7200" "-A /var/log/smartd/" ];
    };

    sonarr = {
      enable = true;
      group  = "users";
    };

    sshguard = { enable = true; };

    transmission = {
      enable   = true;
      group    = "users";
      package  = pkgs.transmission_4;
      settings = {
        download-dir         = "/data/downloads";
        incomplete-dir       = "/data/downloads/.incomplete";
        ratio-limit          = 0;
        ratio-limit-enabled  = true;
        rpc-host-whitelist   = "transmission.kielbowi.cz";
        umask                = 2;
      };
    };

    xserver = {
      videoDrivers = [ "modesetting" ];
      xkb          = { layout = "pl"; };
    };

    zfs.autoScrub = {
      enable   = true;
      interval = "monthly";
    };
  };

  system.activationScripts.bin-bash = lib.stringAfter [ "usrbinenv" ] ''
    ln -sfn ${pkgs.bashInteractive}/bin/bash /bin/bash
  '';

  system.stateVersion = "22.05";

  systemd.tmpfiles.rules = [
    "L+ /var/lib/filebrowser-root/documents - - - - /backup/jupblb/Documents"
    "L+ /var/lib/filebrowser-root/pictures - - - - /backup/jupblb/Pictures"
    "L+ /var/lib/filebrowser-root/movies - - - - /data/movies"
    "L+ /var/lib/filebrowser-root/shows - - - - /data/shows"
  ];

  swapDevices = [ { device = "/dev/disk/by-label/swap"; } ];

  time.timeZone = "Europe/Warsaw";

  users.users.jupblb = {
    description     = "Michal Kielbowicz";
    extraGroups     = [ "docker" "podman" "wheel" ];
    initialPassword = "changeme";
    isNormalUser    = true;
    linger          = true;
    openssh         = {
      authorizedKeys.keyFiles = [ ./secret/id_ed25519.pub ];
    };
    shell           = pkgs.fish;
  };

  virtualisation = {
    docker         = { enable = true; };
    oci-containers = {
      backend    = "podman";
      containers = {
        linkding       = {
          environment = {
            LD_ENABLE_AUTH_PROXY          = "True";
            LD_AUTH_PROXY_USERNAME_HEADER = "HTTP_REMOTE_USER";
            LD_AUTH_PROXY_LOGOUT_URL      = "authelia.kielbowi.cz/logout";
          };
          image       = "sissbruecker/linkding";
          ports       = [ "9090:9090" ];
          volumes     = [ "/data/linkding:/etc/linkding/data" ];
        };
      };
    };
    podman         = {
      autoPrune     = { enable = true; };
      enable        = true;
      extraPackages = with pkgs; [ zfs ];
    };
  };
}
