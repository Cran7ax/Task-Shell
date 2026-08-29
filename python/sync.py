#!/usr/bin/env python3

import json
import sys
from pathlib import Path

from google.auth.transport.requests import Request
from google.oauth2.credentials import Credentials
from google_auth_oauthlib.flow import InstalledAppFlow
from googleapiclient.discovery import build


BASE_DIR = Path.home() / ".config" / "quickshell-google-tasks"
CLIENT_SECRET_FILE = BASE_DIR / "client_secret.json"
TOKEN_FILE = BASE_DIR / "token.json"

SCOPES = ["https://www.googleapis.com/auth/tasks"]


def get_service():
    creds = None

    if TOKEN_FILE.exists():
        creds = Credentials.from_authorized_user_file(
            TOKEN_FILE,
            SCOPES,
        )

    if creds and creds.expired and creds.refresh_token:
        creds.refresh(Request())

    if not creds or not creds.valid:
        flow = InstalledAppFlow.from_client_secrets_file(
            CLIENT_SECRET_FILE,
            SCOPES,
        )

        creds = flow.run_local_server(
            host="127.0.0.1",
            port=0,
            authorization_prompt_message=(
                "Open this URL in your browser:\n{url}"
            ),
            success_message=(
                "Authentication complete. You can close this window."
            ),
        )

    TOKEN_FILE.write_text(creds.to_json())
    TOKEN_FILE.chmod(0o600)

    return build(
        "tasks",
        "v1",
        credentials=creds,
        cache_discovery=False,
    )


def get_tasklist_id(service):
    response = service.tasklists().list(
        maxResults=100,
    ).execute()

    tasklists = response.get("items", [])

    if not tasklists:
        raise RuntimeError("No Google Task lists found.")

    for tasklist in tasklists:
        if tasklist.get("title") == "All Tasks":
            return tasklist["id"]

    available = ", ".join(
        tasklist.get("title", "Unnamed")
        for tasklist in tasklists
    )

    raise RuntimeError(
        "Google Task list 'All Tasks' was not found. "
        f"Available lists: {available}"
    )


def normalize_task(task):
    return {
        "id": task["id"],
        "content": task.get("title", ""),
        "done": task.get("status") == "completed",
        "updated": task.get("updated", ""),
    }


def get_task(service, tasklist_id, task_id):
    return service.tasks().get(
        tasklist=tasklist_id,
        task=task_id,
    ).execute()


def list_tasks(service, tasklist_id):
    tasks = []
    page_token = None

    while True:
        response = service.tasks().list(
            tasklist=tasklist_id,
            showCompleted=True,
            showHidden=True,
            maxResults=100,
            pageToken=page_token,
        ).execute()

        for task in response.get("items", []):
            if not task.get("deleted", False):
                tasks.append(normalize_task(task))

        page_token = response.get("nextPageToken")

        if not page_token:
            break

    return tasks


def add_task(service, tasklist_id, title):
    task = service.tasks().insert(
        tasklist=tasklist_id,
        body={
            "title": title,
        },
    ).execute()

    return normalize_task(task)


def set_task_done(
    service,
    tasklist_id,
    task_id,
    done,
):
    task = get_task(
        service,
        tasklist_id,
        task_id,
    )

    if done:
        task["status"] = "completed"
    else:
        task["status"] = "needsAction"
        task.pop("completed", None)

    updated = service.tasks().update(
        tasklist=tasklist_id,
        task=task_id,
        body=task,
    ).execute()

    return normalize_task(updated)


def update_task(
    service,
    tasklist_id,
    task_id,
    title,
):
    title = title.strip()

    if not title:
        raise RuntimeError("Task title cannot be empty.")

    task = get_task(
        service,
        tasklist_id,
        task_id,
    )

    task["title"] = title

    updated = service.tasks().update(
        tasklist=tasklist_id,
        task=task_id,
        body=task,
    ).execute()

    return normalize_task(updated)


def delete_task(
    service,
    tasklist_id,
    task_id,
):
    service.tasks().delete(
        tasklist=tasklist_id,
        task=task_id,
    ).execute()

    return {
        "success": True,
        "id": task_id,
    }


def require_argument(index, name):
    if len(sys.argv) <= index:
        raise RuntimeError(
            f"Missing required argument: {name}"
        )

    return sys.argv[index]


def main():
    command = (
        sys.argv[1]
        if len(sys.argv) > 1
        else "list"
    )

    service = get_service()
    tasklist_id = get_tasklist_id(service)

    if command == "list":
        result = list_tasks(
            service,
            tasklist_id,
        )

    elif command == "add":
        title = require_argument(2, "title")

        result = add_task(
            service,
            tasklist_id,
            title,
        )

    elif command == "done":
        task_id = require_argument(2, "task_id")

        result = set_task_done(
            service,
            tasklist_id,
            task_id,
            True,
        )

    elif command == "undone":
        task_id = require_argument(2, "task_id")

        result = set_task_done(
            service,
            tasklist_id,
            task_id,
            False,
        )

    elif command == "update":
        task_id = require_argument(2, "task_id")
        title = require_argument(3, "title")

        result = update_task(
            service,
            tasklist_id,
            task_id,
            title,
        )

    elif command == "delete":
        task_id = require_argument(2, "task_id")

        result = delete_task(
            service,
            tasklist_id,
            task_id,
        )

    else:
        raise RuntimeError(
            f"Unknown command: {command}"
        )

    print(
        json.dumps(
            result,
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    try:
        main()

    except Exception as error:
        print(
            json.dumps(
                {
                    "success": False,
                    "error": str(error),
                }
            ),
            file=sys.stderr,
        )

        sys.exit(1)
