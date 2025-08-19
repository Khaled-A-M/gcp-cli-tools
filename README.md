# GCP CLI Productivity Scripts

A collection of POSIX-compliant shell scripts designed to accelerate daily workflows with the `gcloud` command-line tool. These scripts use `fzf` to provide a fast, interactive interface for switching between Google Cloud configurations and projects.

## Prerequisites

Before using these scripts, you must have the following tools installed:

1.  **[Google Cloud SDK](https://cloud.google.com/sdk/docs/install)** (`gcloud`)
2.  **[fzf](https://github.com/junegunn/fzf#installation)** (A command-line fuzzy finder)
3.  A POSIX-compliant shell (e.g., `bash` or `zsh`).

---

## Scripts Overview

### 1. `gcpa` - Fast GCloud Profile Activation

This is the recommended tool for daily use. It provides an interactive menu to quickly switch between your named `gcloud` configurations.

**What it does:**
*   Lists all your pre-defined `gcloud` configurations.
*   Allows you to fuzzy-find and select a configuration.
*   Runs `gcloud config configurations activate <selected_name>`.

**Why it's useful:**
*   **Extremely Fast:** It makes a single, local call to `gcloud` and is nearly instantaneous.
*   **Correct Abstraction:** It operates on named profiles, which is the robust way to manage different identities, default projects, and settings.
*   **No Auth Failures:** It won't fail if a configuration has stale credentials; the failure will correctly happen on the *next* command you run, prompting you to re-authenticate.

**Usage:**
Simply run `gcp-act` in your terminal.