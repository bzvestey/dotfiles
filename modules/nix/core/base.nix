{
  config,
  lib,
  pkgs,
  ...
}:

{
  nix.settings = lib.mkMerge [
    {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
    }
    # Increase the download buffer to 500 MiB on Nix. Lix rejects this setting.
    (lib.mkIf (config.nix.package.pname != "lix") {
      download-buffer-size = 524288000;
    })
  ];

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  fonts.packages = with pkgs; [
    noto-fonts
    nerd-fonts.commit-mono
    cascadia-code
  ];
}
