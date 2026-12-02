import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.15
import QtGraphicalEffects 1.15

Item {
    id: root
    width: Screen.width
    height: Screen.height

    // Material You color palette (derived from wallpaper)
    // These are default dark theme colors - can be dynamically updated
    property color surfaceColor: "#101012"
    property color surfaceVariantColor: "#161719"
    property color surfaceContainerColor: "#1e1e21"
    property color primaryColor: "#8ab4f8"
    property color primaryContainerColor: "#4a5861"
    property color onPrimaryColor: "#101012"
    property color onSurfaceColor: "#ccd0d9"
    property color onSurfaceVariantColor: "#ccd0d9"
    property color outlineColor: "#4a5861"
    property color errorColor: "#F2B8B5"
    property color successColor: "#6acc85"

    // Font
    property string fontFamily: "Roboto"
    property string iconFontFamily: "Material Icons Round"

    // Background with wallpaper and overlay
    Rectangle {
        id: background
        anchors.fill: parent
        color: surfaceColor

        Image {
            id: wallpaper
            anchors.fill: parent
            source: "images/wallpaper.png"
            fillMode: Image.PreserveAspectCrop
            opacity: 0.15
            sourceSize: Qt.size(root.width, root.height)
        }

        // Subtle gradient overlay for depth
        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0.0; color: Qt.rgba(0.06, 0.06, 0.07, 0.9) }
                GradientStop { position: 0.5; color: Qt.rgba(0.06, 0.06, 0.07, 0.7) }
                GradientStop { position: 1.0; color: Qt.rgba(0.06, 0.06, 0.07, 0.95) }
            }
        }
    }

    // Main login container
    Column {
        id: loginContainer
        anchors.centerIn: parent
        spacing: 32
        width: Math.min(root.width * 0.9, 420)

        // Top section - Clock & Date
        Column {
            id: clockSection
            spacing: 8
            anchors.horizontalCenter: parent.horizontalCenter

            Text {
                id: timeText
                text: Qt.formatTime(new Date(), "HH:mm")
                font.family: root.fontFamily
                font.pixelSize: 96
                font.weight: Font.Light
                color: root.onSurfaceColor
                horizontalAlignment: Text.AlignHCenter
                renderType: Text.NativeRendering
            }

            Text {
                id: dateText
                text: Qt.formatDate(new Date(), "EEEE, MMMM d")
                font.family: root.fontFamily
                font.pixelSize: 20
                font.weight: Font.Normal
                color: root.onSurfaceVariantColor
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // User list / login form
        Column {
            id: userSection
            spacing: 16
            width: parent.width

            // User avatar and name (for single user)
            Item {
                id: userCard
                width: parent.width
                height: 88

                Rectangle {
                    id: userCardBg
                    anchors.fill: parent
                    radius: 24
                    color: root.surfaceContainerColor
                    border.color: root.outlineColor
                    border.width: 1

                    // Hover/selected state
                    property bool hovered: false
                    color: hovered ? root.primaryContainerColor : root.surfaceContainerColor
                    border.color: hovered ? root.primaryColor : root.outlineColor

                    Behavior on color { ColorAnimation { duration: 200 } }
                    Behavior on border.color { ColorAnimation { duration: 200 } }
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 16

                    // Avatar
                    Rectangle {
                        id: avatar
                        width: 56
                        height: 56
                        radius: 28
                        border.color: root.primaryColor
                        border.width: 2
                        color: root.surfaceColor

                        Image {
                            id: avatarImage
                            anchors.fill: parent
                            source: "images/avatar.png"
                            fillMode: Image.PreserveAspectCrop
                            clip: true
                        }

                        // Fallback initials if no image
                        Text {
                            anchors.centerIn: parent
                            text: userModel.length > 0 ? userModel[0].name[0].toUpperCase() : "U"
                            font.family: root.fontFamily
                            font.pixelSize: 24
                            font.weight: Font.Medium
                            color: root.primaryColor
                            visible: !avatarImage.source || avatarImage.status === Image.Error
                        }
                    }

                    // User info
                    Column {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Text {
                            id: userName
                            text: userModel.length > 0 ? userModel[0].name : "User"
                            font.family: root.fontFamily
                            font.pixelSize: 18
                            font.weight: Font.Medium
                            color: root.onSurfaceColor
                        }

                        Text {
                            id: userDesc
                            text: userModel.length > 0 ? userModel[0].comment : "Login"
                            font.family: root.fontFamily
                            font.pixelSize: 13
                            color: root.onSurfaceVariantColor
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    onEntered: userCardBg.hovered = true
                    onExited: userCardBg.hovered = false
                    onClicked: {
                        if (userModel.length === 1) {
                            loginForm.visible = true
                            userCard.visible = false
                            passwordField.focus = true
                        }
                    }
                }
            }

            // Login form (password entry)
            Column {
                id: loginForm
                visible: false
                spacing: 20
                width: parent.width

                // Back button
                Row {
                    Button {
                        id: backButton
                        text: "" // arrow_back
                        font.family: root.iconFontFamily
                        font.pixelSize: 24
                        contentItem: Text {
                            text: parent.text
                            font.family: root.iconFontFamily
                            font.pixelSize: 24
                            color: root.onSurfaceVariantColor
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 20
                            color: "transparent"
                            border.color: "transparent"
                            implicitWidth: 48
                            implicitHeight: 48
                        }
                        hoveredBackground: Rectangle {
                            radius: 20
                            color: root.surfaceContainerColor
                        }
                        pressedBackground: Rectangle {
                            radius: 20
                            color: root.primaryContainerColor
                        }
                        onClicked: {
                            loginForm.visible = false
                            userCard.visible = true
                            passwordField.text = ""
                        }
                    }
                    Item { Layout.fillWidth: true }
                }

                // Prompt text
                Text {
                    id: promptText
                    text: "Enter password for " + (userModel.length > 0 ? userModel[0].name : "user")
                    font.family: root.fontFamily
                    font.pixelSize: 15
                    color: root.onSurfaceVariantColor
                    wrapMode: Text.WordWrap
                }

                // Password field
                TextField {
                    id: passwordField
                    width: parent.width
                    placeholderText: "Password"
                    echoMode: TextField.Password
                    font.family: root.fontFamily
                    font.pixelSize: 16
                    color: root.onSurfaceColor
                    background: Rectangle {
                        radius: 16
                        color: root.surfaceColor
                        border.color: passwordField.focus ? root.primaryColor : root.outlineColor
                        border.width: passwordField.focus ? 2 : 1
                        implicitHeight: 56
                    }
                    cursorDelegate: Rectangle {
                        color: root.primaryColor
                        width: 2
                        height: 24
                    }
                    onAccepted: login()
                }

                // Error message
                Text {
                    id: errorText
                    text: loginError
                    font.family: root.fontFamily
                    font.pixelSize: 13
                    color: root.errorColor
                    visible: loginError !== ""
                    wrapMode: Text.WordWrap
                }

                // Login button
                Button {
                    id: loginButton
                    width: parent.width
                    text: "Sign In"
                    font.family: root.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    contentItem: Text {
                        text: parent.text
                        font.family: root.fontFamily
                        font.pixelSize: 16
                        font.weight: Font.Medium
                        color: root.onPrimaryColor
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        radius: 28
                        color: passwordField.text.length > 0 ? root.primaryColor : root.primaryContainerColor
                        implicitHeight: 56
                    }
                    enabled: passwordField.text.length > 0
                    onClicked: login()
                }
            }
        }

        // Bottom section - Session selector, accessibility, power
        Row {
            id: bottomBar
            spacing: 16
            anchors.horizontalCenter: parent.horizontalCenter

            // Session selector
            Button {
                id: sessionButton
                text: "" // settings
                font.family: root.iconFontFamily
                font.pixelSize: 24
                ToolTip.visible: true
                ToolTip.text: "Session"
                ToolTip.delay: 500
                contentItem: Text {
                    text: parent.text
                    font.family: root.iconFontFamily
                    font.pixelSize: 24
                    color: root.onSurfaceVariantColor
                }
                background: Rectangle {
                    radius: 24
                    color: "transparent"
                    implicitWidth: 48
                    implicitHeight: 48
                }
                hoveredBackground: Rectangle {
                    radius: 24
                    color: root.surfaceContainerColor
                }
                onClicked: sessionModel.selectNext()
            }

            // Accessibility
            Button {
                id: a11yButton
                text: "" // accessibility
                font.family: root.iconFontFamily
                font.pixelSize: 24
                ToolTip.visible: true
                ToolTip.text: "Accessibility"
                ToolTip.delay: 500
                contentItem: Text {
                    text: parent.text
                    font.family: root.iconFontFamily
                    font.pixelSize: 24
                    color: root.onSurfaceVariantColor
                }
                background: Rectangle {
                    radius: 24
                    color: "transparent"
                    implicitWidth: 48
                    implicitHeight: 48
                }
                hoveredBackground: Rectangle {
                    radius: 24
                    color: root.surfaceContainerColor
                }
            }

            // Power button
            Button {
                id: powerButton
                text: "" // power_settings_new
                font.family: root.iconFontFamily
                font.pixelSize: 24
                ToolTip.visible: true
                ToolTip.text: "Power"
                ToolTip.delay: 500
                contentItem: Text {
                    text: parent.text
                    font.family: root.iconFontFamily
                    font.pixelSize: 24
                    color: root.errorColor
                }
                background: Rectangle {
                    radius: 24
                    color: "transparent"
                    implicitWidth: 48
                    implicitHeight: 48
                }
                hoveredBackground: Rectangle {
                    radius: 24
                    color: root.errorColor + "20"
                }
                onClicked: Qt.quit()
            }
        }
    }

    // Virtual keyboard hint
    Item {
        id: vkHint
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.margins: 32
        visible: Qt.inputMethod.visible

        Text {
            text: "Virtual keyboard active"
            font.family: root.fontFamily
            font.pixelSize: 13
            color: root.onSurfaceVariantColor
        }
    }

    // Clock update timer
    Timer {
        running: true
        repeat: true
        interval: 1000
        onTriggered: {
            timeText.text = Qt.formatTime(new Date(), "HH:mm")
        }
    }

    // Login function
    function login() {
        if (userModel.length > 0) {
            loginForm.Login(passwordField.text)
        }
    }

    // Input method handling
    Connections {
        target: Qt.inputMethod
        onVisibleChanged: vkHint.visible = Qt.inputMethod.visible
    }
}