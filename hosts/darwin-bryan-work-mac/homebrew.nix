{
  config,
  inputs,
  ...
}:

{
  imports = [ inputs.nix-homebrew.darwinModules.nix-homebrew ];

  nix-homebrew = {
    enable = true;
    user = config.myConfig.user.name;
    autoMigrate = true;
  };

  homebrew = {
    enable = true;
    enableZshIntegration = true;
    global.brewfile = true;

    # Preserve legacy installations such as node@18, which Homebrew can no longer install.
    onActivation.cleanup = "none";

    taps = [
      {
        name = "hashicorp/tap";
        trusted = true;
      }
      {
        name = "nikitabobko/tap";
        trusted = true;
      }
    ];

    brews = [
      "bruno-cli"
      "cairo"
      "cloud-sql-proxy"
      "giflib"
      "git-filter-repo"
      "glab"
      "hashicorp/tap/terraform"
      "helm"
      "herdr"
      "jj"
      "jpeg"
      "k6"
      "kubeseal"
      "libpng"
      "maven"
      "mermaid-cli"
      "node@24"
      "openjdk@21"
      "pango"
      "pixman"
      "pkgconf"
      "python@3.13"
      "terragrunt"
    ];

    casks = [
      "bruno"
      "gcloud-cli"
      "ghostty"
      "nikitabobko/tap/aerospace"
      "rectangle-pro"
      "temurin@21"
    ];
  };
}
