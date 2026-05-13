{
  description = "NixOS configuration for the Hermes gateway host";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-25.11";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent.url = "github:NousResearch/hermes-agent/1e01b25e76a9258095930c7428c169835fd03059";
  };

  outputs = { nixpkgs, sops-nix, hermes-agent, ... }: {
    nixosConfigurations.hermes = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [
        ./configuration.nix
        sops-nix.nixosModules.sops
        hermes-agent.nixosModules.default
      ];
    };
  };
}

