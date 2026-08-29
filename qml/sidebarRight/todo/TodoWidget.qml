import qs.services
import qs.modules.common
import qs.modules.common.widgets

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    property var tabButtonList: [
        {
            "icon": "checklist",
            "name": Translation.tr("Unfinished")
        },
        {
            "icon": "check_circle",
            "name": Translation.tr("Done")
        }
    ]

    property bool addingTask: false

    property int fabSize: 48
    property int fabMargins: 14


    function openNewTask() {
        tabBar.setCurrentIndex(0)

        addingTask = true

        Qt.callLater(function() {
            newTaskInput.forceActiveFocus()
        })
    }


    function cancelNewTask() {
        addingTask = false

        Qt.callLater(function() {
            newTaskInput.text = ""
        })
    }


    function submitNewTask() {
        const title =
            newTaskInput.text.trim()

        if (title.length === 0) {
            cancelNewTask()
            return
        }

        Todo.addTask(title)

        newTaskInput.text = ""

        addingTask = false
    }


    Keys.onPressed: (event) => {
        if (
            event.key === Qt.Key_PageDown
            && event.modifiers === Qt.NoModifier
        ) {
            tabBar.incrementCurrentIndex()

            event.accepted = true
        }

        else if (
            event.key === Qt.Key_PageUp
            && event.modifiers === Qt.NoModifier
        ) {
            tabBar.decrementCurrentIndex()

            event.accepted = true
        }

        else if (
            event.key === Qt.Key_N
            && !root.addingTask
        ) {
            root.openNewTask()

            event.accepted = true
        }

        else if (
            event.key === Qt.Key_Escape
            && root.addingTask
        ) {
            root.cancelNewTask()

            event.accepted = true
        }
    }


    ColumnLayout {
        anchors.fill: parent

        spacing: 0


        SecondaryTabBar {
            id: tabBar

            currentIndex:
                swipeView.currentIndex


            Repeater {
                model:
                    root.tabButtonList


                delegate:
                    SecondaryTabButton {

                    buttonText:
                        modelData.name

                    buttonIcon:
                        modelData.icon
                }
            }
        }


        SwipeView {
            id: swipeView

            Layout.topMargin: 10

            Layout.fillWidth: true
            Layout.fillHeight: true

            spacing: 10

            clip: true

            currentIndex:
                tabBar.currentIndex


            /*
             * UNFINISHED PAGE
             */
            Item {
                ColumnLayout {
                    anchors.fill: parent

                    spacing: 5


                    /*
                     * Inline new task row.
                     *
                     * This is independent from TaskList,
                     * so it cannot become indented into
                     * an existing task.
                     */
                    Item {
                        Layout.fillWidth: true

                        implicitHeight:
                            root.addingTask
                            ? newTaskCard.implicitHeight
                            : 0

                        clip: true


                        Rectangle {
                            id: newTaskCard

                            anchors.left:
                                parent.left

                            anchors.right:
                                parent.right

                            anchors.top:
                                parent.top

                            implicitHeight:
                                newTaskRow.implicitHeight
                                + 16

                            radius:
                                Appearance.rounding.small

                            color:
                                Appearance.colors.colLayer2

                            opacity:
                                root.addingTask
                                ? 1
                                : 0

                            y:
                                root.addingTask
                                ? 0
                                : -8


                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 180
                                    easing.type:
                                        Easing.OutQuad
                                }
                            }


                            Behavior on y {
                                NumberAnimation {
                                    duration: 180
                                    easing.type:
                                        Easing.OutCubic
                                }
                            }


                            RowLayout {
                                id: newTaskRow

                                anchors.left:
                                    parent.left

                                anchors.right:
                                    parent.right

                                anchors.verticalCenter:
                                    parent.verticalCenter

                                anchors.leftMargin: 10
                                anchors.rightMargin: 10

                                spacing: 8


                                Rectangle {
                                    implicitWidth: 20
                                    implicitHeight: 20

                                    radius:
                                        width / 2

                                    color:
                                        "transparent"

                                    border.width: 2

                                    border.color:
                                        Appearance.colors
                                        .colOnLayer1
                                }


                                TextField {
                                    id: newTaskInput

                                    Layout.fillWidth:
                                        true

                                    placeholderText:
                                        Translation.tr(
                                            "New task"
                                        )

                                    selectByMouse:
                                        true

                                    font.pixelSize:
                                        Appearance.font
                                        .pixelSize.normal


                                    Keys.onReturnPressed:
                                        root.submitNewTask()


                                    Keys.onEnterPressed:
                                        root.submitNewTask()


                                    Keys.onEscapePressed:
                                        root.cancelNewTask()
                                }


                                TodoItemActionButton {
                                    Layout.preferredWidth:
                                        30

                                    Layout.preferredHeight:
                                        30


                                    onClicked:
                                        root.cancelNewTask()


                                    contentItem:
                                        MaterialSymbol {

                                        anchors.centerIn:
                                            parent

                                        text:
                                            "close"

                                        iconSize:
                                            Appearance.font
                                            .pixelSize.larger

                                        color:
                                            Appearance.colors
                                            .colOnLayer1
                                    }
                                }
                            }
                        }
                    }


                    /*
                     * Actual unfinished task list.
                     */
                    TaskList {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        emptyPlaceholderIcon:
                            "check_circle"

                        emptyPlaceholderText:
                            Translation.tr(
                                "Nothing here!"
                            )

                        taskList:
                            Todo.list.filter(
                                function(item) {
                                    return !item.done
                                }
                            )
                    }
                }
            }


            /*
             * DONE PAGE
             */
            TaskList {
                emptyPlaceholderIcon:
                    "checklist"

                emptyPlaceholderText:
                    Translation.tr(
                        "Finished tasks will go here"
                    )

                taskList:
                    Todo.list.filter(
                        function(item) {
                            return item.done
                        }
                    )
            }
        }
    }


    StyledRectangularShadow {
        target:
            fabButton

        radius:
            fabButton.buttonRadius

        blur:
            0.6
            * Appearance.sizes.elevationMargin
    }


    FloatingActionButton {
        id: fabButton

        anchors.right:
            parent.right

        anchors.bottom:
            parent.bottom

        anchors.rightMargin:
            root.fabMargins

        anchors.bottomMargin:
            root.fabMargins


        onClicked: {
            if (root.addingTask)
                root.cancelNewTask()
            else
                root.openNewTask()
        }


        iconText:
            root.addingTask
            ? "close"
            : "add"
    }
}
