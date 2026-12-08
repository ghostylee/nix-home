{ inputs, pkgs, ... }:

{
  imports = [ inputs.dux-greeter.nixosModules.default ];
  nix = {
    package = pkgs.nixVersions.latest;
    extraOptions = ''
      experimental-features = nix-command flakes
    '';
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  #boot.kernelPatches = [ {
    #name = "fsverity-config";
    #patch = null;
    #extraConfig = ''
      #FS_VERITY y
    #'';
  #}];

  console.font = "Lat2-Terminus16";
  console.keyMap = "us";
  i18n = {
    defaultLocale = "en_US.UTF-8";
    inputMethod = {
      enable = true;
      type = "fcitx5";
      fcitx5.addons = with pkgs; [ fcitx5-rime ];
    };
  };

  zramSwap.enable = true;

  networking.networkmanager.enable = true;

  # Two NICs, declared as named NetworkManager profiles:
  #   corporate   (enp0s25): DHCP, carries the only default route.
  #   engineering (enp9s0, 10.10.100.0/23): never takes the default route, but
  #     routes Anthropic/Claude traffic (api.anthropic.com, claude.ai,
  #     claude.com) via the 10.10.100.1 gateway.
  #     Range from https://docs.anthropic.com/en/api/ip-addresses
  #     downloads.claude.ai (Claude Code release binaries) is on a separate
  #     GCP load-balancer IP (35.190.46.17), not in Anthropic's range.
  networking.networkmanager.ensureProfiles.profiles.corporate = {
    connection = {
      id = "corporate";
      type = "ethernet";
      interface-name = "enp0s25";
      autoconnect-priority = 10;
    };
    ipv4.method = "auto";
    ipv6.method = "auto";
  };

  networking.networkmanager.ensureProfiles.profiles.engineering = {
    connection = {
      id = "engineering";
      type = "ethernet";
      interface-name = "enp9s0";
      autoconnect-priority = 10;
    };
    ipv4 = {
      method = "auto";
      never-default = true;
      route1 = "160.79.104.0/23,10.10.100.1";
      route2 = "35.190.46.17/32,10.10.100.1"; # downloads.claude.ai
    };
    ipv6 = {
      method = "auto";
      never-default = true;
    };
  };

  hardware.bluetooth.enable = true;

  # Post-quantum key exchange only: drop the classical curve25519 / DH-GEX
  # fallbacks from the NixOS default list. Both are PQ + X25519 hybrids.
  # Clients need OpenSSH >= 8.5 (sntrup761) or >= 9.9 (ML-KEM).
  services.openssh = {
    enable = true;
    settings.KexAlgorithms = [
      "mlkem768x25519-sha256"
      "sntrup761x25519-sha512"
      "sntrup761x25519-sha512@openssh.com"
    ];
  };

  virtualisation.docker.enable = true;
  virtualisation.docker.daemon.settings = {
    insecure-registries = [ "gop-docker-stable-local.artifactory.softwaretools.resideo.com" ];
  };

  nixpkgs.config = {
    allowUnfree = true;
    joypixels.acceptLicense = true;
    permittedInsecurePackages = [
      "electron-25.9.0"
      "nix-2.16.2"
    ];
  };

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
    ];
  };

  environment.variables.EDITOR = "vim";

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      wqy_zenhei
      nerd-fonts.jetbrains-mono
      nerd-fonts.fira-mono
      nerd-fonts.caskaydia-mono
      nerd-fonts.blex-mono
      nerd-fonts.commit-mono
      joypixels
      twitter-color-emoji
      source-sans-pro
    ];

    fontconfig = {
      defaultFonts = {
        serif = [ "DejaVu Serif" "WenQuanYi Zen Hei" ];
        sansSerif = [ "DejaVu Sans" "WenQuanYi Zen Hei" ];
        monospace = [ "JetBrainsMono Nerd Font Mono" "WenQuanYi Zen Hei Mono" ];
        emoji = [ "Noto Color Emoji" "Twitter Color Emoji" "JoyPixels" ];
      };
    };
  };

  services = {
    gvfs.enable = true;
    gnome = {
      gnome-keyring.enable = true;
      gnome-online-accounts.enable = true;
    };
    displayManager.defaultSession = "hyprland";
    libinput = {
      enable = true;
      touchpad.naturalScrolling = true;
    };
    xserver = {
      enable = true;
      exportConfiguration = true;
      xkb.layout = "us";
      desktopManager.xterm.enable = false;
      #windowManager.bspwm.enable = true;
    };
    # GDM 51's greeter (mutter 51.1) segfaults in meta_wayland_compositor_new on
    # the NVIDIA 580 driver, leaving no display. Use Dux Greeter on Hyprland instead.
    displayManager.gdm.enable = false;
  };

  programs.dms-greeter = {
    enable = true;
    compositor.name = "hyprland";
    configHome = "/home/song";
  };

  programs.hyprland.enable = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Run unpatched dynamic binaries: Claude Desktop's SSH engine, vendor SDK installers, etc.
  programs.nix-ld.enable = true;

  services.flatpak.enable = true;
  xdg.portal = {
    enable = true;
    config.common = { default = [ "gtk" ]; };
  };

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  users.users.song = {
     isNormalUser = true;
     uid = 1000;
     extraGroups = [ "wheel" "docker" "audio" "dialout"];
  };


  system.stateVersion = "26.05";

  nix.gc.automatic = true;
  nix.gc.dates = "03:15";

  time.timeZone = "America/New_York";
  networking.hostName = "T7910-Song";

}
