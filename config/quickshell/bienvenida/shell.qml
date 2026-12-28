import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "Colores.js" as Paleta

PanelWindow {
    id: raiz

    visible: false
    focusable: true
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hypr-bienvenida"
    WlrLayershell.keyboardFocus: raiz.abierto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool abierto: false
    property var datos: ({})
    property var pasosData: (datos && datos.pasos) ? datos.pasos : []
    property var tarjetasData: (datos && datos.tarjetas) ? datos.tarjetas : []
    property var atajosData: (datos && datos.atajos) ? datos.atajos : []
    readonly property string fuenteUI: (datos && datos.fuente) ? String(datos.fuente) : "JetBrainsMono Nerd Font"
    readonly property real escalaUI: {
        var v = Number((datos && datos.escala !== undefined) ? datos.escala : 1.0)
        return (v >= 0.8 && v <= 1.3) ? v : 1.0
    }

    function fs(n) {
        return Math.max(7, Math.round(Number(n) * raiz.escalaUI))
    }

    function abrir() {
        timerMatar.stop()
        raiz.visible = true
        raiz.abierto = true
        procDatos.running = false
        procDatos.running = true
        focoEscape.forceActiveFocus()
    }

    function cerrar() {
        raiz.abierto = false
        raiz.visible = false
        timerMatar.restart()
    }

    function alternar() {
        if (raiz.abierto)
            cerrar()
        else
            abrir()
    }

    function procesarDatos(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && typeof d === "object")
                raiz.datos = d
        } catch (e) {
        }
    }

    function lanzar(cmd) {
        libre.command = cmd
        libre.startDetached()
    }

    function abrirPanel() {
        raiz.cerrar()
        raiz.lanzar(["@HOME@/.local/bin/hypr-panel", "open"])
    }

    function abrirAyuda() {
        raiz.cerrar()
        raiz.lanzar(["@HOME@/.local/bin/hypr-ayuda", "open"])
    }

    IpcHandler {
        target: "bienvenida"

        function toggle(): void { raiz.alternar() }
        function open(): void { raiz.abrir() }
        function close(): void { raiz.cerrar() }
        function isOpen(): bool { return raiz.abierto }
    }

    Process {
        id: procDatos
        command: ["@HOME@/.local/bin/hypr-bienvenida", "--datos"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarDatos(this.text)
        }
    }

    Process { id: libre; running: false }
    Process { id: procMatar; running: false }

    Timer {
        id: timerMatar
        interval: 160
        repeat: false
        onTriggered: {
            procMatar.command = ["pkill", "-f", "(^|/)(qs|quickshell) -n -c bienvenida -d$"]
            procMatar.startDetached()
        }
    }

    Item {
        id: focoEscape
        anchors.fill: parent
        focus: false
        Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Escape) {
                raiz.cerrar()
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                raiz.cerrar()
                event.accepted = true
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Paleta.fondo
    }

    MouseArea {
        anchors.fill: parent
        z: 0
        onClicked: raiz.cerrar()
    }

    Rectangle {
        id: tarjeta
        anchors.centerIn: parent
        width: Math.min(1020, parent.width - 72)
        height: Math.min(720, parent.height - 52)
        radius: 22
        color: Paleta.surface
        border.width: 1
        border.color: Paleta.borde
        clip: true
        z: 1

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: {}
        }

        Rectangle {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: 3
            radius: 2
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Paleta.primary }
                GradientStop { position: 0.5; color: Paleta.tertiary }
                GradientStop { position: 1.0; color: Paleta.secondary }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 24
            spacing: 10

            // ---------- Cabecera ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 14

                Rectangle {
                    Layout.preferredWidth: 48
                    Layout.preferredHeight: 48
                    radius: 15
                    color: Paleta.acentoSuave
                    border.width: 1
                    border.color: Paleta.borde
                    Text {
                        anchors.centerIn: parent
                        text: "󰣇"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(24)
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 1

                    Text {
                        text: "BIENVENIDO A"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(9)
                        font.bold: true
                        font.letterSpacing: 1.7
                    }
                    Text {
                        text: "hypr-aurora"
                        color: Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(24)
                        font.bold: true
                    }
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: (datos.saludo || "Buenas") + ", " + (datos.usuario || "") + "  ·  " + (datos.fecha || "")
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        elide: Text.ElideRight
                    }
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: datos.resumen || "Hyprland"
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(9)
                        opacity: 0.85
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 34
                    Layout.preferredHeight: 34
                    radius: 10
                    color: areaCerrar.containsMouse ? Paleta.panelAlto : "transparent"
                    border.width: 1
                    border.color: areaCerrar.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "󰅖"
                        color: areaCerrar.containsMouse ? Paleta.primary : Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(14)
                    }
                    MouseArea {
                        id: areaCerrar
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.cerrar()
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Paleta.borde
            }

            // ---------- Contenido desplazable ----------
            Flickable {
                id: flick
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: cuerpo.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.VerticalFlick
                WheelHandler {
                    onWheel: (event) => {
                        var maxY = flick.contentHeight - flick.height
                        if (maxY > 0)
                            flick.contentY = Math.max(0, Math.min(maxY, flick.contentY - event.angleDelta.y * 0.5))
                    }
                }

                ColumnLayout {
                    id: cuerpo
                    width: flick.width
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 14

                        // Primeros pasos
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 545
                            spacing: 7

                            Text {
                                text: "PRIMEROS PASOS"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Repeater {
                                model: raiz.pasosData
                                delegate: RowLayout {
                                    id: filaPaso
                                    property var paso: modelData
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 9

                                    Rectangle {
                                        Layout.preferredWidth: 24
                                        Layout.preferredHeight: 24
                                        Layout.alignment: Qt.AlignTop
                                        radius: 8
                                        color: Paleta.acentoSuave
                                        border.width: 1
                                        border.color: Paleta.primary
                                        Text {
                                            anchors.centerIn: parent
                                            text: String(index + 1)
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 0
                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: filaPaso.paso.titulo || ""
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(11)
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: filaPaso.paso.detalle || ""
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            wrapMode: Text.WordWrap
                                            lineHeight: 1.15
                                        }
                                    }
                                }
                            }
                        }

                        // Estado actual
                        ColumnLayout {
                            Layout.preferredWidth: 365
                            Layout.fillWidth: false
                            Layout.minimumWidth: 0
                            spacing: 7

                            Text {
                                text: "TU ESCRITORIO AHORA"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                columns: 2
                                columnSpacing: 7
                                rowSpacing: 7

                                Repeater {
                                    model: raiz.tarjetasData
                                    delegate: Rectangle {
                                        id: tarjetaDato
                                        property var dato: modelData
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 66
                                        radius: 10
                                        color: Paleta.panel
                                        border.width: 1
                                        border.color: Paleta.outlineVariant

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 1

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 5
                                                Text {
                                                    text: tarjetaDato.dato.icono || "•"
                                                    color: Paleta.secondary
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(11)
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: (tarjetaDato.dato.titulo || "").toUpperCase()
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    font.bold: true
                                                    font.letterSpacing: 0.7
                                                    elide: Text.ElideRight
                                                }
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: tarjetaDato.dato.valor || "—"
                                                color: Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(9)
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: tarjetaDato.dato.detalle || ""
                                                color: Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(8)
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Atajos esenciales
                    ColumnLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 7

                        Text {
                            text: "ATAJOS ESENCIALES"
                            color: Paleta.primary
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            font.bold: true
                            font.letterSpacing: 1.4
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            spacing: 12

                            Repeater {
                                model: raiz.atajosData
                                delegate: ColumnLayout {
                                    id: columnaGrupo
                                    property var grupo: modelData
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 4

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 5
                                        Text {
                                            text: columnaGrupo.grupo.icono || "•"
                                            color: Paleta.tertiary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(11)
                                        }
                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: columnaGrupo.grupo.titulo || ""
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Repeater {
                                        model: columnaGrupo.grupo && columnaGrupo.grupo.items ? columnaGrupo.grupo.items : []
                                        delegate: RowLayout {
                                            id: filaAtajo
                                            property var atajo: modelData
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 6

                                            Text {
                                                text: filaAtajo.atajo.icono || "•"
                                                color: Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(10)
                                                Layout.preferredWidth: 15
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: filaAtajo.atajo.titulo || ""
                                                color: Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(9)
                                                elide: Text.ElideRight
                                            }
                                            Rectangle {
                                                Layout.preferredWidth: Math.min(158, Math.max(66, textoAtajo.implicitWidth + 14))
                                                Layout.preferredHeight: 22
                                                radius: 7
                                                color: filaAtajo.atajo.asignado ? Paleta.acentoSuave : Paleta.panel
                                                border.width: 1
                                                border.color: filaAtajo.atajo.asignado ? Paleta.primary : Paleta.outlineVariant
                                                Text {
                                                    id: textoAtajo
                                                    anchors.centerIn: parent
                                                    text: filaAtajo.atajo.asignado ? filaAtajo.atajo.tecla : "Sin asignar"
                                                    color: filaAtajo.atajo.asignado ? Paleta.primary : Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    font.bold: filaAtajo.atajo.asignado
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ---------- Pie ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 10

                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    text: datos.consejo || "Pulsa F1 cuando quieras para abrir la ayuda completa."
                    color: Paleta.onSurfaceVariant
                    font.family: raiz.fuenteUI
                    font.pixelSize: raiz.fs(9)
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                }

                Rectangle {
                    Layout.preferredWidth: 114
                    Layout.preferredHeight: 32
                    radius: 9
                    color: areaPanel.containsMouse ? Paleta.panelAlto : "transparent"
                    border.width: 1
                    border.color: areaPanel.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "Abrir panel"
                        color: areaPanel.containsMouse ? Paleta.primary : Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        font.bold: true
                    }
                    MouseArea {
                        id: areaPanel
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.abrirPanel()
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 100
                    Layout.preferredHeight: 32
                    radius: 9
                    color: areaAyuda.containsMouse ? Paleta.panelAlto : "transparent"
                    border.width: 1
                    border.color: areaAyuda.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "Ver ayuda"
                        color: areaAyuda.containsMouse ? Paleta.primary : Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        font.bold: true
                    }
                    MouseArea {
                        id: areaAyuda
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.abrirAyuda()
                    }
                }

                Rectangle {
                    Layout.preferredWidth: 104
                    Layout.preferredHeight: 32
                    radius: 9
                    color: areaEntendido.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                    border.width: 1
                    border.color: areaEntendido.containsMouse ? Paleta.primary : Paleta.primary
                    Text {
                        anchors.centerIn: parent
                        text: "Entendido"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        font.bold: true
                    }
                    MouseArea {
                        id: areaEntendido
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.cerrar()
                    }
                }
            }
        }
    }
}
