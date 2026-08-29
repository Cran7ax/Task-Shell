<div align="center">

# 🗂️ Task-Shell

### Google Tasks Integration for Quickshell (Illogical Impulse)

**Sync. Manage. Complete.**

A Quickshell integration that brings **Google Tasks** directly into the **Illogical Impulse** desktop shell, so your todo list lives in your sidebar instead of a browser tab.

<br>

[![Python](https://img.shields.io/badge/Python-111111?style=flat-square&logo=python&logoColor=white)](https://www.python.org/)
[![Quickshell](https://img.shields.io/badge/Quickshell-111111?style=flat-square&logo=qt&logoColor=white)](https://quickshell.outfoxxed.me/)
[![Hyprland](https://img.shields.io/badge/Hyprland-111111?style=flat-square&logo=wayland&logoColor=white)](https://hyprland.org/)
[![Google Tasks](https://img.shields.io/badge/Google_Tasks-111111?style=flat-square&logo=google&logoColor=white)](https://developers.google.com/tasks)

</div>

---

## Overview

Most todo apps live outside your workflow — a separate window, a browser tab, another context switch.

Task-Shell explores a different approach:

> **Bring Google Tasks into the desktop shell itself, so checking off a task is as easy as opening your sidebar.**

Task-Shell installs a QML todo widget into your existing Illogical Impulse Quickshell config and syncs it against your real Google Tasks account through a local Python backend.

---

## How It Works

```text
                    ┌─────────────────────┐
                    │   Illogical Impulse │
                    │      Sidebar        │
                    └──────────┬──────────┘
                               │
                               ▼
                    ┌─────────────────────┐
                    │   Task-Shell QML    │
                    │   Todo Widget       │
                    └──────────┬──────────┘
                               │
                               ▼
                    ┌─────────────────────┐
                    │   Python Backend    │
                    │      sync.py        │
                    └──────────┬──────────┘
                               │
                    ┌──────────┴──────────┐
                    ▼                     ▼
          ┌─────────────────┐   ┌─────────────────┐
          │  OAuth / Token  │   │  Google Tasks   │
          │   Management    │   │      API        │
          └────────┬────────┘   └────────┬────────┘
                   │                     │
                   └──────────┬──────────┘
                              ▼
                    ┌─────────────────────┐
                    │   Synced Task List  │
                    │  Create • Edit •    │
                    │  Complete • Delete  │
                    └─────────────────────┘
```

---

## Core Features

### ✅ Native Desktop Integration

* QML todo widget inside the Illogical Impulse sidebar
* No separate app or browser tab required
* Feels like a built-in part of the shell

### 🔄 Google Tasks Sync

* Two-way sync with your real Google Tasks account
* OAuth-based authentication
* Persistent login token, no repeated logins

### 🛠️ Safe Installation

* Automatic backups of existing Todo files before overwrite
* Isolated Python virtual environment
* Credential permissions locked down automatically

### 📝 Task Management

* Inline task editing
* Task completion
* Task deletion

---

## Prerequisites

### Required

* Hyprland
* Quickshell
* Illogical Impulse Quickshell configuration
* Python 3
* Git
* A Google account

Check the required commands:

```bash
quickshell --version
python3 --version
git --version
```

Task-Shell expects the Illogical Impulse Quickshell configuration to exist at:

```text
~/.config/quickshell/ii
```

Verify it:

```bash
ls ~/.config/quickshell/ii
```

If this directory does not exist, Task-Shell cannot install into the expected configuration structure.

---

## Getting Started

### 1. Clone the repository

```bash
git clone https://github.com/Cran7ax/Task-Shell.git
cd Task-Shell
```

### 2. Make the installer executable

```bash
chmod +x install.sh
```

### 3. Run the installer

```bash
./install.sh
```

The installer will:

```text
✓ Check system requirements
✓ Verify Quickshell
✓ Verify the Illogical Impulse configuration
✓ Create required directories
✓ Back up existing Todo files
✓ Install the QML integration
✓ Install the Python backend
✓ Create a Python virtual environment
✓ Install Google API dependencies
✓ Check OAuth configuration
✓ Protect OAuth credentials
✓ Verify the Python backend
```

Existing integration files are backed up before being replaced.

---

## Google OAuth Setup

Task-Shell requires your own Google OAuth credentials. The installer intentionally does **not** create or overwrite your credentials.

### 1. Create a Google Cloud Project

Open the [Google Cloud Console](https://console.cloud.google.com/) and create a new project.

### 2. Enable Google Tasks API

Inside your Google Cloud project, enable:

```text
Google Tasks API
```

### 3. Configure OAuth

Create and configure an OAuth consent screen. Follow Google's setup process for your account and project.

### 4. Create OAuth Credentials

Create an OAuth client for a desktop application, then download the generated credentials JSON file.

Rename it if necessary to:

```text
client_secret.json
```

### 5. Place the Credentials

Create the Task-Shell configuration directory:

```bash
mkdir -p ~/.config/quickshell-google-tasks
```

Copy your OAuth credentials:

```bash
cp /path/to/client_secret.json \
   ~/.config/quickshell-google-tasks/client_secret.json
```

Secure the credentials:

```bash
chmod 600 ~/.config/quickshell-google-tasks/client_secret.json
```

Verify:

```bash
ls -l ~/.config/quickshell-google-tasks/client_secret.json
```

The file should have restrictive permissions similar to:

```text
-rw-------
```

---

## Connect Your Google Account

After installation and OAuth configuration, run the backend once:

```bash
~/.config/quickshell-google-tasks/venv/bin/python \
~/.config/quickshell-google-tasks/sync.py
```

The first authentication process should connect Task-Shell to your Google account.

After successful authentication, a token is stored locally:

```text
~/.config/quickshell-google-tasks/token.json
```

This allows future synchronization without repeating the full login process.

Secure it:

```bash
chmod 600 ~/.config/quickshell-google-tasks/token.json
```

---

## Restart Quickshell

After installation, restart Quickshell so the updated QML files are loaded.

Once Quickshell reloads, open the Illogical Impulse sidebar and access the todo widget. Task-Shell should now use the Google Tasks integration.

---

## Updating Task-Shell

```bash
cd Task-Shell
git pull
./install.sh
```

The installer creates backups before replacing existing integration files.

---

## Backup System

Task-Shell automatically backs up existing files before installation.

Backups are stored in:

```text
~/.config/quickshell-google-tasks/backups/
```

Each installation receives a timestamped directory:

```text
backups/
└── 20260829-185700/
    ├── TaskList.qml
    ├── TodoWidget.qml
    ├── Todo.qml
    └── sync.py
```

This allows you to inspect or manually restore the previous version if required.

---

## Configuration

The main Task-Shell configuration directory is:

```text
~/.config/quickshell-google-tasks
```

| File                  | Purpose                              |
| --------------------- | ------------------------------------- |
| `sync.py`             | Google Tasks synchronization backend |
| `client_secret.json`  | Google OAuth application credentials |
| `token.json`          | Local Google authentication token    |
| `venv/`               | Python virtual environment           |
| `backups/`            | Installation backups                 |

---

## Security

Task-Shell handles files that can provide access to your Google Tasks account.

The following files should never be committed to Git:

```text
client_secret.json
token.json
```

Before committing, verify that credentials are not tracked:

```bash
git ls-files | grep -E 'client_secret|token\.json'
```

If this command produces no output, those files are not currently tracked by Git.

Check ignored files:

```bash
git status --ignored
```

---

## Troubleshooting

### Quickshell was not found

```bash
command -v quickshell
```

If no path is returned, Quickshell is either not installed or unavailable in your PATH.

### Illogical Impulse configuration was not found

```bash
ls ~/.config/quickshell/ii
```

Task-Shell currently expects the Illogical Impulse configuration structure.

### Python backend fails

```bash
python3 --version
~/.config/quickshell-google-tasks/venv/bin/python \
-m py_compile \
~/.config/quickshell-google-tasks/sync.py
```

### Google authentication does not work

Check that the OAuth credentials exist and are restrictive:

```bash
ls -l ~/.config/quickshell-google-tasks/client_secret.json
```

```text
-rw-------
```

Also make sure:

* Google Tasks API is enabled
* The OAuth client is configured correctly
* You are signing into the intended Google account

### Tasks are not syncing

Run the backend manually:

```bash
~/.config/quickshell-google-tasks/venv/bin/python \
~/.config/quickshell-google-tasks/sync.py
```

Then check that:

* `client_secret.json` exists
* Google Tasks API is enabled
* Authentication completed successfully
* `token.json` exists
* Your Google account has accessible task lists

---

## Roadmap

### Completed

* [x] Google Tasks API integration
* [x] Quickshell todo integration
* [x] Illogical Impulse support
* [x] OAuth authentication
* [x] Persistent Google login token
* [x] Python virtual environment setup
* [x] Automatic dependency installation
* [x] Existing configuration backups
* [x] Inline task editing
* [x] Task completion
* [x] Task deletion
* [x] Installation verification

### Planned

* [ ] Improved synchronization feedback
* [ ] Better offline handling
* [ ] Multiple Google task list support
* [ ] Task due dates
* [ ] Task priorities
* [ ] Improved error reporting
* [ ] Background synchronization
* [ ] Optional configuration settings
* [ ] Easier update workflow
* [ ] Support for additional Quickshell configurations

---

## Why Task-Shell?

The goal isn't to build another standalone todo application.

Task-Shell is designed to make Google Tasks feel like part of the desktop.

```text
Open your sidebar.

See your tasks.

Create something.

Complete it.

Keep everything synced.
```

No separate application. No browser tab. Just your existing desktop workflow.

---

## Responsible Credential Handling

Your Google OAuth credentials and authentication token belong to your account.

Do not:

* Commit `client_secret.json`
* Commit `token.json`
* Share authentication tokens
* Upload credentials to public repositories

Before committing changes:

```bash
git status
git ls-files
```

---

## Contributing

Task-Shell is currently built specifically for the **Illogical Impulse Quickshell configuration**.

Contributions and improvements are welcome. Useful areas include:

* Synchronization
* Reliability
* QML integration
* Google Tasks support
* Installation safety
* Error handling
* User experience

Feel free to open an issue or submit a pull request.

---

<div align="center">

### Task-Shell

*Making Google Tasks feel like part of the desktop.*

[GitHub](https://github.com/Cran7ax)

</div>
