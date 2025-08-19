#!/usr/bin/env bash
#
# gcpa - GCloud Profile Activate
# A fast, interactive gcloud configuration profile switcher using fzf.
# This is the recommended tool for rapidly switching between different
# accounts and their default projects (e.g., dev, staging, prod).

function gcp-act() {
    # Get the list of all available configurations, including which one is active.
    # We use a custom table format for clarity in the fzf preview.
    local configs
    configs=$(gcloud config configurations list --format="table[no-heading](name, is_active, account, project, compute_default_zone)")

    # Use fzf to create an interactive selection menu.
    # The preview window shows the full details of the selected configuration.
    local selection
    selection=$(echo "$configs" | fzf --header "Select a gcloud configuration to activate" \
        --height 40% --ansi \
        --preview 'echo {}' --preview-window=up:3:wrap)

    # If the user selected a configuration (didn't press Esc), proceed.
    if [[ -n "$selection" ]]; then
        # Use awk to extract just the first column (the configuration name).
        local config_name
        config_name=$(echo "$selection" | awk '{print $1}')

        # Activate the selected configuration.
        echo "Activating gcloud configuration: $config_name"
        gcloud config configurations activate "$config_name"
    else
        echo "No configuration selected."
    fi
}