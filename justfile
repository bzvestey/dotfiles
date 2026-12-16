# Update flake inputs
update:
    nix flake update
    just sync-backgrounds

# Update only the llm-agents flake input
update-llm-agents:
    nix flake update llm-agents

# Evaluate every supported system and check source formatting
check:
    nix flake check path:. --all-systems --no-build
    nixfmt --check $(find . -path './.direnv' -prune -o -type f -name '*.nix' -print)

# Sync backgrounds from samba share
sync-backgrounds:
    #!/usr/bin/env bash
    if mountpoint -q ~/storage && [ -d ~/storage/photos/backgrounds ]; then
        echo "Syncing backgrounds..."
        mkdir -p ~/Pictures/backgrounds
        rsync -av --update ~/storage/photos/backgrounds/ ~/Pictures/backgrounds/
    else
        echo "Samba share ~/storage not connected or backgrounds folder not found, skipping background sync."
    fi

# Switch to the current system configuration
switch host=`hostname`:
    sudo nixos-rebuild switch --flake .#{{host}}

# Switch to the current system configuration on darwin
switch-darwin host=`hostname`:
    #!/usr/bin/env bash
    set -e
    local_module="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/bryan-work-mac.nix"
    if [[ "{{host}}" == bryan-work-mac && -f "$local_module" ]]; then
        sudo env DOTFILES_WORK_MAC_MODULE="$local_module" darwin-rebuild switch --flake ".#{{host}}" --impure
    else
        sudo darwin-rebuild switch --flake ".#{{host}}"
    fi

# Setup as new boost config for the current system configuration
boot host=`hostname`:
    sudo nixos-rebuild boot --flake .#{{host}}

# Update system firmware
firmware:
    fwupdmgr refresh --force
    fwupdmgr get-updates
    fwupdmgr update

# Clean up old generations and optimise the store
clean:
    sudo nix-collect-garbage -d
    nix-store --optimise
