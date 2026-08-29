import qs.modules.common
import qs.modules.common.widgets
import qs.services

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Item {
    id: root

    required property var taskList

    property string emptyPlaceholderIcon
    property string emptyPlaceholderText

    property int todoListItemSpacing: 5
    property int todoListItemPadding: 8

    /*
     * Only one task can be edited at a time.
     */
    property string editingTaskId: ""

    function requestEdit(taskId) {
        /*
         * Clicking another task while editing only closes
         * the current editor. The next click opens the new one.
         */
        if (editingTaskId !== "") {
            editingTaskId = ""
            return
        }

        editingTaskId = taskId
    }

    StyledListView {
        id: listView

        anchors.fill: parent

        spacing: root.todoListItemSpacing

        animateAppearance: true

        model: ScriptModel {
            values: root.taskList
        }

        displaced: Transition {
            NumberAnimation {
                properties: "y"
                duration: 180
                easing.type: Easing.OutCubic
            }
        }

        delegate: Item {
            id: todoItem

            required property var modelData

            property bool hovered: hoverHandler.hovered

            property bool editing:
                root.editingTaskId === modelData.id

            property bool deleting: false
            property bool completing: false

            width: ListView.view.width

            implicitHeight: taskCard.implicitHeight

            HoverHandler {
                id: hoverHandler
            }

            /*
             * Red background revealed during deletion.
             */
            Rectangle {
                anchors.fill: parent

                radius: Appearance.rounding.small

                color: Qt.rgba(0.85, 0.22, 0.25, 0.70)

                opacity:
                    todoItem.deleting
                    ? 1
                    : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                    }
                }
            }

            Rectangle {
                id: taskCard

                anchors.left: parent.left
                anchors.right: parent.right

                y:
                    todoItem.deleting
                    ? 0
                    : 0

                x:
                    todoItem.deleting
                    ? -28
                    : 0

                implicitHeight:
                    taskRow.implicitHeight
                    + root.todoListItemPadding * 2

                radius: Appearance.rounding.small

                color: Appearance.colors.colLayer2

                opacity:
                    todoItem.deleting
                    ? 0
                    : 1

                Behavior on x {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 220
                        easing.type: Easing.OutQuad
                    }
                }

                /*
                 * Brightness-only hover.
                 * Does not affect geometry.
                 */
                Rectangle {
                    anchors.fill: parent

                    radius: parent.radius

                    color: Appearance.colors.colLayer1

                    opacity:
                        todoItem.hovered
                        && !todoItem.editing
                        ? 0.30
                        : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutQuad
                        }
                    }
                }

                /*
                 * Blue completion overlay.
                 */
                Rectangle {
                    anchors.fill: parent

                    radius: parent.radius

                    color: Appearance.colors.colPrimary

                    opacity:
                        todoItem.completing
                        ? 0.18
                        : 0

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 180
                            easing.type: Easing.OutQuad
                        }
                    }
                }

                RowLayout {
                    id: taskRow

                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom

                    anchors.leftMargin:
                        root.todoListItemPadding + 2

                    anchors.rightMargin:
                        root.todoListItemPadding + 2

                    anchors.topMargin:
                        root.todoListItemPadding

                    anchors.bottomMargin:
                        root.todoListItemPadding

                    spacing: 8

                    /*
                     * Done toggle.
                     */
                    Item {
                        Layout.alignment: Qt.AlignTop

                        implicitWidth: 24
                        implicitHeight: 24

                        Rectangle {
                            id: checkCircle

                            anchors.centerIn: parent

                            width: 20
                            height: 20

                            radius: width / 2

                            color:
                                todoItem.modelData.done
                                ? Appearance.colors.colPrimary
                                : "transparent"

                            border.width: 2

                            border.color:
                                todoItem.modelData.done
                                ? Appearance.colors.colPrimary
                                : Appearance.colors.colOnLayer1

                            Behavior on color {
                                ColorAnimation {
                                    duration: 180
                                }
                            }

                            Behavior on border.color {
                                ColorAnimation {
                                    duration: 180
                                }
                            }

                            MaterialSymbol {
                                anchors.centerIn: parent

                                text: "check"

                                visible:
                                    todoItem.modelData.done

                                iconSize: 15

                                color:
                                    Appearance.colors.colOnPrimary
                            }
                        }

                        MouseArea {
                            anchors.fill: parent

                            enabled:
                                !Todo.isPending(
                                    todoItem.modelData.id
                                )

                            cursorShape:
                                Qt.PointingHandCursor

                            onClicked: {
                                if (
                                    todoItem.modelData.done
                                ) {
                                    Todo.markUnfinishedById(
                                        todoItem.modelData.id
                                    )
                                } else {
                                    todoItem.completing = true

                                    completeTimer.start()
                                }
                            }
                        }
                    }

                    Timer {
                        id: completeTimer

                        interval: 180

                        onTriggered: {
                            Todo.markDoneById(
                                todoItem.modelData.id
                            )

                            todoItem.completing = false
                        }
                    }

                    /*
                     * Normal task text.
                     */
                    StyledText {
                        id: taskText

                        visible:
                            !todoItem.editing

                        Layout.fillWidth: true

                        text:
                            todoItem.modelData.content

                        wrapMode:
                            Text.Wrap

                        opacity:
                            todoItem.modelData.done
                            ? 0.55
                            : 1

                        MouseArea {
                            anchors.fill: parent

                            cursorShape:
                                Qt.IBeamCursor

                            onClicked: {
                                root.requestEdit(
                                    todoItem.modelData.id
                                )
                            }
                        }
                    }

                    /*
                     * Inline editor.
                     */
                    TextField {
                        id: editField

                        visible:
                            todoItem.editing

                        Layout.fillWidth: true

                        text:
                            todoItem.modelData.content

                        selectByMouse:
                            true

                        font.pixelSize:
                            Appearance.font.pixelSize.normal

                        onVisibleChanged: {
                            if (visible) {
                                forceActiveFocus()
                                selectAll()
                            }
                        }

                        Keys.onReturnPressed: {
                            const value =
                                text.trim()

                            if (
                                value.length > 0
                                && value !== todoItem.modelData.content
                            ) {
                                Todo.editTask(
                                    todoItem.modelData.id,
                                    value
                                )
                            }

                            root.editingTaskId = ""
                        }

                        Keys.onEnterPressed: {
                            const value =
                                text.trim()

                            if (
                                value.length > 0
                                && value !== todoItem.modelData.content
                            ) {
                                Todo.editTask(
                                    todoItem.modelData.id,
                                    value
                                )
                            }

                            root.editingTaskId = ""
                        }

                        Keys.onEscapePressed: {
                            root.editingTaskId = ""
                        }
                    }

                    /*
                     * Fixed-size action area.
                     *
                     * It never changes the task's width or height.
                     */
                    Item {
                        Layout.preferredWidth: 34
                        Layout.preferredHeight: 30

                        opacity:
                            todoItem.hovered
                            && !todoItem.editing
                            ? 1
                            : 0

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 160
                            }
                        }

                        TodoItemActionButton {
                            anchors.fill: parent

                            enabled:
                                parent.opacity > 0
                                && !Todo.isPending(
                                    todoItem.modelData.id
                                )

                            onClicked: {
                                todoItem.deleting = true

                                deleteTimer.start()
                            }

                            contentItem:
                                MaterialSymbol {

                                anchors.centerIn:
                                    parent

                                text:
                                    "delete"

                                iconSize:
                                    Appearance.font.pixelSize
                                    .larger

                                color:
                                    Appearance.colors
                                    .colOnLayer1
                            }
                        }
                    }
                }
            }

            Timer {
                id: deleteTimer

                interval: 210

                onTriggered: {
                    Todo.deleteTaskById(
                        todoItem.modelData.id
                    )
                }
            }
        }
    }

    /*
     * Empty state.
     */
    Item {
        anchors.fill: parent

        visible:
            opacity > 0

        opacity:
            root.taskList.length === 0
            ? 1
            : 0

        Behavior on opacity {
            NumberAnimation {
                duration: 180
            }
        }

        ColumnLayout {
            anchors.centerIn: parent

            spacing: 5

            MaterialSymbol {
                Layout.alignment:
                    Qt.AlignHCenter

                iconSize: 55

                color:
                    Appearance.m3colors.m3outline

                text:
                    root.emptyPlaceholderIcon
            }

            StyledText {
                Layout.alignment:
                    Qt.AlignHCenter

                font.pixelSize:
                    Appearance.font.pixelSize.normal

                color:
                    Appearance.m3colors.m3outline

                horizontalAlignment:
                    Text.AlignHCenter

                text:
                    root.emptyPlaceholderText
            }
        }
    }
}
