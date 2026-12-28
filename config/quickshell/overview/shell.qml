import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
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
    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hypr-overview"
    WlrLayershell.keyboardFocus: raiz.abierto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property var espacios: []
    property var ventanas: []
    property var grupos: []
    property bool abierto: false
    property string hora: ""
    property string fecha: ""
    property bool vistasPrevias: true
    property int monitorAncho: 1920
    property int monitorAlto: 1080
    property int monitorX: 0
    property int monitorY: 0
    readonly property int anchoMiniatura: 278
    readonly property int altoMiniatura: Math.max(120, Math.min(240, Math.round(anchoMiniatura * monitorAlto / Math.max(1, monitorAncho))))

    function actualizar() {
        procEspacios.running = false
        procEspacios.running = true
        procVentanas.running = false
        procVentanas.running = true
        try {
            Hyprland.refreshToplevels()
        } catch (e) {
        }
    }

    function reconstruir() {
        var porId = {}
        var base = [1, 2, 3, 4, 5]
        for (var b = 0; b < base.length; b++) {
            porId[base[b]] = { id: base[b], nombre: String(base[b]), activo: false, ventanas: [] }
        }
        for (var i = 0; i < raiz.espacios.length; i++) {
            var w = raiz.espacios[i]
            if (!w || w.id === undefined || w.id === null || w.id <= 0)
                continue
            if (!porId[w.id])
                porId[w.id] = { id: w.id, nombre: w.name || String(w.id), activo: false, ventanas: [] }
            porId[w.id].activo = !!w.active
        }
        var mapaToplevels = {}
        try {
            var listaToplevels = (Hyprland.toplevels && Hyprland.toplevels.values) ? Hyprland.toplevels.values : []
            for (var t = 0; t < listaToplevels.length; t++) {
                var top = listaToplevels[t]
                if (top && top.address)
                    mapaToplevels[String(top.address).replace(/^0x/i, "")] = top
            }
        } catch (e) {
        }
        for (var k = 0; k < raiz.ventanas.length; k++) {
            var c = raiz.ventanas[k]
            if (!c || c.mapped === false || c.hidden)
                continue
            var wid = (c.workspace && c.workspace.id !== undefined) ? c.workspace.id : 0
            if (wid === null || wid === undefined || wid <= 0)
                continue
            if (!porId[wid])
                porId[wid] = { id: wid, nombre: String(wid), activo: false, ventanas: [] }
            var pos = c.at || [0, 0]
            var tam = c.size || [0, 0]
            porId[wid].ventanas.push({
                direccion: c.address || "",
                titulo: c.title || c.class || "Ventana",
                clase: c.class || "",
                activa: !!c.active,
                x: Number(pos[0] || 0),
                y: Number(pos[1] || 0),
                w: Number(tam[0] || 0),
                h: Number(tam[1] || 0),
                flotante: !!c.floating,
                toplevel: mapaToplevels[String(c.address || "").replace(/^0x/i, "")] || null
            })
        }
        var ids = Object.keys(porId).map(function (x) { return parseInt(x, 10) })
        ids.sort(function (a, b) { return a - b })
        var lista = []
        for (var m = 0; m < ids.length; m++) {
            var g = porId[ids[m]]
            g.ventanas.sort(function (a, b) { return (b.activa ? 1 : 0) - (a.activa ? 1 : 0) })
            lista.push(g)
        }
        raiz.grupos = lista
    }

    function abrir() {
        timerMatar.stop()
        raiz.abierto = true
        raiz.visible = true
        procAjustes.running = false
        procAjustes.running = true
        procMonitores.running = false
        procMonitores.running = true
        raiz.actualizar()
        // refrescar también tras un instante para captar el estado actual
        refrescoInicial.restart()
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

    function enfocarVentana(direccion) {
        if (direccion) {
            accion.exec(["hyprctl", "eval",
                'hl.dispatch(hl.dsp.focus({ window = "address:' + direccion + '" }))'])
        }
        cerrar()
    }

    function enfocarEspacio(id) {
        accion.exec(["hyprctl", "eval",
            "hl.dispatch(hl.dsp.focus({ workspace = " + id + " }))"])
        cerrar()
    }

    Process {
        id: procEspacios
        command: ["hyprctl", "-j", "workspaces"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    raiz.espacios = JSON.parse(this.text)
                } catch (e) {
                    raiz.espacios = []
                }
                raiz.reconstruir()
            }
        }
    }

    Process {
        id: procVentanas
        command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    raiz.ventanas = JSON.parse(this.text)
                } catch (e) {
                    raiz.ventanas = []
                }
                raiz.reconstruir()
            }
        }
    }

    Process {
        id: procAjustes
        command: ["@HOME@/.local/bin/hypr-ajustes", "--list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(this.text)
                    if (d && d.valores)
                        raiz.vistasPrevias = d.valores.overview_vistas_previas !== false
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procMonitores
        command: ["hyprctl", "-j", "monitors"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var monitores = JSON.parse(this.text)
                    if (monitores && monitores.length) {
                        var m = monitores.find(function (x) { return x && x.focused }) || monitores[0]
                        raiz.monitorAncho = Number(m.width || 1920)
                        raiz.monitorAlto = Number(m.height || 1080)
                        raiz.monitorX = Number(m.x || 0)
                        raiz.monitorY = Number(m.y || 0)
                    }
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: accion
        running: false
    }

    Process { id: procMatar; running: false }

    Timer {
        id: timerMatar
        interval: 220
        repeat: false
        onTriggered: {
            procMatar.command = ["pkill", "-f", "(^|/)(qs|quickshell) -n -c overview -d$"]
            procMatar.startDetached()
        }
    }

    Timer {
        id: refrescoInicial
        interval: 180
        repeat: false
        onTriggered: raiz.actualizar()
    }

    Timer {
        interval: 900
        running: raiz.abierto
        repeat: true
        onTriggered: raiz.actualizar()
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            var d = new Date()
            var hh = String(d.getHours()).padStart(2, "0")
            var mm = String(d.getMinutes()).padStart(2, "0")
            raiz.hora = hh + ":" + mm
            var dias = ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]
            var meses = ["enero", "febrero", "marzo", "abril", "mayo", "junio",
                         "julio", "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
            raiz.fecha = dias[d.getDay()] + ", " + d.getDate() + " de " + meses[d.getMonth()]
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
            }
        }
    }

    IpcHandler {
        target: "overview"

        function toggle(): void { raiz.alternar() }
        function open(): void { raiz.abrir() }
        function close(): void { raiz.cerrar() }
        function reload(): void { raiz.actualizar() }
        function isOpen(): bool { return raiz.abierto }
    }

    // Fondo oscuro translúcido
    Rectangle {
        anchors.fill: parent
        color: Paleta.fondo
    }

    // Línea de acento superior
    Rectangle {
        anchors {
            top: parent.top
            left: parent.left
            right: parent.right
        }
        height: 3
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Paleta.primary }
            GradientStop { position: 0.5; color: Paleta.tertiary }
            GradientStop { position: 1.0; color: Paleta.secondary }
        }
    }

    // Clic en el fondo para cerrar
    MouseArea {
        anchors.fill: parent
        z: 0
        onClicked: raiz.cerrar()
    }

    Item {
        id: contenido
        anchors.fill: parent
        anchors.leftMargin: 56
        anchors.rightMargin: 56
        anchors.topMargin: 42
        anchors.bottomMargin: 36
        z: 1

        // ---------- Cabecera ----------
        RowLayout {
            id: cabecera
            anchors {
                top: parent.top
                left: parent.left
                right: parent.right
            }
            height: 76
            spacing: 18

            ColumnLayout {
                spacing: 2
                Text {
                    text: "ESPACIOS DE TRABAJO"
                    color: Paleta.primary
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 30
                    font.bold: true
                    font.letterSpacing: 2
                }
                Text {
                    text: raiz.vistasPrevias ? "Vista general en vivo de espacios y ventanas · Hyprland" : "Vista general de ventanas · Hyprland"
                    color: Paleta.onSurfaceVariant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 13
                }
            }

            Item { Layout.fillWidth: true }

            // Acciones rápidas
            RowLayout {
                spacing: 10
                Repeater {
                    model: [
                        { etiqueta: "󰌾  Bloquear", accion: "bloquear" },
                        { etiqueta: "󰍹  Fondo", accion: "fondo" },
                        { etiqueta: "󰒓  Sesión", accion: "sesion" }
                    ]
                    delegate: Rectangle {
                        property bool encima: false
                        width: textoBoton.implicitWidth + 28
                        height: 38
                        radius: 11
                        color: encima ? Paleta.acentoSuave : Paleta.panel
                        border.width: 1
                        border.color: encima ? Paleta.primary : Paleta.outlineVariant
                        Text {
                            id: textoBoton
                            anchors.centerIn: parent
                            text: modelData.etiqueta
                            color: Paleta.onSurface
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            font.bold: true
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: parent.encima = true
                            onExited: parent.encima = false
                            onClicked: {
                                if (modelData.accion === "bloquear") {
                                    accion.exec(["loginctl", "lock-session"])
                                    raiz.cerrar()
                                } else if (modelData.accion === "fondo") {
                                    raiz.cerrar()
                                    accion.exec(["@HOME@/.local/bin/hypr-wallpaper"])
                                } else if (modelData.accion === "sesion") {
                                    raiz.cerrar()
                                    accion.exec(["@HOME@/.local/bin/hypr-session-menu"])
                                }
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                spacing: 2
                Text {
                    text: raiz.hora
                    color: Paleta.onSurface
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 30
                    font.bold: true
                    Layout.alignment: Qt.AlignRight
                }
                Text {
                    text: raiz.fecha
                    color: Paleta.onSurfaceVariant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 12
                    Layout.alignment: Qt.AlignRight
                }
            }
        }

        Rectangle {
            id: separador
            anchors {
                top: cabecera.bottom
                topMargin: 16
                left: parent.left
                right: parent.right
            }
            height: 1
            color: Paleta.borde
        }

        // ---------- Tarjetas de espacios ----------
        Flow {
            id: flujo
            anchors {
                top: separador.bottom
                topMargin: 26
                left: parent.left
                right: parent.right
                bottom: pie.top
                bottomMargin: 18
            }
            spacing: 18

            Repeater {
                model: raiz.grupos
                delegate: Rectangle {
                    id: tarjeta
                    property var espacio: modelData
                    property int numVentanas: Math.max(1, espacio.ventanas.length)
                    width: 310
                    height: raiz.vistasPrevias ? (78 + raiz.altoMiniatura + 16) : (78 + numVentanas * 50 + 16)
                    radius: 16
                    color: espacio.activo ? Paleta.panelAlto : Paleta.panel
                    border.width: espacio.activo ? 2 : 1
                    border.color: espacio.activo ? Paleta.primary : Paleta.outlineVariant

                    Column {
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 16
                        }
                        spacing: 10

                        // Cabecera del espacio (clic para ir al espacio)
                        Rectangle {
                            id: cabeceraEspacio
                            width: parent.width
                            height: 40
                            radius: 11
                            color: cabeceraEspacio.encima ? Paleta.acentoSuave : "transparent"

                            property alias encima: areaCabecera.containsMouse

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.leftMargin: 4
                                text: "ESPACIO " + tarjeta.espacio.id
                                color: tarjeta.espacio.activo ? Paleta.primary : Paleta.onSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 15
                                font.bold: true
                                font.letterSpacing: 1.2
                            }

                            Rectangle {
                                visible: tarjeta.espacio.activo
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

                            MouseArea {
                                id: areaCabecera
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.enfocarEspacio(tarjeta.espacio.id)
                            }
                        }

                        // Vista previa en vivo del espacio (mini-mapa de ventanas)
                        Rectangle {
                            id: miniaturaEspacio
                            visible: raiz.vistasPrevias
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
                                model: tarjeta.espacio.ventanas
                                delegate: Rectangle {
                                    id: tilePreview
                                    property var ventana: modelData
                                    property bool encima: false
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
                                    border.width: (encima || ventana.activa) ? 2 : 1
                                    border.color: (encima || ventana.activa) ? Paleta.primary : Paleta.outlineVariant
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
                                        captureSource: (raiz.abierto && raiz.vistasPrevias
                                                        && tilePreview.ventana.toplevel
                                                        && tilePreview.ventana.toplevel.wayland)
                                                       ? tilePreview.ventana.toplevel.wayland : null
                                        live: raiz.abierto && raiz.vistasPrevias
                                        paintCursor: false
                                        constraintSize: Qt.size(Math.max(1, Math.round(width)),
                                                                Math.max(1, Math.round(height)))
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onEntered: tilePreview.encima = true
                                        onExited: tilePreview.encima = false
                                        onClicked: raiz.enfocarVentana(tilePreview.ventana.direccion)
                                    }
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: tarjeta.espacio.ventanas.length === 0
                                text: "Sin ventanas"
                                color: Paleta.onSurfaceVariant
                                opacity: 0.6
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                            }
                        }

                        // Lista de ventanas cuando las vistas previas están desactivadas
                        Column {
                            visible: !raiz.vistasPrevias
                            width: parent.width
                            spacing: 10

                            Repeater {
                                model: tarjeta.espacio.ventanas
                                delegate: Rectangle {
                                    id: fila
                                    property bool encima: false
                                    width: parent.width
                                    height: 44
                                    radius: 10
                                    color: encima ? Paleta.acentoSuave : "transparent"
                                    border.width: filaModel.activa ? 1 : 0
                                    border.color: filaModel.activa ? Paleta.primary : "transparent"

                                    property var filaModel: modelData

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onEntered: fila.encima = true
                                        onExited: fila.encima = false
                                        onClicked: raiz.enfocarVentana(filaModel.direccion)
                                    }

                                    Row {
                                        anchors.fill: parent
                                        anchors.leftMargin: 6
                                        anchors.rightMargin: 6
                                        spacing: 8

                                        Rectangle {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 8
                                            height: 8
                                            radius: 4
                                            color: fila.filaModel.activa ? Paleta.primary : Paleta.onSurfaceVariant
                                            opacity: fila.filaModel.activa ? 1.0 : 0.55
                                        }

                                        Column {
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: parent.width - 22
                                            spacing: 1
                                            Text {
                                                width: parent.width
                                                text: fila.filaModel.titulo
                                                elide: Text.ElideRight
                                                color: fila.filaModel.activa ? Paleta.onSurface : Paleta.onSurfaceVariant
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 12
                                                font.bold: true
                                            }
                                            Text {
                                                width: parent.width
                                                text: fila.filaModel.clase
                                                elide: Text.ElideRight
                                                color: Paleta.onSurfaceVariant
                                                opacity: 0.75
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 10
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: tarjeta.espacio.ventanas.length === 0
                                width: parent.width
                                height: 40
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: "Sin ventanas"
                                color: Paleta.onSurfaceVariant
                                opacity: 0.55
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }

        // ---------- Pie ----------
        Text {
            id: pie
            anchors {
                bottom: parent.bottom
                left: parent.left
                right: parent.right
            }
            height: 22
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: "Clic en una ventana o espacio para ir a él   ·   Esc o SUPER+Tab para cerrar"
            color: Paleta.onSurfaceVariant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 12
        }
    }
}
