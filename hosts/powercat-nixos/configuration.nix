# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ inputs, pkgs, ... }:

{
  imports = [ inputs.dux-greeter.nixosModules.default ];
  nix = {
    package = pkgs.nixVersions.latest;
    extraOptions = ''
      experimental-features = nix-command flakes
      extra-substituters = https://devenv.cachix.org
      extra-trusted-public-keys = devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw=
    '';
  };

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.loader.efi.canTouchEfiVariables = true;

  zramSwap = { enable = true; memoryPercent = 50; };

  networking.hostName = "powercat-nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;
  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };
  console.font = "Lat2-Terminus16";
  console.keyMap = "us";
  # Fcitx5 is configured per user in home.nix (including its systemd service).

  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia.open = true;

  # Dux Greeter replaces GDM; take effect at the next boot, not mid-session.
  services.displayManager.gdm.enable = false;
  services.displayManager.defaultSession = "hyprland";
  programs.dms-greeter = {
    enable = true;
    compositor.name = "hyprland";
    configHome = "/home/song";
  };

  # Hyprland
  programs.hyprland = {
    enable = true;
    withUWSM = false;
  };

  virtualisation.docker.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  hardware.bluetooth.enable = true;

  # GUI manager (pairs with the blueman-applet user service in home.nix);
  # without this only `bluetoothctl` is available.
  services.blueman.enable = true;

  services.tailscale.enable = true;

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

  services.gnome.gnome-keyring.enable = true;

  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
  };

  programs.zsh.enable = true;
  users.defaultUserShell = pkgs.zsh;
  users.users."song" = {
    isNormalUser = true;
    description = "song";
    extraGroups = [ "networkmanager" "wheel" "docker" "audio" "dialout" ];
  };

  # Install firefox.
  programs.firefox.enable = true;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  system.stateVersion = "26.11"; # Did you read the comment?
}
