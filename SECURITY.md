# Security Policy

## Supported Versions

Task-Shell is currently maintained as a rolling project.

Security fixes are applied to the latest version available on the `main` branch.

| Version | Supported |
| ------- | --------- |
| Latest `main` | ✓ |
| Older versions | ✗ |

---

## Reporting a Security Issue

If you discover a security vulnerability in Task-Shell, please do not publish sensitive details such as OAuth tokens, credentials, or exploit details in a public GitHub issue.

Instead, contact the project maintainer directly through GitHub:

[@Cran7ax](https://github.com/Cran7ax)

Please include:

- A description of the vulnerability
- Steps to reproduce the issue
- The affected version or commit
- Potential security impact
- Any suggested mitigation, if available

The issue will be reviewed and addressed as reasonably possible.

---

## OAuth Credentials

Task-Shell uses Google OAuth to connect a user's Google Tasks account.

Users should never share:

- `token.json`
- OAuth access tokens
- OAuth refresh tokens
- Google API credentials
- Any other authentication credentials

These files should not be committed to Git repositories.

---

## Local Token Storage

OAuth tokens are stored locally in:

```text
~/.config/quickshell-google-tasks/token.json
```

The installation process attempts to restrict access to these files.

Users should keep their local user account and computer secure.

---

## Reporting Accidentally Exposed Credentials

If you accidentally commit OAuth credentials or tokens to a public repository:

1. Revoke the affected Google OAuth access immediately.
2. Treat exposed tokens as compromised.
3. Remove the credentials from future commits.
4. Rotate or replace affected credentials if necessary.

Do not assume deleting a file from a later commit removes it from repository history.

---

## Dependency Security

Task-Shell depends on Python packages and external desktop software.

Users should keep their system and installed dependencies reasonably up to date.

Security issues affecting third-party dependencies may require updates outside the Task-Shell project.

---

## Security Scope

Task-Shell is a local desktop integration project.

It is not intended to provide:

- Enterprise identity management
- Account security monitoring
- Endpoint protection
- Credential management
- Network security
- A hardened multi-user service

Users should evaluate the project appropriately for their own environment.

---

## Contact

For security-related concerns, contact the project maintainer:

[@Cran7ax](https://github.com/Cran7ax)

Please avoid including OAuth tokens, API secrets, or other credentials in public issues.
