pragma Singleton
pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    /*
     * Local desktop state.
     *
     * Google is the persistent source of truth, but the UI never waits for
     * Google before responding.
     */
    property var list: []

    property bool loading: false
    property bool operationRunning: false

    property var operationQueue: []
    property var currentOperation: null

    /*
     * IDs currently being changed locally.
     *
     * Periodic Google refreshes do not overwrite these tasks while an
     * optimistic operation is still pending.
     */
    property var pendingTaskIds: ({})

    readonly property string googleTasksDir:
    Quickshell.env("HOME") + "/.config/quickshell-google-tasks"

    readonly property string pythonPath:
    googleTasksDir + "/venv/bin/python"

    readonly property string syncScript:
    googleTasksDir + "/sync.py"

    function cloneTask(task) {
        return {
            id: task.id,
            content: task.content,
            done: task.done,
            updated: task.updated
        }
    }


    function findTaskIndex(taskId) {
        for (let i = 0; i < list.length; i++) {
            if (list[i].id === taskId)
                return i
        }

        return -1
    }


    function replaceTask(index, task) {
        const updatedList = list.slice()

        updatedList[index] = task

        list = updatedList
    }


    function insertTask(index, task) {
        const updatedList = list.slice()

        updatedList.splice(index, 0, task)

        list = updatedList
    }


    function removeTask(index) {
        const updatedList = list.slice()

        updatedList.splice(index, 1)

        list = updatedList
    }


    function setPending(taskId, pending) {
        const updatedPending = Object.assign({}, pendingTaskIds)

        if (pending)
            updatedPending[taskId] = true
        else
            delete updatedPending[taskId]

        pendingTaskIds = updatedPending
    }


    function isPending(taskId) {
        return pendingTaskIds[taskId] === true
    }


    function queueOperation(operation) {
        const queue = operationQueue.slice()

        queue.push(operation)

        operationQueue = queue

        processNextOperation()
    }


    function processNextOperation() {
        if (taskProcess.running)
            return

        if (operationQueue.length === 0) {
            operationRunning = false
            return
        }

        const queue = operationQueue.slice()

        currentOperation = queue.shift()
        operationQueue = queue

        operationRunning = true

        taskProcess.command = [
            pythonPath,
            syncScript,
            currentOperation.command
        ].concat(currentOperation.arguments)

        taskProcess.running = true
    }


    function operationSucceeded(result) {
        if (!currentOperation)
            return

        const operation = currentOperation

        /*
         * Replace temporary task with the real Google task.
         */
        if (operation.type === "add") {
            const index = findTaskIndex(operation.tempId)

            if (index !== -1 && result.id) {
                replaceTask(index, result)
            }
        }

        /*
         * Keep Google's returned updated timestamp and canonical task state.
         */
        else if (
            operation.type === "done"
            || operation.type === "undone"
            || operation.type === "update"
        ) {
            const index = findTaskIndex(operation.taskId)

            if (index !== -1 && result.id) {
                replaceTask(index, result)
            }

            setPending(operation.taskId, false)
        }

        else if (operation.type === "delete") {
            setPending(operation.taskId, false)
        }

        console.log(
            "[Google Tasks] Operation succeeded: "
            + operation.type
        )
    }


    function operationFailed(errorText) {
        if (!currentOperation)
            return

        const operation = currentOperation

        console.log(
            "[Google Tasks] Operation failed: "
            + operation.type
            + " | "
            + errorText
        )

        /*
         * Roll back optimistic UI changes.
         */

        if (operation.type === "add") {
            const index = findTaskIndex(operation.tempId)

            if (index !== -1)
                removeTask(index)
        }

        else if (
            operation.type === "done"
            || operation.type === "undone"
            || operation.type === "update"
        ) {
            const index = findTaskIndex(operation.taskId)

            if (index !== -1) {
                replaceTask(
                    index,
                    cloneTask(operation.previousTask)
                )
            }

            setPending(operation.taskId, false)
        }

        else if (operation.type === "delete") {
            /*
             * Restore the deleted task at approximately its original
             * position if Google rejects the delete.
             */
            const insertIndex = Math.min(
                operation.previousIndex,
                list.length
            )

            insertTask(
                insertIndex,
                cloneTask(operation.previousTask)
            )

            setPending(operation.taskId, false)
        }
    }


    function finishCurrentOperation() {
        currentOperation = null

        Qt.callLater(function() {
            processNextOperation()
        })
    }


    /*
     * Merge Google changes without overwriting local optimistic changes.
     */
    function applyGoogleList(googleTasks) {
        const localById = ({})

        for (let i = 0; i < list.length; i++) {
            const task = list[i]

            localById[task.id] = task
        }

        const merged = []

        for (let i = 0; i < googleTasks.length; i++) {
            const googleTask = googleTasks[i]

            if (isPending(googleTask.id)) {
                if (localById[googleTask.id])
                    merged.push(localById[googleTask.id])
            } else {
                merged.push(googleTask)
            }
        }

        /*
         * Keep optimistic tasks which Google does not know about yet.
         */
        for (let i = 0; i < list.length; i++) {
            const localTask = list[i]

            if (
                localTask.id.startsWith("local-")
                && findGoogleTask(googleTasks, localTask.id) === -1
            ) {
                merged.unshift(localTask)
            }
        }

        list = merged
    }


    function findGoogleTask(tasks, taskId) {
        for (let i = 0; i < tasks.length; i++) {
            if (tasks[i].id === taskId)
                return i
        }

        return -1
    }


    function refresh() {
        /*
         * Never interrupt a mutation.
         */
        if (taskProcess.running || operationQueue.length > 0)
            return

        loading = true

        refreshProcess.command = [
            pythonPath,
            syncScript,
            "list"
        ]

        refreshProcess.running = true
    }


    function addItem(item) {
        if (!item || !item.content)
            return

        addTask(item.content)
    }


    function addTask(description) {
        const title = description.trim()

        if (title.length === 0)
            return

        const tempId =
            "local-"
            + Date.now()
            + "-"
            + Math.floor(Math.random() * 1000000)

        /*
         * Instant local appearance.
         */
        const temporaryTask = {
            id: tempId,
            content: title,
            done: false,
            updated: "",
            pending: true
        }

        insertTask(0, temporaryTask)

        queueOperation({
            type: "add",
            command: "add",
            arguments: [title],
            tempId: tempId
        })
    }


    function markDoneById(taskId) {
        changeDoneState(taskId, true)
    }


    function markUnfinishedById(taskId) {
        changeDoneState(taskId, false)
    }


    function changeDoneState(taskId, done) {
        const index = findTaskIndex(taskId)

        if (index === -1)
            return

        if (isPending(taskId))
            return

        const previousTask = cloneTask(list[index])

        const optimisticTask = cloneTask(previousTask)

        optimisticTask.done = done
        optimisticTask.pending = true

        replaceTask(index, optimisticTask)

        setPending(taskId, true)

        queueOperation({
            type: done ? "done" : "undone",
            command: done ? "done" : "undone",
            arguments: [taskId],
            taskId: taskId,
            previousTask: previousTask
        })
    }


    function editTask(taskId, description) {
        const title = description.trim()

        if (title.length === 0)
            return

        const index = findTaskIndex(taskId)

        if (index === -1)
            return

        if (isPending(taskId))
            return

        if (list[index].content === title)
            return

        const previousTask = cloneTask(list[index])

        const optimisticTask = cloneTask(previousTask)

        optimisticTask.content = title
        optimisticTask.pending = true

        replaceTask(index, optimisticTask)

        setPending(taskId, true)

        queueOperation({
            type: "update",
            command: "update",
            arguments: [
                taskId,
                title
            ],
            taskId: taskId,
            previousTask: previousTask
        })
    }


    function deleteTaskById(taskId) {
        const index = findTaskIndex(taskId)

        if (index === -1)
            return

        if (isPending(taskId))
            return

        const previousTask = cloneTask(list[index])

        /*
         * Remove immediately.
         *
         * The ListView animates the resulting reflow.
         */
        removeTask(index)

        setPending(taskId, true)

        queueOperation({
            type: "delete",
            command: "delete",
            arguments: [taskId],
            taskId: taskId,
            previousTask: previousTask,
            previousIndex: index
        })
    }


    /*
     * Compatibility with the rest of the existing theme.
     */
    function markDone(index) {
        if (index >= 0 && index < list.length)
            markDoneById(list[index].id)
    }


    function markUnfinished(index) {
        if (index >= 0 && index < list.length)
            markUnfinishedById(list[index].id)
    }


    function deleteItem(index) {
        if (index >= 0 && index < list.length)
            deleteTaskById(list[index].id)
    }


    Process {
        id: taskProcess

        property string responseText: ""
        property string errorText: ""

        stdout: StdioCollector {
            onStreamFinished: {
                taskProcess.responseText = text.trim()
            }
        }

        stderr: StdioCollector {
            onStreamFinished: {
                taskProcess.errorText = text.trim()
            }
        }

        onRunningChanged: {
            if (running) {
                responseText = ""
                errorText = ""
            }
        }

        onExited: (exitCode, exitStatus) => {
            const response = responseText
            const error = errorText

            if (exitCode !== 0) {
                root.operationFailed(
                    error.length > 0
                    ? error
                    : "Google Tasks command failed"
                )

                root.finishCurrentOperation()
                return
            }

            try {
                const result = JSON.parse(response)

                if (
                    result
                    && result.success === false
                ) {
                    root.operationFailed(
                        result.error
                        || "Unknown Google Tasks error"
                    )
                } else {
                    root.operationSucceeded(result)
                }

            } catch (parseError) {
                root.operationFailed(
                    "Invalid response from Google Tasks: "
                    + parseError
                )
            }

            root.finishCurrentOperation()
        }
    }


    Process {
        id: refreshProcess

        property string responseText: ""

        stdout: StdioCollector {
            onStreamFinished: {
                refreshProcess.responseText = text.trim()
            }
        }

        onRunningChanged: {
            if (running)
                responseText = ""
        }

        onExited: (exitCode, exitStatus) => {
            root.loading = false

            if (exitCode !== 0) {
                console.log(
                    "[Google Tasks] Background refresh failed"
                )

                return
            }

            try {
                const result = JSON.parse(responseText)

                if (Array.isArray(result)) {
                    root.applyGoogleList(result)

                    console.log(
                        "[Google Tasks] Refreshed "
                        + result.length
                        + " tasks"
                    )
                }

            } catch (error) {
                console.log(
                    "[Google Tasks] Failed to parse refresh: "
                    + error
                )
            }
        }
    }


    /*
     * External Google Tasks changes.
     *
     * This refresh never blocks clicking or animations.
     */
    Timer {
        interval: 15000
        repeat: true
        running: true

        onTriggered: {
            root.refresh()
        }
    }


    Component.onCompleted: {
        refresh()
    }
}
