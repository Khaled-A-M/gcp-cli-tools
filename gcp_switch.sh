#!/usr/bin/env bash
#
# gcp-switch - Unified GCP Project Switcher
# A powerful, interactive script that lists projects across ALL authenticated
# gcloud accounts and allows you to switch to any of them.
# Useful when you need a unified view without switching configurations first.

function gcp-switch() {
    # Create a temporary file to hold the merged project list.
    # Using mktemp is a secure best practice.
    local temp_projects_file
    temp_projects_file=$(mktemp) || return 1 # Exit if mktemp fails

    # Use a "while read" loop to safely process each account, one per line.
    gcloud auth list --format="value(account)" | while read -r account; do
        # Provide feedback to the user about which account is being processed.
        # Send this progress to stderr (&2) so it doesn't pollute our fzf input.
        echo "Fetching projects for $account..." >&2

        # For each account, list its projects and append to the temp file.
        # The "|| true" prevents the loop from exiting if one account fails (e.g., expired credentials).
        gcloud projects list --account="$account" --format="table[no-heading](projectId, name)" | \
          awk -v acc="$account" '{printf "%-40s %-40s | %s\n", $1, $2, acc}' >> "$temp_projects_file" || true
    done

    # Check if any projects were found at all.
    if [[ ! -s "$temp_projects_file" ]]; then
        echo "No projects found for any authenticated accounts. Please run 'gcloud auth login' for the necessary accounts." >&2
        rm "$temp_projects_file"
        return 1
    fi

    # Use fzf to create the interactive menu from our merged list.
    local selection
    selection=$(cat "$temp_projects_file" | fzf --header "Select a GCP Project ([Project ID] | [Project Name] | [Account])" --height 50% --ansi)

    # Clean up the temporary file immediately.
    rm "$temp_projects_file"

    if [[ -n "$selection" ]]; then
        # Extract the project ID (first column) and account (last column, after the pipe).
        local project_id
        project_id=$(echo "$selection" | awk '{print $1}')
        local account_id
        account_id=$(echo "$selection" | awk -F '| ' '{print $2}')

        # Set the active account first, then the project.
        echo "Switching active account to: $account_id"
        gcloud config set account "$account_id"

        echo "Switching active project to: $project_id"
        gcloud config set project "$project_id"
    else
        echo "No project selected."
    fi
}