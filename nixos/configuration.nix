{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./networking.nix
  ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  networking.hostName = "hermes-gateway-01";
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 ];

  services.openssh.enable = true;
  services.openssh.settings.PasswordAuthentication = false;
  users.users.root.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILGNHQoEUKZ6KLKQ7wo7p3LrBCE5XdGjKxBPjtDeMH2W jacbaile@Jacobs-MacBook-Pro.local"
  ];

  environment.systemPackages = with pkgs; [
    curl
    fd
    git
    jq
    nodejs_22
    openssh
    ripgrep
    tmux
    uv
    vim
  ];

  sops.age.keyFile = "/var/lib/sops-nix/key.txt";
  sops.secrets."hermes-env" = {
    sopsFile = ./secrets/hermes.env.bin;
    format = "binary";
    owner = config.services.hermes-agent.user;
    group = config.services.hermes-agent.group;
    mode = "0400";
  };

  services.hermes-agent = {
    enable = true;
    configFile = ./hermes-config.yaml;
    environmentFiles = [ config.sops.secrets."hermes-env".path ];
    documents."SOUL.md" = ./SOUL.md;
    extraDependencyGroups = [ "messaging" ];
    extraArgs = [ "run" "-v" ];
    extraPackages = with pkgs; [
      bash
      coreutils
      curl
      fd
      git
      jq
      nodejs_22
      openssh
      ripgrep
      tmux
      uv
    ];
  };

  system.stateVersion = "25.11";
}
