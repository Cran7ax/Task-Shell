<div align="center">

# Task-Shell

Native-feeling Google Tasks integration for the Illogical Impulse Quickshell sidebar.

`QML` · `Python` · `Shell` · `Quickshell` · `Hyprland`

</div>

---

Opening a browser tab just to check off a todo breaks your whole flow. Task-Shell drops your real Google Tasks straight into the Illogical Impulse sidebar so your list lives inside the desktop shell itself.

It swaps in a custom QML todo widget (`~/.config/quickshell/ii`) backed by a local Python sync script (`sync.py`) running in its own virtual environment—smooth animations, optimistic updates, and zero extra apps cluttering your workspace.

### What it does

- **Native sidebar widget:** Lives directly inside the Illogical Impulse Quickshell panel with inline editing, task completion, and deletion.
- **Two-way Google Tasks sync:** Talks directly to the Google Tasks API using your own OAuth credentials and a persistent local token.
- **Safe, isolated install:** `install.sh` checks your environment, spins up an isolated Python `venv`, locks down credential permissions, and backs up your original QML files before touching anything.
- **Easy updates:** Pull the latest changes and re-run `./install.sh`—fresh timestamped backups are created automatically every time.

### Install

Requires **Hyprland**, **Quickshell**, the **Illogical Impulse** config (`~/.config/quickshell/ii`), **Python 3**, and **Git**.

```bash
git clone [https://github.com/Cran7ax/Task-Shell.git](https://github.com/Cran7ax/Task-Shell.git)
cd Task-Shell

chmod +x install.sh
./install.sh
```

After setting up your Google OAuth credentials (steps below), run the sync script once to connect your account, lock down the token, and reload Quickshell:

```bash
~/.config/quickshell-google-tasks/venv/bin/python ~/.config/quickshell-google-tasks/sync.py
chmod 600 ~/.config/quickshell-google-tasks/token.json
```

<details>
<summary><strong>Google OAuth setup (required once)</strong></summary>

Task-Shell uses your own Google Cloud OAuth credentials—the installer never creates or overwrites them.

1. Open Google Cloud Console, create a project, and enable the **Google Tasks API**.
2. Set up the **OAuth consent screen** for your account.
3. Create an **OAuth Client ID** for a **Desktop app**, download the JSON file, and rename it to `client_secret.json`.
4. Move it into the config folder and restrict permissions:

```bash
mkdir -p ~/.config/quickshell-google-tasks
cp /path/to/client_secret.json ~/.config/quickshell-google-tasks/client_secret.json
chmod 600 ~/.config/quickshell-google-tasks/client_secret.json
```

Never commit `client_secret.json` or `token.json` to Git. Policies live in [`SECURITY.md`](./SECURITY.md), [`PRIVACY.md`](./PRIVACY.md), and [`TERMS.md`](./TERMS.md).

</details>

<details>
<summary><strong>Config layout, backups & troubleshooting</strong></summary>

Everything lives under `~/.config/quickshell-google-tasks/`:

| Path | Purpose |
|---|---|
| `sync.py` | Local Google Tasks sync backend |
| `client_secret.json` | Your Google OAuth credentials (`chmod 600`) |
| `token.json` | Saved login token (`chmod 600`) |
| `venv/` | Isolated Python environment |
| `backups/` | Timestamped copies of `TaskList.qml`, `TodoWidget.qml`, `Todo.qml`, and `sync.py` |

**Quick fixes if something acts up:**
- **Quickshell or `ii` not found:** Verify `command -v quickshell` and `ls ~/.config/quickshell/ii`.
- **Sync or auth failing:** Check that `client_secret.json` has `-rw-------` permissions, the Google Tasks API is enabled, and test manually with `~/.config/quickshell-google-tasks/venv/bin/python ~/.config/quickshell-google-tasks/sync.py`.
- **Syntax check backend:** `~/.config/quickshell-google-tasks/venv/bin/python -m py_compile ~/.config/quickshell-google-tasks/sync.py`.

</details>

### Still on the list

- Multiple Google task lists, due dates, and priorities
- Background syncing and smoother offline handling
- Support for other Quickshell setups beyond Illogical Impulse 👀

---

<div align="center">
  <sub>Built for Hyprland + Illogical Impulse · Because opening a browser tab just to check off a task felt wrong 🥀</sub>
</div>
