{
  config,
  lib,
  pkgs,
  ...
}:

let
  corePackages =
    (import ../../modules/nix/programs/core.nix { inherit pkgs; }).environment.systemPackages;
  localModule = builtins.getEnv "DOTFILES_WORK_MAC_MODULE";
in
{
  imports = [
    # Import core nix modules
    ../../modules/nix/core/base.nix
    ../../modules/nix/core/time.nix
    ../../modules/nix/core/users.nix
    ../../modules/nix/core/secrets.nix

    # Import core nix-darwin modules
    ../../modules/nix-darwin/core/settings.nix
    ../../modules/nix-darwin/core/users.nix
    ./homebrew.nix

    # Include nix program configurations
    ../../modules/nix/programs/browsers.nix
    ../../modules/nix/programs/files.nix
    ../../modules/nix/programs/terminal.nix
  ]
  ++ lib.optional (localModule != "") (/. + localModule);

  networking.hostName = "bryan-work-mac";
  networking.computerName = config.networking.hostName;

  home-manager.users.${config.myConfig.user.name} = import ./home.nix;

  environment = {
    systemPath = [ "${config.myConfig.user.home}/.local/bin" ];

    systemPackages =
      lib.filter (lib.meta.availableOn pkgs.stdenv.hostPlatform) corePackages
      ++ (with pkgs; [
        vim
        just-lsp
        darwin-rebuild
        herdr

        uv
        go
        rustup
        clang
        gcc
        llvm
        kubectl
        jq
        k9s
        devenv
        zellij
        dive

        llm-agents.amp
        llm-agents.claude-code
      ]);
  };

  nix = {
    package = pkgs.lix;

    settings.extra-substituters = [
      "https://cache.numtide.com"
      "https://devenv.cachix.org"
    ];
    settings.extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
    ];
  };

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 5;

  # The platform the configuration will be used on.
  nixpkgs.hostPlatform = "aarch64-darwin";

  nixpkgs.overlays = [
    (_final: prev: {
      atuin = prev.atuin.overrideAttrs (_oldAttrs: {
        doCheck = false;
      });
    })
  ];
}
