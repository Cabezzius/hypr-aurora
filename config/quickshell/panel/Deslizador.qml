import QtQuick
import QtQuick.Controls
import "Colores.js" as Paleta

Slider {
    id: control
    from: 0
    to: 100
    stepSize: 1

    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: 180
        implicitHeight: 5
        width: control.availableWidth
        height: 5
        radius: 2.5
        color: Paleta.panelAlto

        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 2.5
            color: Paleta.primary
        }
    }

    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        implicitWidth: 16
        implicitHeight: 16
        radius: 8
        color: control.pressed ? Paleta.tertiary : Paleta.primary
        border.width: 2
        border.color: Paleta.surfaceContainer
    }
}
