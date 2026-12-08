import QtQuick
import Quickshell
import Quickshell.Services.UPower

ShellRoot {
    NetworkStats {
        id: network
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property ShellScreen modelData
            screen: modelData
            anchors {
                top: true
                left: true
                right: true
            }
            implicitHeight: 32
            color: "#20242b"

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                text: `↓ ${network.formatRate(network.receiveRate)}   ↑ ${network.formatRate(network.transmitRate)}`
                color: "#f2f4f8"
                font.pixelSize: 14
            }

            Row {
                anchors.right: parent.right
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 16

                Text {
                    readonly property UPowerDevice battery: UPower.displayDevice
                    visible: battery !== null && battery.ready && battery.isPresent
                    text: visible ? `Battery ${Math.round(battery.percentage * 100)}%` : ""
                    color: "#f2f4f8"
                    font.pixelSize: 14
                }

                Text {
                    text: Qt.formatTime(clock.date, "h:mm AP")
                    color: "#f2f4f8"
                    font.pixelSize: 14
                }
            }
        }
    }
}
