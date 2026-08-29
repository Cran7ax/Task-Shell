<div align="center">

# ✓ Task-Shell

### Google Tasks Integration for Quickshell

**Fast. Native. Synced.**

A native-feeling Google Tasks integration built specifically for the
**Illogical Impulse Hyprland dotfiles**, bringing your Google Tasks directly
into the Quickshell Todo interface.

<br>

`QML` &nbsp; `Python` &nbsp; `Google Tasks API` &nbsp; `Quickshell` &nbsp; `Hyprland`

</div>

---

# Overview

Task-Shell connects the Todo interface in the **Illogical Impulse Quickshell
configuration** with **Google Tasks**.

Instead of treating Google Tasks as a separate application, Task-Shell brings
your tasks directly into the desktop environment.

> **Create tasks, edit them, complete them, and delete them directly from
> Quickshell while keeping Google Tasks as the persistent source of truth.**

The integration uses optimistic updates to keep the interface responsive.
Your local UI responds immediately while synchronization happens in the
background.

---

# Features

### ✓ Google Tasks synchronization

Connect your Google account and synchronize tasks using the official Google
Tasks API.

### ✓ Optimistic updates

The interface updates immediately instead of waiting for the network before
responding.

### ✓ Create tasks

Add new tasks directly from the Quickshell Todo interface.

### ✓ Inline editing

Edit task content without leaving the desktop interface.

### ✓ Task completion

Mark tasks as completed and synchronize the change with Google Tasks.

### ✓ Task deletion

Remove tasks directly from the Quickshell interface.

### ✓ Operation queue

Task operations are handled through a queue to prevent conflicting
synchronization requests.

### ✓ Safe synchronization

Tasks currently being modified locally are protected from periodic refreshes
until their operation has completed.

### ✓ Portable installation

The integration does not depend on hardcoded usernames or home directories.

---

# How It Works

Task-Shell consists of two main parts.

```text
┌──────────────────────────────────────────────┐
│                 Quickshell                   │
│                                              │
│          Illogical Impulse Todo UI           │
│                                              │
│       Create • Edit • Complete • Delete      │
└───────────────────────┬──────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────┐
│                Todo.qml Service              │
│                                              │
│      Local State + Queue + Optimistic UI     │
└───────────────────────┬──────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────┐
│               Python Backend                 │
│                                              │
│                 sync.py                      │
└───────────────────────┬──────────────────────┘
                        │
                        ▼
┌──────────────────────────────────────────────┐
│              Google Tasks API                │
│                                              │
│          Persistent Task Storage             │
└──────────────────────────────────────────────┘
