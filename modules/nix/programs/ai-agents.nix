{ lib, pkgs, ... }:

{
  nixpkgs.overlays = [
    (_final: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_pyFinal: pyPrev: {
          # Modal 1.6.2 caps setuptools below the version in our pinned nixpkgs.
          modal = pyPrev.modal.overridePythonAttrs (
            old:
            lib.optionalAttrs (old.version == "1.6.2") {
              postPatch = old.postPatch + ''
                substituteInPlace pyproject.toml --replace-fail 'setuptools>=83,<84' 'setuptools>=83'
              '';
            }
          );
        })
      ];
    })
  ];

  environment.variables.MATRIX_DM_AUTO_THREAD = "true";

  systemd.user.units."hermes-gateway.service" = {
    overrideStrategy = "asDropin";
    text = ''
      [Service]
      Environment=MATRIX_DM_AUTO_THREAD=true
    '';
  };

  environment.systemPackages =
    let
      inherit (pkgs.llm-agents) hermes-agent hermes-desktop hermes-hud;
      patchedHermes = hermes-agent.override {
        hermes-agent-unwrapped = hermes-agent.unwrapped.overridePythonAttrs (
          old:
          lib.optionalAttrs (old.version == "1.1.1") {
            pythonRelaxDeps = old.pythonRelaxDeps ++ [ "httptools" ];
            # The unwrapped derivation uses the fork's version, while the wheel uses upstream metadata.
            dontCheckPythonMetadata = true;
          }
        );
      };
    in
    [
      patchedHermes
      (hermes-desktop.override { hermes-agent = patchedHermes; })
      hermes-hud
    ];
}
