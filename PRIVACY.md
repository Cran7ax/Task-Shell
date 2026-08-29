# Privacy Policy

Last updated: August 29, 2026

## Overview

Task-Shell is an open-source Google Tasks integration built specifically for the Illogical Impulse Quickshell / Hyprland configuration.

Task-Shell is designed to run locally on the user's computer.

The project does not operate a backend server, database, analytics platform, or cloud service for collecting user data.

---

## Google Account Access

Task-Shell can connect to a user's Google Account through Google's OAuth authentication system.

When the user chooses to connect their account, Task-Shell requests permission to access Google Tasks.

This permission is used only for Task-Shell functionality, including:

- Viewing Google Tasks
- Creating tasks
- Editing tasks
- Completing tasks
- Deleting tasks
- Synchronizing task changes between Google Tasks and Quickshell

Task-Shell does not request access to Gmail, Google Drive, Google Photos, or other unrelated Google services.

---

## OAuth Tokens

After successful authentication, Google provides OAuth credentials that allow Task-Shell to access the user's Google Tasks.

These credentials are stored locally on the user's computer.

The default location is:

```text
~/.config/quickshell-google-tasks/token.json

```

OAuth tokens are used only to authenticate Task-Shell with the user's own Google Tasks account.

Task-Shell does not transmit OAuth tokens to a Task-Shell server because Task-Shell does not operate one.

Users can revoke Task-Shell's access at any time through their Google Account settings.

---

## Data Storage

Task-Shell stores only the data required for its local functionality.

The project does not operate:

- A central user database
- A cloud synchronization server
- Analytics tracking
- Advertising systems
- User profiling systems

Google Tasks data is accessed directly between the user's computer and Google's services through the Google Tasks API.

---

## Data Sharing

Task-Shell does not sell, rent, trade, or share user data with third parties.

The project does not send Google Tasks data to the project maintainer.

Task-Shell does not include advertising or analytics systems.

---

## Third-Party Services

Task-Shell interacts with Google's services when the user connects their Google Account.

Google's handling of data is governed by Google's own policies and terms.

Task-Shell also depends on third-party open-source software, including Python packages and Quickshell components.

---

## Data Security

Task-Shell attempts to protect locally stored OAuth credentials by restricting file permissions where supported by the operating system.

During installation:

- The Task-Shell configuration directory is restricted to the local user
- OAuth credentials are secured with restricted file permissions
- OAuth tokens are secured with restricted file permissions

Users remain responsible for the security of their own computer and user account.

---

## Revoking Access

Users can revoke Task-Shell's access to their Google Account through Google's account permissions settings.

After revoking access, the local OAuth token can also be removed from:

```text
~/.config/quickshell-google-tasks/token.json
```

The user may need to authenticate again if they later reconnect Task-Shell.

---

## Changes to This Policy

This Privacy Policy may be updated if Task-Shell's functionality or data handling changes.

The latest version will always be available in the Task-Shell repository.

---

## Contact

For questions or concerns regarding privacy or data handling, please open an issue in the Task-Shell repository.

Project maintained by:

**Dev Parmar (@Cran7ax)**
