import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import "Colores.js" as Paleta

PanelWindow {
    id: raiz

    visible: abierto
    focusable: false
    color: "transparent"
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hypr-vista-previa"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}

    property bool abierto: false
    property int espacioId: 0
    property bool espacioActivo: false
    property var pos: ({})
    property var clientes: []
    property var ventanas: []
    property bool posListo: false
    property bool clientesListos: false
    property int monitorAncho: 1920
    property int monitorAlto: 1080
    property int monitorX: 0
    property int monitorY: 0
    property int tarjetaX: 0
    property int tarjetaY: 0
    readonly property int anchoTarjeta: 310
    readonly property int anchoMiniatura: 278
    readonly property int altoMiniatura: Math.max(110, Math.min(220, Math.round(anchoMiniatura * monitorAlto / Math.max(1, monitorAncho))))
    readonly property int altoTarjeta: 94 + altoMiniatura

    function mostrar(id) {
        timerOcultar.stop()
        if (!id || id <= 0)
            return
        if (raiz.abierto && raiz.espacioId === id)
            return
        raiz.abierto = false
        raiz.espacioId = id
        raiz.ventanas = []
        raiz.posListo = false
        raiz.clientesListos = false
        procPosicion.running = false
        procPosicion.running = true
        procClientes.running = false
        procClientes.running = true
        try {
            Hyprland.refreshToplevels()
        } catch (e) {
        }
    }

    function ocultar(id) {
        if (id && id > 0 && raiz.espacioId > 0 && id !== raiz.espacioId)
            return
        timerOcultar.restart()
    }

    function ocultarYa() {
        raiz.abierto = false
        raiz.espacioId = 0
        raiz.ventanas = []
        raiz.posListo = false
        raiz.clientesListos = false
    }

    function intentarMostrar() {
        if (raiz.espacioId > 0 && raiz.posListo && raiz.clientesListos)
            raiz.abierto = true
    }

    function colocar() {
        var W = raiz.anchoTarjeta
        var H = raiz.altoTarjeta
        var mw = raiz.monitorAncho
        var mh = raiz.monitorAlto
        var cx = Number(raiz.pos.cursor_x || 0) - raiz.monitorX
        var cy = Number(raiz.pos.cursor_y || 0) - raiz.monitorY
        var posBarra = String(raiz.pos.posicion || "top")
        var grosor = Number(raiz.pos.grosor || 44)
        var margen = 8
        var x = 0
        var y = 0
        if (posBarra === "bottom") {
            x = cx - W / 2
            y = mh - grosor - 6 - H
        } else if (posBarra === "left") {
            x = grosor + 6
            y = cy - H / 2
        } else if (posBarra === "right") {
            x = mw - grosor - 6 - W
            y = cy - H / 2
        } else {
            x = cx - W / 2
            y = grosor + 6
        }
        raiz.tarjetaX = Math.round(Math.max(margen, Math.min(mw - W - margen, x)))
        raiz.tarjetaY = Math.round(Math.max(margen, Math.min(mh - H - margen, y)))
    }

    function reconstruir() {
        var mapa = {}
        try {
            var lista = (Hyprland.toplevels && Hyprland.toplevels.values) ? Hyprland.toplevels.values : []
            for (var t = 0; t < lista.length; t++) {
                var top = lista[t]
                if (top && top.address)
                    mapa[String(top.address).replace(/^0x/i, "")] = top
            }
        } catch (e) {
        }
        var resultado = []
        for (var k = 0; k < raiz.clientes.length; k++) {
            var c = raiz.clientes[k]
            if (!c || c.mapped === false || c.hidden)
                continue
            var ws = c.workspace || {}
            if (Number(ws.id || 0) !== Number(raiz.espacioId))
                continue
            var pos = c.at || [0, 0]
            var tam = c.size || [0, 0]
            resultado.push({
                direccion: c.address || "",
                titulo: c.title || c.class || "Ventana",
                clase: c.class || "",
                activa: !!c.active,
                x: Number(pos[0] || 0),
                y: Number(pos[1] || 0),
                w: Number(tam[0] || 0),
                h: Number(tam[1] || 0),
                flotante: !!c.floating,
                toplevel: mapa[String(c.address || "").replace(/^0x/i, "")] || null
            })
        }
        raiz.ventanas = resultado
    }

    Process {
        id: procPosicion
        command: ["@HOME@/.local/bin/hypr-espacios", "--posicion"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(this.text)
                    raiz.pos = d
                    raiz.monitorAncho = Number(d.ancho || 1920)
                    raiz.monitorAlto = Number(d.alto || 1080)
                    raiz.monitorX = Number(d.monitor_x || 0)
                    raiz.monitorY = Number(d.monitor_y || 0)
                    raiz.espacioActivo = Number(d.activa || 0) === Number(raiz.espacioId)
                    raiz.colocar()
                    raiz.posListo = true
                    raiz.intentarMostrar()
                } catch (e) {
                    raiz.posListo = true
                    raiz.intentarMostrar()
                }
            }
        }
    }

    Process {
        id: procClientes
        command: ["hyprctl", "-j", "clients"]
        running: false
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var lista = JSON.parse(this.text)
                    raiz.clientes = Array.isArray(lista) ? lista : []
                } catch (e) {
                    raiz.clientes = []
                }
                raiz.reconstruir()
                raiz.clientesListos = true
                raiz.intentarMostrar()
            }
        }
    }

    Timer {
        id: timerOcultar
        interval: 130
        repeat: false
        onTriggered: raiz.ocultarYa()
    }

    Timer {
        id: timerRefresco
        interval: 800
        repeat: true
        running: raiz.abierto
        onTriggered: {
            procClientes.running = false
            procClientes.running = true
            try {
                Hyprland.refreshToplevels()
            } catch (e) {
            }
        }
    }

    IpcHandler {
        target: "vista"

        function mostrar(id: string): void { raiz.mostrar(Number(id)) }
        function ocultar(id: string): void { raiz.ocultar(Number(id)) }
        function estado(): string { return raiz.abierto ? "true:" + raiz.espacioId : "false" }
        function isOpen(): bool { return raiz.abierto }
    }

    Rectangle {
        id: tarjeta
        visible: raiz.abierto
        x: raiz.tarjetaX
        y: raiz.tarjetaY
        width: raiz.anchoTarjeta
        height: raiz.altoTarjeta
        radius: 16
        color: Paleta.panel
        border.width: raiz.espacioActivo ? 2 : 1
        border.color: raiz.espacioActivo ? Paleta.primary : Paleta.outlineVariant

        Column {
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
                margins: 16
            }
            spacing: 10

            Rectangle {
                width: parent.width
                height: 40
                radius: 11
                color: "transparent"

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 4
                    text: "ESPACIO " + raiz.espacioId
                    color: raiz.espacioActivo ? Paleta.primary : Paleta.onSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 15
                    font.bold: true
                    font.letterSpacing: 1.2
                }

                Rectangle {
                    visible: raiz.espacioActivo
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    width: badgeActivo.implicitWidth + 16
                    height: 24
                    radius: 8
                    color: Paleta.acentoSuave
                    Text {
                        id: badgeActivo
                        anchors.centerIn: parent
                        text: "ACTIVO"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 10
                        font.bold: true
                    }
                }
            }

            Rectangle {
                id: miniaturaEspacio
                width: parent.width
                height: raiz.altoMiniatura
                radius: 10
                color: Paleta.surfaceContainer
                border.width: 1
                border.color: Paleta.outlineVariant
                clip: true

                readonly property real escala: Math.min(width / Math.max(1, raiz.monitorAncho),
                                                         height / Math.max(1, raiz.monitorAlto))
                readonly property real offsetX: (width - raiz.monitorAncho * escala) / 2
                readonly property real offsetY: (height - raiz.monitorAlto * escala) / 2
                readonly property real anchoLienzo: raiz.monitorAncho * escala
                readonly property real altoLienzo: raiz.monitorAlto * escala

                Rectangle {
                    x: miniaturaEspacio.offsetX
                    y: miniaturaEspacio.offsetY
                    width: miniaturaEspacio.anchoLienzo
                    height: miniaturaEspacio.altoLienzo
                    color: "transparent"
                    border.width: 1
                    border.color: Paleta.borde
                    opacity: 0.6
                }

                Repeater {
                    model: raiz.ventanas
                    delegate: Rectangle {
                        id: tilePreview
                        property var ventana: modelData
                        readonly property real escala: miniaturaEspacio.escala
                        readonly property real bx: Math.max(0, Math.min(miniaturaEspacio.anchoLienzo - 12,
                                                                      (ventana.x - raiz.monitorX) * escala))
                        readonly property real by: Math.max(0, Math.min(miniaturaEspacio.altoLienzo - 10,
                                                                      (ventana.y - raiz.monitorY) * escala))
                        x: miniaturaEspacio.offsetX + bx
                        y: miniaturaEspacio.offsetY + by
                        width: Math.max(12, Math.min(miniaturaEspacio.anchoLienzo - bx,
                                                     ventana.w * escala))
                        height: Math.max(10, Math.min(miniaturaEspacio.altoLienzo - by,
                                                      ventana.h * escala))
                        z: ventana.flotante ? 2 : 1
                        radius: 4
                        color: Paleta.surface
                        border.width: (ventana.activa) ? 2 : 1
                        border.color: (ventana.activa) ? Paleta.primary : Paleta.outlineVariant
                        clip: true

                        Text {
                            anchors.centerIn: parent
                            width: Math.max(0, parent.width - 6)
                            visible: !capturaVentana.hasContent
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            text: ventana.clase || ventana.titulo || "Ventana"
                            color: Paleta.onSurfaceVariant
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 8
                        }

                        ScreencopyView {
                            id: capturaVentana
                            anchors.fill: parent
                            captureSource: (raiz.abierto && tilePreview.ventana.toplevel
                                            && tilePreview.ventana.toplevel.wayland)
                                           ? tilePreview.ventana.toplevel.wayland : null
                            live: raiz.abierto
                            paintCursor: false
                            constraintSize: Qt.size(Math.max(1, Math.round(width)),
                                                    Math.max(1, Math.round(height)))
                        }
                    }
                }

                Text {
                    anchors.centerIn: parent
                    visible: raiz.ventanas.length === 0
                    text: "Sin ventanas"
                    color: Paleta.onSurfaceVariant
                    opacity: 0.6
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
            }
        }
    }
}
