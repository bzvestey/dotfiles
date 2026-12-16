{
  pkgs,
  ...
}:

{
  imports = [
    # Core home-manager configuration
    ../../modules/home/core.nix

    # Program configurations
    ../../modules/home/atuin.nix
    ../../modules/home/git.nix
    ../../modules/home/jujutsu.nix
    ../../modules/home/k9s.nix
    ../../modules/home/ssh.nix
    ../../modules/home/starship.nix
    ../../modules/home/vscode.nix
    ../../modules/home/yazi.nix
    ../../modules/home/zed.nix
    ../../modules/home/zsh.nix
  ];

  programs.vscode.profiles.default.extensions = with pkgs.vscode-extensions; [
    streetsidesoftware.code-spell-checker
    dbaeumer.vscode-eslint
    esbenp.prettier-vscode
    vscjava.vscode-java-pack
    mechatroner.rainbow-csv
    pkgs.vscode-extensions."4ops".terraform
    anthropic.claude-code
  ];
}
