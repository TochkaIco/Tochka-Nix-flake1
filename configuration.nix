# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, lib, ... }:

let
  envFilePath = /home/tochka/nix/.env;
  altEnvFilePath = /etc/nixos/.env;

  hasEnvFile = builtins.pathExists envFilePath;
  hasAltEnvFile = builtins.pathExists altEnvFilePath;

  envContent =
    if hasEnvFile then builtins.readFile envFilePath
    else if hasAltEnvFile then builtins.readFile altEnvFilePath
    else "";

  parseEnvLine = line:
    let
      trimmed = lib.strings.trim line;
      isComment = lib.hasPrefix "#" trimmed;
      hasEqual = lib.hasInfix "=" trimmed;
    in
    if !isComment && hasEqual then
      let
        parts = lib.splitString "=" trimmed;
        key = lib.strings.trim (builtins.elemAt parts 0);
        val = lib.strings.trim (lib.concatStringsSep "=" (builtins.tail parts));
      in
      { name = key; value = val; }
    else
      null;

  lines = lib.splitString "\n" envContent;
  parsedPairs = lib.filter (x: x != null) (map parseEnvLine lines);
  envVars = builtins.listToAttrs parsedPairs;

  enableNvidiaEnvVar = builtins.getEnv "ENABLE_NVIDIA";
  enableNvidiaRaw =
    if enableNvidiaEnvVar != "" then enableNvidiaEnvVar
    else (envVars.ENABLE_NVIDIA or "true");
  enableNvidia = enableNvidiaRaw == "true" || enableNvidiaRaw == "1" || enableNvidiaRaw == "yes";
in
{
  imports = [
    # Include hardware configuration from system path /etc/nixos/hardware-configuration.nix
    /etc/nixos/hardware-configuration.nix
  ];

  programs.hyprland.enable = true;

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.graceful = true;
  boot.loader.efi.canTouchEfiVariables = false;
  boot.loader.systemd-boot.configurationLimit = 5;

  nix.settings.experimental-features = ["nix-command" "flakes"];

  nix.settings = {
    max-jobs = 15;
    cores = 7;
  };

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  networking.firewall = {
    enable = true;
    allowedUDPPorts = [ 27015 ];
    allowedTCPPorts = [ 80 443 27015 27036 ];
    allowedUDPPortRanges = [
      { from = 4000; to = 4007; }
      { from = 8000; to = 8010; }
    ];
  };

  # Set your time zone.
  time.timeZone = "Europe/Stockholm";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sv_SE.UTF-8";
    LC_IDENTIFICATION = "sv_SE.UTF-8";
    LC_MEASUREMENT = "sv_SE.UTF-8";
    LC_MONETARY = "sv_SE.UTF-8";
    LC_NAME = "sv_SE.UTF-8";
    LC_NUMERIC = "sv_SE.UTF-8";
    LC_PAPER = "sv_SE.UTF-8";
    LC_TELEPHONE = "sv_SE.UTF-8";
    LC_TIME = "sv_SE.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  services.tailscale.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."tochka" = {
    isNormalUser = true;
    description = "Sasha Romanova";
    extraGroups = [ "networkmanager" "wheel" "docker" "gamemode" "dialout" ];
    packages = with pkgs; [
    #  thunderbird
    ];
  };


  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Nix garbage collection setup
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.settings.auto-optimise-store = true;

  # Home Manager Settings
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";

  # Load your separate home.nix file here:
  home-manager.users.tochka = import ./home.nix;

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      # Function to grab all arguments from the previous command (!*)
      function __history_previous_args
        echo (string replace -r '^\S+\s*' "" -- $history[1])
      end

      # Function to grab the last argument from the previous command (!$)
      function __history_last_arg
      	echo (string split -r -m1 ' ' -- $history[1])[2]
      end

      function __history_one
      	echo $history[1]
      end
  
      # Native expansions on Space or Enter
      abbr -a !! --position anywhere --function __history_one
      abbr -a '!*' --position anywhere --function __history_previous_args
      abbr -a '!$' --position anywhere --function __history_last_arg
    '';
  }; 

  virtualisation.docker.enable = true; 

  environment.sessionVariables = {
    GTK_USE_PORTAL = "1";

    WLR_NO_HARDWARE_CURSORS = "0";
    NIXOS_OZONE_WL = "1";
  };

  # Aliases
  environment.shellAliases = {
    # Bash
    ll = "ls -l";

    # Git
    gs = "git status";
    gl = "git log";
    gds = "git diff --staged";
    ga = "git add .; git status";
    gc-m = "git commit -m";
    gp = "git push";

    # Laravel
    sail = "./vendor/bin/sail";
    sailupd = "sail down; sail up -d; sail npm run dev";
    laratest = "composer run format; sail pest; vendor/bin/rector; git add .; git status";

    # NixOs
    rebuild = "cd /home/tochka/nix; git add .; git status; sudo nixos-rebuild switch --impure --flake /home/tochka/nix/.#nixos";
    rebuild-intensive = "cd /home/tochka/nix; git add .; git status; sudo nixos-rebuild switch --impure --flake /home/tochka/nix/.#nixos --max-jobs 20 --cores 10";
    updatere = "cd /home/tochka/nix; git add .; git status; sudo nix flake update";
    garbage-clean = "sudo nix-collect-garbage -d";
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
      };
    };
  };

  services.blueman.enable = true;

  # Graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  services.xserver.videoDrivers = lib.optionals enableNvidia [ "nvidia" ];

  hardware.nvidia = lib.mkIf enableNvidia {
    # Modesetting is required for most modern desktop environments (e.g., Wayland)
    modesetting.enable = true;

    # Enable power management options (helps prevent issues with suspend/resume)
    powerManagement.enable = false;
    powerManagement.finegrained = false;

    # Enable the NVIDIA settings menu
    nvidiaSettings = true;

    # Select the appropriate driver package
    package = config.boot.kernelPackages.nvidiaPackages.stable;

    # Set open-source kernel modules (recommended true for Turing/RTX 20 series or newer)
    open = true;

    prime = {
      # Enable offload mode (renders apps on dGPU only when requested)
      offload = {
        enable = true;
        enableOffloadCmd = true; # Adds the `nvidia-offload` wrapper command
      };

      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:1:0:0";
    };
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      # Modern Nerd Fonts for terminal icons & glyphs
      nerd-fonts.fira-code
      nerd-fonts.jetbrains-mono
    ];

    fontconfig.defaultFonts = {
      monospace = [ "JetBrainsMono Nerd Font" "FiraCode Nerd Font" ];
    };
  };

  services.flatpak.enable = true;

  services.printing.logLevel = "debug";

  programs.gpu-screen-recorder.enable = true;

  services.clamav = {
    daemon.enable = true;
    updater.enable = true;
    updater.interval = "daily";
  }; 

  programs.gamemode.enable = true; 
 
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
     # System
     home-manager
     networkmanagerapplet
     wf-recorder
     kdePackages.dolphin
     zip
     unzip 
     gamescope
     setserial
     appimage-run

     # CLI
     vis
     fzf
     btop
     fastfetch
     git
     wget
     kitty
     foot
     tree
     nmap
     arp-scan
     tigervnc
     ptouch-print
     imagemagick 
     cloudflared
     mdcat
     pandoc
     python3Packages.weasyprint

     # Regular Apps
     telegram-desktop
     signal-desktop
     vesktop
     spotify
     chromium
     spicetify-cli
     rnote
     gimp
     texmaker 
     libreoffice
     headlamp
     putty

     r2modman
 
     freecad

     # School-related
     # cisco-packet-tracer_9
     arduino-cli

     # Programming
     vscode
     jetbrains.phpstorm
     jetbrains.webstorm
     jetbrains.pycharm
     argocd

     opencode
     antigravity-ide

     laravel
     (php85.withExtensions ({ enabled, all }: enabled ++ [
       all.pdo_sqlite
       all.pdo_mysql
       all.mbstring
       all.xml
       all.curl
       all.zip
     ]))
     php85Packages.composer
     nodejs_26
     python3
   ];

  programs.steam = {
    enable = true;
    protontricks.enable = true;
    gamescopeSession.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.05"; # Did you read the comment?

}
