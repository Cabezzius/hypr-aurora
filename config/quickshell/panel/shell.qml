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
    margins {
        top: 0
        bottom: 0
        left: 0
        right: 0
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hypr-panel"
    WlrLayershell.keyboardFocus: raiz.abierto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool abierto: false
    property bool arrastrando: false
    property var datos: ({})
    property var sistemaTarjetas: []
    property string hora: ""
    property string fecha: ""
    property string vista: "principal"
    property string capturandoId: ""
    property string mensajeAtajos: ""
    property var listaAtajos: []
    property var atajosVisibles: []
    property string filtroAtajos: "Todos"
    property var gruposFiltro: ["Todos", "Aplicaciones", "Ventanas", "Espacios", "Layout", "Paneles", "Escritorio", "Sistema", "Capturas", "Personalizados"]
    property bool dialogoNuevo: false
    property string nuevaEtiqueta: ""
    property string nuevoComando: ""
    property string nuevaTecla: ""
    property string errorNuevo: ""
    property var appsInstaladas: []
    property var appsFiltradas: []
    property string busquedaApp: ""
    property bool cargandoApps: false
    property string nuevoAppId: ""
    property string nuevoIcono: ""
    property bool modoComandoAvanzado: false

    readonly property var audioData: (datos && datos.audio) ? datos.audio : ({ sink: null, sources: [], streams: [] })
    readonly property var sinkData: (audioData && audioData.sink) ? audioData.sink : ({ vol: 0, mute: false, desc: "Sin salida de audio" })
    readonly property var sourcesData: (audioData && audioData.sources) ? audioData.sources : []
    readonly property var streamsData: (audioData && audioData.streams) ? audioData.streams : []
    readonly property var micInfo: sourcesData.length > 0 ? sourcesData[0] : ({ desc: "", vol: 0, mute: false })
    readonly property var cpuData: (datos && datos.cpu) ? datos.cpu : ({ usage: 0, temp: 0, load: [0, 0, 0] })
    readonly property var memData: (datos && datos.memory) ? datos.memory : ({ pct: 0, used: 0, total: 0 })
    readonly property var gpuData: (datos && datos.gpu) ? datos.gpu : ({})
    readonly property var netData: (datos && datos.network) ? datos.network : ({})
    readonly property var monData: (datos && datos.monitor) ? datos.monitor : ({})
    readonly property bool dndActivo: !!(datos && datos.dnd)
    readonly property bool idleActivo: !!(datos && datos.idle_inhibit)
    readonly property bool grabando: !!(datos && datos.recording)

    property var acciones: [
        { id: "dnd", texto: "󰂚  No molestar" },
        { id: "idle", texto: "󰈈  Inhibir inactividad" },
        { id: "rec", texto: "󰑊  Grabar pantalla" },
        { id: "region", texto: "󰑊  Grabar región" },
        { id: "lock", texto: "󰌾  Bloquear" },
        { id: "overview", texto: "󰖯  Overview" },
        { id: "wallpaper", texto: "󰉏  Fondo de pantalla" },
        { id: "session", texto: "󰍃  Sesión" },
        { id: "reload_hypr", texto: "↻  Recargar Hyprland" },
        { id: "reload_waybar", texto: "↻  Reiniciar Waybar" }
    ]

    function actualizar() {
        procDatos.running = false
        procDatos.running = true
    }

    function leerBrillo() {
        procBrillo.running = false
        procBrillo.running = true
    }

    function calcularTarjetas(d) {
        var c = (d && d.cpu) ? d.cpu : {}
        var m = (d && d.memory) ? d.memory : {}
        var g = (d && d.gpu) ? d.gpu : {}
        var n = (d && d.network) ? d.network : {}
        var mo = (d && d.monitor) ? d.monitor : {}
        var carga = c.load || [0, 0, 0]
        return [
            { icon: "󰻠", titulo: "CPU", valor: (c.usage || 0) + "%", detalle: "Temp " + (c.temp || 0) + "°C · Carga " + carga[0] },
            { icon: "󰍛", titulo: "RAM", valor: (m.pct || 0) + "%", detalle: (m.used || 0) + " / " + (m.total || 0) + " GiB" },
            { icon: "󰢮", titulo: "GPU", valor: (g.util || 0) + "% · " + (g.temp || 0) + "°C", detalle: (g.name || "GPU") + " · " + (g.mem_used || 0) + "/" + (g.mem_total || 0) + " MiB · " + (g.power || 0) + " W · " + (g.pstate || "—") },
            { icon: "󰈀", titulo: "Red", valor: n.ifname || "Sin red", detalle: n.ip ? (n.ip + (n.speed ? " · " + n.speed : "")) : "Sin conexión" },
            { icon: "󰍹", titulo: "Monitor", valor: mo.name || "—", detalle: mo.mode || "—" },
            { icon: "󰣇", titulo: "Sesión", valor: (d && d.uptime) ? d.uptime : "—", detalle: "Fondo: " + ((d && d.wallpaper) || "—") }
        ]
    }

    function aplicarDatos(d) {
        raiz.datos = d
        raiz.sistemaTarjetas = raiz.calcularTarjetas(d)
        var s = (d && d.audio && d.audio.sink) ? d.audio.sink : null
        if (s && !masterSlider.pressed)
            masterSlider.value = s.vol
        var srcs = (d && d.audio && d.audio.sources) ? d.audio.sources : []
        if (srcs.length > 0 && !micSlider.pressed)
            micSlider.value = srcs[0].vol
    }

    function abrir() {
        raiz.vista = "principal"
        raiz.capturandoId = ""
        raiz.mensajeAtajos = ""
        raiz.dialogoNuevo = false
        raiz.abierto = true
        raiz.visible = true
        raiz.actualizar()
        raiz.leerBrillo()
        refrescoInicial.restart()
        focoEscape.forceActiveFocus()
    }

    function cerrar() {
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.abierto = false
        raiz.visible = false
    }

    function alternar() {
        if (raiz.abierto)
            cerrar()
        else
            abrir()
    }

    function lanzar(cmd) {
        libre.command = cmd
        libre.startDetached()
    }

    function fijarVolMaster(v) {
        audioProc.exec(["pactl", "set-sink-volume", "@DEFAULT_SINK@", Math.round(v) + "%"])
        refrescoAccion.restart()
    }

    function alternarMuteMaster() {
        audioProc.exec(["pactl", "set-sink-mute", "@DEFAULT_SINK@", "toggle"])
        refrescoAccion.restart()
    }

    function fijarVolMic(v) {
        audioProc.exec(["pactl", "set-source-volume", "@DEFAULT_SOURCE@", Math.round(v) + "%"])
        refrescoAccion.restart()
    }

    function alternarMuteMic() {
        audioProc.exec(["pactl", "set-source-mute", "@DEFAULT_SOURCE@", "toggle"])
        refrescoAccion.restart()
    }

    function fijarVolStream(idx, v) {
        audioProc.exec(["pactl", "set-sink-input-volume", String(idx), Math.round(v) + "%"])
        refrescoAccion.restart()
    }

    function alternarMuteStream(idx) {
        audioProc.exec(["pactl", "set-sink-input-mute", String(idx), "toggle"])
        refrescoAccion.restart()
    }

    function fijarBrillo(v) {
        brilloProc.exec(["@HOME@/.local/bin/hypr-brightness", "set", String(Math.round(v))])
    }

    function abrirAyuda() {
        raiz.cerrar()
        raiz.lanzar(["@HOME@/.local/bin/hypr-ayuda", "open"])
    }

    function abrirAtajos() {
        raiz.vista = "atajos"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.mensajeAtajos = ""
        raiz.filtroAtajos = "Todos"
        raiz.cargarAtajos()
        focoEscape.forceActiveFocus()
    }

    function volverPrincipal() {
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.vista = "principal"
        raiz.mensajeAtajos = ""
        focoEscape.forceActiveFocus()
    }

    function cargarAtajos() {
        procAtajosList.running = false
        procAtajosList.running = true
    }

    function aplicarFiltro() {
        if (raiz.filtroAtajos === "Todos") {
            raiz.atajosVisibles = raiz.listaAtajos
            return
        }
        var res = []
        for (var i = 0; i < raiz.listaAtajos.length; i++) {
            var a = raiz.listaAtajos[i]
            if (a.grupo === raiz.filtroAtajos)
                res.push(a)
        }
        raiz.atajosVisibles = res
    }

    function fijarFiltro(grupo) {
        raiz.filtroAtajos = grupo
        raiz.aplicarFiltro()
    }

    function iniciarCaptura(id) {
        raiz.vista = "atajos"
        raiz.capturandoId = id
        raiz.mensajeAtajos = "Pulsa la nueva combinación para cambiar el atajo… (Esc cancela)"
        focoEscape.forceActiveFocus()
    }

    function iconoApp(icono) {
        if (!icono)
            return ""
        if (icono.startsWith("file://"))
            return icono
        if (icono.startsWith("/"))
            return "file://" + icono
        return Quickshell.iconPath(icono)
    }

    function appPorId(id) {
        for (var i = 0; i < raiz.appsInstaladas.length; i++) {
            if (raiz.appsInstaladas[i].id === id)
                return raiz.appsInstaladas[i]
        }
        return null
    }

    function aplicarFiltroApps() {
        var q = raiz.busquedaApp.trim().toLowerCase()
        if (q === "") {
            raiz.appsFiltradas = raiz.appsInstaladas
            return
        }
        q = q.replace(/[áàäâ]/g, "a").replace(/[éèëê]/g, "e").replace(/[íìïî]/g, "i")
             .replace(/[óòöô]/g, "o").replace(/[úùüû]/g, "u").replace(/ñ/g, "n")
        var res = []
        for (var i = 0; i < raiz.appsInstaladas.length; i++) {
            var a = raiz.appsInstaladas[i]
            if (String(a.busqueda || a.nombre || "").toLowerCase().indexOf(q) >= 0)
                res.push(a)
        }
        raiz.appsFiltradas = res
    }

    function procesarApps(texto) {
        try {
            var lista = JSON.parse(texto)
            if (Array.isArray(lista))
                raiz.appsInstaladas = lista
        } catch (e) {
            raiz.appsInstaladas = []
        }
        raiz.cargandoApps = false
        raiz.aplicarFiltroApps()
    }

    function abrirDialogoNuevo() {
        raiz.nuevaEtiqueta = ""
        raiz.nuevoComando = ""
        raiz.nuevaTecla = ""
        raiz.errorNuevo = ""
        raiz.capturandoId = ""
        raiz.mensajeAtajos = ""
        raiz.nuevoAppId = ""
        raiz.nuevoIcono = ""
        raiz.modoComandoAvanzado = false
        raiz.busquedaApp = ""
        raiz.appsFiltradas = raiz.appsInstaladas
        raiz.dialogoNuevo = true
        raiz.cargandoApps = true
        procApps.running = false
        procApps.running = true
        focoBusquedaDialogo.restart()
    }

    function cerrarDialogoNuevo() {
        raiz.dialogoNuevo = false
        raiz.capturandoId = ""
        raiz.errorNuevo = ""
        raiz.modoComandoAvanzado = false
        focoEscape.forceActiveFocus()
    }

    function seleccionarApp(app) {
        raiz.nuevoAppId = app.id || ""
        raiz.nuevoIcono = app.iconoRuta || app.icono || ""
        raiz.nuevoComando = app.comando || ""
        raiz.nuevaEtiqueta = app.nombre || ""
        raiz.modoComandoAvanzado = false
        raiz.errorNuevo = ""
    }

    function seleccionarAppPorId(appId) {
        var app = raiz.appPorId(appId)
        if (app)
            raiz.seleccionarApp(app)
    }

    function alternarComandoAvanzado() {
        raiz.modoComandoAvanzado = !raiz.modoComandoAvanzado
        raiz.errorNuevo = ""
        if (!raiz.modoComandoAvanzado && raiz.nuevoAppId !== "") {
            var app = raiz.appPorId(raiz.nuevoAppId)
            if (app) {
                raiz.nuevoComando = app.comando || ""
                raiz.nuevoIcono = app.iconoRuta || app.icono || ""
            }
        }
    }

    function capturarTeclaNuevo() {
        raiz.capturandoId = "__nuevo__"
        raiz.errorNuevo = ""
        raiz.mensajeAtajos = "Pulsa la combinación para el nuevo atajo… (Esc cancela)"
        focoEscape.forceActiveFocus()
    }

    function guardarNuevoAtajo() {
        if (!raiz.modoComandoAvanzado && raiz.nuevoAppId === "") {
            raiz.errorNuevo = "Elige una aplicación de la lista"
            return
        }
        if (raiz.modoComandoAvanzado && raiz.nuevoComando.trim() === "") {
            raiz.errorNuevo = "Escribe el nombre o comando del programa"
            return
        }
        if (raiz.nuevaEtiqueta.trim() === "") {
            raiz.errorNuevo = "Ponle un nombre al atajo o elige una aplicación"
            return
        }
        if (raiz.nuevaTecla === "") {
            raiz.errorNuevo = "Pulsa «Capturar tecla» y elige una combinación"
            return
        }
        raiz.errorNuevo = ""
        if (!raiz.modoComandoAvanzado)
            procAtajosCustom.command = ["@HOME@/.local/bin/hypr-atajos", "--add-app", raiz.nuevaEtiqueta, raiz.nuevoAppId, raiz.nuevaTecla]
        else
            procAtajosCustom.command = ["@HOME@/.local/bin/hypr-atajos", "--add-custom", raiz.nuevaEtiqueta, raiz.nuevoComando, raiz.nuevaTecla]
        procAtajosCustom.running = true
    }

    function borrarAtajoCustom(id) {
        procAtajosOp.command = ["@HOME@/.local/bin/hypr-atajos", "--del-custom", id]
        procAtajosOp.running = true
    }

    function addCustomShortcut(etiqueta, comando, tecla) {
        raiz.nuevaEtiqueta = etiqueta
        raiz.nuevoComando = comando
        raiz.nuevaTecla = tecla
        raiz.nuevoAppId = ""
        raiz.nuevoIcono = ""
        raiz.modoComandoAvanzado = true
        raiz.dialogoNuevo = true
        raiz.guardarNuevoAtajo()
    }

    function addAppShortcut(etiqueta, appId, tecla) {
        raiz.nuevaEtiqueta = etiqueta
        raiz.nuevoAppId = appId
        raiz.nuevaTecla = tecla
        raiz.modoComandoAvanzado = false
        raiz.dialogoNuevo = true
        raiz.guardarNuevoAtajo()
    }

    function guardarAtajo(id, combo) {
        procAtajosOp.command = ["@HOME@/.local/bin/hypr-atajos", "--set", id, combo]
        procAtajosOp.running = true
    }

    function restablecerAtajo(id) {
        procAtajosOp.command = ["@HOME@/.local/bin/hypr-atajos", "--reset", id]
        procAtajosOp.running = true
    }

    function restablecerTodo() {
        procAtajosOp.command = ["@HOME@/.local/bin/hypr-atajos", "--reset-all"]
        procAtajosOp.running = true
    }

    function procesarRespuestaAtajos(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                raiz.mensajeAtajos = r.mensaje || "Atajo actualizado"
            } else if (r && r.error) {
                raiz.mensajeAtajos = "Error: " + r.error
            } else {
                raiz.mensajeAtajos = "Respuesta inesperada"
            }
        } catch (e) {
            raiz.mensajeAtajos = "Error al procesar la respuesta"
        }
        raiz.cargarAtajos()
    }

    function procesarRespuestaCustom(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                raiz.dialogoNuevo = false
                raiz.mensajeAtajos = r.mensaje || "Atajo creado"
                raiz.filtroAtajos = "Personalizados"
                raiz.cargarAtajos()
                focoEscape.forceActiveFocus()
            } else if (r && r.error) {
                raiz.errorNuevo = r.error
                raiz.mensajeAtajos = "Error: " + r.error
            } else {
                raiz.errorNuevo = "Respuesta inesperada"
            }
        } catch (e) {
            raiz.errorNuevo = "Error al procesar la respuesta"
        }
    }

    function teclaHyprland(event) {
        var k = event.key
        var mods = []
        if (event.modifiers & Qt.MetaModifier) mods.push("SUPER")
        if (event.modifiers & Qt.ControlModifier) mods.push("CTRL")
        if (event.modifiers & Qt.AltModifier) mods.push("ALT")
        if (event.modifiers & Qt.ShiftModifier) mods.push("SHIFT")
        if (k === Qt.Key_Shift || k === Qt.Key_Control || k === Qt.Key_Alt || k === Qt.Key_Meta || k === 0x01001103)
            return ""
        var nombre = ""
        if (k >= Qt.Key_A && k <= Qt.Key_Z) nombre = String.fromCharCode(k)
        else if (k >= Qt.Key_0 && k <= Qt.Key_9) nombre = String.fromCharCode(k)
        else if (k >= Qt.Key_F1 && k <= Qt.Key_F12) nombre = "F" + (k - Qt.Key_F1 + 1)
        else if (k === Qt.Key_Tab) nombre = "Tab"
        else if (k === Qt.Key_Return || k === Qt.Key_Enter) nombre = "Return"
        else if (k === Qt.Key_Space) nombre = "Space"
        else if (k === Qt.Key_Backspace) nombre = "BackSpace"
        else if (k === Qt.Key_Delete) nombre = "Delete"
        else if (k === Qt.Key_Insert) nombre = "Insert"
        else if (k === Qt.Key_Home) nombre = "Home"
        else if (k === Qt.Key_End) nombre = "End"
        else if (k === Qt.Key_PageUp) nombre = "Page_Up"
        else if (k === Qt.Key_PageDown) nombre = "Page_Down"
        else if (k === Qt.Key_Left) nombre = "left"
        else if (k === Qt.Key_Right) nombre = "right"
        else if (k === Qt.Key_Up) nombre = "up"
        else if (k === Qt.Key_Down) nombre = "down"
        else if (k === Qt.Key_Print) nombre = "PRINT"
        else if (k === Qt.Key_Escape) nombre = "Escape"
        else if (k === Qt.Key_Minus) nombre = "minus"
        else if (k === Qt.Key_Plus) nombre = "plus"
        else if (k === Qt.Key_Equal) nombre = "equal"
        if (nombre === "")
            return ""
        var sin_mod = (k >= Qt.Key_F1 && k <= Qt.Key_F12) || k === Qt.Key_Print
        if (mods.length === 0 && !sin_mod)
            return "SINMOD:" + nombre
        return mods.concat([nombre]).join(" + ")
    }

    function ejecutarAccion(id) {
        if (id === "ayuda") {
            raiz.abrirAyuda()
        } else if (id === "dnd") {
            accion.exec(["@HOME@/.local/bin/hypr-dnd", "--toggle"])
            refrescoAccion.restart()
        } else if (id === "idle") {
            accion.exec(["@HOME@/.local/bin/hypr-idle", "toggle"])
            refrescoAccion.restart()
        } else if (id === "rec") {
            accion.exec(["@HOME@/.local/bin/hypr-record", "pantalla"])
            refrescoAccion.restart()
        } else if (id === "region") {
            raiz.cerrar()
            raiz.lanzar(["@HOME@/.local/bin/hypr-record", "region"])
        } else if (id === "lock") {
            raiz.cerrar()
            raiz.lanzar(["loginctl", "lock-session"])
        } else if (id === "overview") {
            raiz.cerrar()
            raiz.lanzar(["@HOME@/.local/bin/hypr-overview", "open"])
        } else if (id === "wallpaper") {
            raiz.cerrar()
            raiz.lanzar(["@HOME@/.local/bin/hypr-wallpaper"])
        } else if (id === "session") {
            raiz.cerrar()
            raiz.lanzar(["@HOME@/.local/bin/hypr-session-menu"])
        } else if (id === "reload_hypr") {
            accion.exec(["hyprctl", "reload"])
            refrescoAccion.restart()
        } else if (id === "reload_waybar") {
            accion.exec(["systemctl", "--user", "restart", "waybar"])
        }
    }

    Process {
        id: procDatos
        command: ["@HOME@/.local/bin/hypr-panel-data"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    raiz.aplicarDatos(JSON.parse(this.text))
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procBrillo
        command: ["@HOME@/.local/bin/hypr-brightness", "--status"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(this.text)
                    var m = /(\d+)%/.exec(d.text || "")
                    if (m)
                        brilloSlider.value = parseInt(m[1], 10)
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procAtajosList
        command: ["@HOME@/.local/bin/hypr-atajos", "--list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var lista = JSON.parse(this.text)
                    if (Array.isArray(lista)) {
                        raiz.listaAtajos = lista
                        raiz.aplicarFiltro()
                    }
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procAtajosOp
        command: ["@HOME@/.local/bin/hypr-atajos", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaAtajos(this.text)
        }
    }

    Process {
        id: procAtajosCustom
        command: ["@HOME@/.local/bin/hypr-atajos", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaCustom(this.text)
        }
    }

    Process {
        id: procApps
        command: ["@HOME@/.local/bin/hypr-atajos", "--apps"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarApps(this.text)
        }
    }

    Timer {
        id: focoNombreDialogo
        interval: 80
        repeat: false
        onTriggered: nombreInput.forceActiveFocus()
    }

    Timer {
        id: focoBusquedaDialogo
        interval: 90
        repeat: false
        onTriggered: {
            if (raiz.dialogoNuevo)
                busquedaInput.forceActiveFocus()
        }
    }

    Process { id: accion; running: false }
    Process { id: audioProc; running: false }
    Process { id: brilloProc; running: false }
    Process { id: libre; running: false }

    Timer {
        id: refrescoInicial
        interval: 140
        repeat: false
        onTriggered: raiz.actualizar()
    }

    Timer {
        id: refrescoAccion
        interval: 280
        repeat: false
        onTriggered: raiz.actualizar()
    }

    Timer {
        interval: 1800
        running: raiz.abierto && !raiz.arrastrando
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
            raiz.hora = String(d.getHours()).padStart(2, "0") + ":" + String(d.getMinutes()).padStart(2, "0")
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
            if (raiz.capturandoId !== "") {
                if (event.key === Qt.Key_Escape && (event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier | Qt.ShiftModifier)) === 0) {
                    raiz.capturandoId = ""
                    raiz.mensajeAtajos = "Captura cancelada"
                    if (raiz.dialogoNuevo)
                        focoNombreDialogo.restart()
                    event.accepted = true
                    return
                }
                var combo = raiz.teclaHyprland(event)
                if (combo === "") {
                    event.accepted = true
                    return
                }
                if (combo.indexOf("SINMOD:") === 0) {
                    var aviso = "Añade un modificador (SUPER, CTRL, ALT o SHIFT); sin modificador solo F1-F12 y PRINT."
                    raiz.mensajeAtajos = aviso
                    if (raiz.capturandoId === "__nuevo__")
                        raiz.errorNuevo = aviso
                    event.accepted = true
                    return
                }
                var aid = raiz.capturandoId
                raiz.capturandoId = ""
                if (aid === "__nuevo__") {
                    raiz.nuevaTecla = combo
                    raiz.mensajeAtajos = "Tecla seleccionada: " + combo
                    raiz.errorNuevo = ""
                    focoNombreDialogo.restart()
                    event.accepted = true
                    return
                }
                raiz.mensajeAtajos = "Guardando " + combo + "…"
                raiz.guardarAtajo(aid, combo)
                event.accepted = true
                return
            }
            if (event.key === Qt.Key_Escape) {
                if (raiz.dialogoNuevo)
                    raiz.cerrarDialogoNuevo()
                else if (raiz.vista === "atajos")
                    raiz.volverPrincipal()
                else
                    raiz.cerrar()
                event.accepted = true
            }
        }
    }

    ShortcutInhibitor {
        window: raiz
        enabled: raiz.vista === "atajos" && (raiz.capturandoId !== "" || raiz.dialogoNuevo)
    }

    IpcHandler {
        target: "panel"

        function toggle(): void { raiz.alternar() }
        function open(): void { raiz.abrir() }
        function close(): void { raiz.cerrar() }
        function reload(): void { raiz.actualizar() }
        function ejecutar(id: string): void { raiz.ejecutarAccion(id) }
        function openAtajos(): void { raiz.abrirAtajos() }
        function closeAtajos(): void { raiz.volverPrincipal() }
        function startCapture(id: string): void { raiz.iniciarCaptura(id) }
        function setShortcut(id: string, tecla: string): void { raiz.guardarAtajo(id, tecla) }
        function resetShortcut(id: string): void { raiz.restablecerAtajo(id) }
        function resetAllShortcuts(): void { raiz.restablecerTodo() }
        function openNewShortcutDialog(): void { raiz.abrirDialogoNuevo() }
        function closeNewShortcutDialog(): void { raiz.cerrarDialogoNuevo() }
        function selectAppById(appId: string): void { raiz.seleccionarAppPorId(appId) }
        function addCustomShortcut(etiqueta: string, comando: string, tecla: string): void { raiz.addCustomShortcut(etiqueta, comando, tecla) }
        function addAppShortcut(etiqueta: string, appId: string, tecla: string): void { raiz.addAppShortcut(etiqueta, appId, tecla) }
        function deleteCustomShortcut(id: string): void { raiz.borrarAtajoCustom(id) }
        function isOpen(): bool { return raiz.abierto }
    }

    // Fondo atenuado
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
        width: Math.min(1180, parent.width - 96)
        height: Math.min(840, parent.height - 84)
        radius: 22
        color: Paleta.surface
        border.width: 1
        border.color: Paleta.borde
        z: 1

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
            anchors.margins: 28
            spacing: 14

            // ---------- Cabecera ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: 18

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: raiz.vista === "atajos" ? "ATAJOS DE TECLADO" : "PANEL DE CONTROL"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 28
                        font.bold: true
                        font.letterSpacing: 2
                    }
                    Text {
                        text: raiz.vista === "atajos"
                              ? "Personaliza las combinaciones · se aplican al instante"
                              : "Hyprland  ·  " + (raiz.gpuData.name || "GPU") + "  ·  " + (raiz.monData.mode || "—")
                        color: Paleta.onSurfaceVariant
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }
                }

                Item { Layout.fillWidth: true }

                RowLayout {
                    spacing: 6
                    Rectangle { width: 14; height: 14; radius: 7; color: Paleta.primary }
                    Rectangle { width: 14; height: 14; radius: 7; color: Paleta.secondary }
                    Rectangle { width: 14; height: 14; radius: 7; color: Paleta.tertiary }
                    Rectangle { width: 14; height: 14; radius: 7; color: Paleta.error }
                }

                Rectangle {
                    width: 100
                    height: 34
                    radius: 10
                    color: areaAtajos.containsMouse ? Paleta.panelAlto : Paleta.panel
                    border.width: 1
                    border.color: (areaAtajos.containsMouse || raiz.vista === "atajos") ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: raiz.vista === "atajos" ? "← Volver" : "󰌌  Atajos"
                        color: raiz.vista === "atajos" ? Paleta.primary : Paleta.onSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        id: areaAtajos
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (raiz.vista === "atajos")
                                raiz.volverPrincipal()
                            else
                                raiz.abrirAtajos()
                        }
                    }
                }

                Rectangle {
                    width: 94
                    height: 34
                    radius: 10
                    color: areaAyuda.containsMouse ? Paleta.panelAlto : Paleta.panel
                    border.width: 1
                    border.color: areaAyuda.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "󰋖  Ayuda"
                        color: Paleta.onSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true
                    }
                    MouseArea {
                        id: areaAyuda
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.abrirAyuda()
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: raiz.hora
                        color: Paleta.onSurface
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 28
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
                Layout.fillWidth: true
                height: 1
                color: Paleta.borde
            }

            // ---------- Contenido principal ----------
            RowLayout {
                visible: raiz.vista === "principal"
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 26

                // ===== Columna izquierda: audio =====
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.preferredWidth: 620
                    spacing: 12

                    Text {
                        text: "AUDIO"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    // Salida maestra
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 74
                        radius: 14
                        color: Paleta.panel
                        border.width: 1
                        border.color: Paleta.outlineVariant

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            Rectangle {
                                width: 38
                                height: 38
                                radius: 11
                                color: areaMasterMute.containsMouse ? Paleta.panelAlto : "transparent"
                                border.width: 1
                                border.color: raiz.sinkData.mute ? Paleta.secondary : Paleta.outlineVariant
                                Text {
                                    anchors.centerIn: parent
                                    text: raiz.sinkData.mute ? "󰝟" : "󰕾"
                                    color: raiz.sinkData.mute ? Paleta.secondary : Paleta.tertiary
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 17
                                }
                                MouseArea {
                                    id: areaMasterMute
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.alternarMuteMaster()
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    Text {
                                        text: raiz.sinkData.desc
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 12
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: Math.round(masterSlider.value) + "%"
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                }

                                Deslizador {
                                    id: masterSlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 150
                                    value: 40
                                    onPressedChanged: {
                                        if (pressed) {
                                            raiz.arrastrando = true
                                        } else {
                                            raiz.arrastrando = false
                                            raiz.fijarVolMaster(value)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Micrófono
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: raiz.sourcesData.length > 0 ? 88 : 40
                        radius: 14
                        color: Paleta.panel
                        border.width: 1
                        border.color: Paleta.outlineVariant

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10
                            visible: raiz.sourcesData.length > 0

                            Rectangle {
                                width: 38
                                height: 38
                                radius: 11
                                color: areaMicMute.containsMouse ? Paleta.panelAlto : "transparent"
                                border.width: 1
                                border.color: raiz.micInfo.mute ? Paleta.secondary : Paleta.outlineVariant
                                Text {
                                    anchors.centerIn: parent
                                    text: raiz.micInfo.mute ? "󰍭" : "󰍬"
                                    color: raiz.micInfo.mute ? Paleta.secondary : Paleta.tertiary
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 16
                                }
                                MouseArea {
                                    id: areaMicMute
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.alternarMuteMic()
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: raiz.micInfo.desc
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 12
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                    Text {
                                        text: Math.round(micSlider.value) + "%"
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 12
                                        font.bold: true
                                    }
                                }
                                Deslizador {
                                    id: micSlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 100
                                    value: 0
                                    onPressedChanged: {
                                        if (pressed) {
                                            raiz.arrastrando = true
                                        } else {
                                            raiz.arrastrando = false
                                            raiz.fijarVolMic(value)
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.left: parent.left
                            anchors.leftMargin: 14
                            visible: raiz.sourcesData.length === 0
                            text: "󰍭  Sin micrófono conectado"
                            color: Paleta.onSurfaceVariant
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }
                    }

                    // Aplicaciones con audio
                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            text: "APLICACIONES"
                            color: Paleta.primary
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 13
                            font.bold: true
                            font.letterSpacing: 1.5
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: raiz.streamsData.length + " con audio"
                            color: Paleta.onSurfaceVariant
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                        }
                    }

                    ListView {
                        id: listaApps
                        Layout.fillWidth: true
                        Layout.preferredHeight: raiz.streamsData.length > 0 ? Math.min(214, Math.max(58, contentHeight)) : 0
                        clip: true
                        spacing: 8
                        model: raiz.streamsData
                        boundsBehavior: Flickable.StopAtBounds

                        delegate: Rectangle {
                            id: filaApp
                            property var fila: modelData
                            width: listaApps.width
                            height: 58
                            radius: 12
                            color: Paleta.panel
                            border.width: 1
                            border.color: Paleta.outlineVariant

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 8

                                ColumnLayout {
                                    Layout.preferredWidth: 150
                                    spacing: 0
                                    Text {
                                        text: filaApp.fila.app
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 12
                                        font.bold: true
                                        width: 150
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: filaApp.fila.media ? filaApp.fila.media : "Audio"
                                        color: Paleta.onSurfaceVariant
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                        width: 150
                                        elide: Text.ElideRight
                                    }
                                }

                                Deslizador {
                                    id: streamSlider
                                    Layout.fillWidth: true
                                    from: 0
                                    to: 150
                                    value: filaApp.fila.vol
                                    onPressedChanged: {
                                        if (pressed) {
                                            raiz.arrastrando = true
                                        } else {
                                            raiz.arrastrando = false
                                            raiz.fijarVolStream(filaApp.fila.index, value)
                                        }
                                    }
                                }

                                Text {
                                    text: Math.round(streamSlider.value) + "%"
                                    color: Paleta.onSurface
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    Layout.preferredWidth: 40
                                    horizontalAlignment: Text.AlignRight
                                }

                                Rectangle {
                                    width: 32
                                    height: 32
                                    radius: 9
                                    color: areaStreamMute.containsMouse ? Paleta.panelAlto : "transparent"
                                    border.width: 1
                                    border.color: filaApp.fila.mute ? Paleta.secondary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: filaApp.fila.mute ? "󰝟" : "󰕾"
                                        color: filaApp.fila.mute ? Paleta.secondary : Paleta.tertiary
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 14
                                    }
                                    MouseArea {
                                        id: areaStreamMute
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.alternarMuteStream(filaApp.fila.index)
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        visible: raiz.streamsData.length === 0
                        Layout.fillWidth: true
                        Layout.preferredHeight: 40
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Sin aplicaciones reproduciendo audio"
                        color: Paleta.onSurfaceVariant
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                    }

                    Item { Layout.fillHeight: true }

                    // Atajos de referencia
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 182
                        radius: 14
                        color: Paleta.panel
                        border.width: 1
                        border.color: Paleta.outlineVariant

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6
                            Text {
                                text: "ATAJOS"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                                font.letterSpacing: 1.5
                            }
                            Text {
                                text: "F1 / SUPER+F1   Ayuda y atajos\nSUPER+Tab       Overview de ventanas\nSUPER+ALT+D     Panel de control\nSUPER+ALT+W     Selector de fondo\nSUPER+ALT+V     Mezclador de audio\nSUPER+CTRL+F    Pantalla completa\nSUPER+L         Bloquear pantalla"
                                color: Paleta.onSurfaceVariant
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                                lineHeight: 1.3
                            }
                        }
                    }
                }

                // ===== Columna derecha: pantalla, acciones, sistema =====
                ColumnLayout {
                    Layout.preferredWidth: 430
                    Layout.fillHeight: true
                    spacing: 12

                    Text {
                        text: "PANTALLA"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 92
                        radius: 14
                        color: Paleta.panel
                        border.width: 1
                        border.color: Paleta.outlineVariant

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                Text {
                                    text: "󰃟"
                                    color: Paleta.secondary
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 16
                                }
                                Deslizador {
                                    id: brilloSlider
                                    Layout.fillWidth: true
                                    from: 5
                                    to: 100
                                    value: 60
                                    onPressedChanged: {
                                        if (pressed) {
                                            raiz.arrastrando = true
                                        } else {
                                            raiz.arrastrando = false
                                            raiz.fijarBrillo(value)
                                        }
                                    }
                                }
                                Text {
                                    text: Math.round(brilloSlider.value) + "%"
                                    color: Paleta.onSurface
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                    font.bold: true
                                    Layout.preferredWidth: 40
                                    horizontalAlignment: Text.AlignRight
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: (raiz.monData.name || "HDMI-A-1") + "  ·  " + (raiz.monData.mode || "—")
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                                Text {
                                    text: "DDC/CI"
                                    color: Paleta.onSurfaceVariant
                                    opacity: 0.7
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 9
                                }
                            }
                        }
                    }

                    Text {
                        text: "ACCIONES"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    GridLayout {
                        id: gridAcciones
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        Repeater {
                            model: raiz.acciones
                            delegate: Rectangle {
                                id: botonAccion
                                property bool encima: areaAccion.containsMouse
                                property bool activo: ((modelData.id === "dnd" && raiz.dndActivo)
                                                       || (modelData.id === "idle" && raiz.idleActivo)
                                                       || (modelData.id === "rec" && raiz.grabando))
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                radius: 12
                                color: botonAccion.activo ? Paleta.acentoSuave : (botonAccion.encima ? Paleta.panelAlto : Paleta.panel)
                                border.width: 1
                                border.color: botonAccion.activo ? Paleta.primary : (botonAccion.encima ? Paleta.primary : Paleta.outlineVariant)

                                Text {
                                    anchors.centerIn: parent
                                    width: parent.width - 12
                                    horizontalAlignment: Text.AlignHCenter
                                    elide: Text.ElideRight
                                    text: (modelData.id === "rec" && raiz.grabando) ? "󰑊  Detener grabación" : modelData.texto
                                    color: botonAccion.activo ? Paleta.primary : Paleta.onSurface
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                    font.bold: true
                                }

                                MouseArea {
                                    id: areaAccion
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.ejecutarAccion(modelData.id)
                                }
                            }
                        }
                    }

                    Text {
                        text: "SISTEMA"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 13
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        Repeater {
                            model: raiz.sistemaTarjetas
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 58
                                radius: 12
                                color: Paleta.panel
                                border.width: 1
                                border.color: Paleta.outlineVariant

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 9
                                    spacing: 8

                                    Text {
                                        text: modelData.icon
                                        color: Paleta.primary
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 17
                                        Layout.alignment: Qt.AlignVCenter
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 0

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            Text {
                                                text: modelData.titulo
                                                color: Paleta.onSurfaceVariant
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 9
                                                font.bold: true
                                            }
                                            Item { Layout.fillWidth: true }
                                            Text {
                                                text: modelData.valor
                                                color: Paleta.onSurface
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            text: modelData.detalle
                                            color: Paleta.onSurfaceVariant
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 9
                                            width: parent.width
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            // ---------- Vista de atajos de teclado ----------
            Rectangle {
                visible: raiz.vista === "atajos"
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 16
                color: Paleta.panel
                border.width: 1
                border.color: Paleta.outlineVariant

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            text: "Pulsa «Cambiar» para modificar un atajo o «+ Nuevo atajo» para crear uno eligiendo una aplicación de la lista, sin comandos. Esc cancela la captura; desde la lista, Esc vuelve al panel. Los atajos se aplican al instante."
                            color: Paleta.onSurfaceVariant
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 11
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            width: 122
                            height: 32
                            radius: 9
                            color: areaNuevoAtajo.containsMouse ? Paleta.acentoSuave : "transparent"
                            border.width: 1
                            border.color: areaNuevoAtajo.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "+ Nuevo atajo"
                                color: areaNuevoAtajo.containsMouse ? Paleta.primary : Paleta.onSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                id: areaNuevoAtajo
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.abrirDialogoNuevo()
                            }
                        }

                        Rectangle {
                            width: 180
                            height: 32
                            radius: 9
                            color: areaResetAll.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaResetAll.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Restablecer predefinidos"
                                color: Paleta.onSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                font.bold: true
                            }
                            MouseArea {
                                id: areaResetAll
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.restablecerTodo()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: raiz.mensajeAtajos !== ""
                        text: raiz.mensajeAtajos
                        color: raiz.mensajeAtajos.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 11
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Flow {
                        Layout.fillWidth: true
                        Layout.preferredHeight: implicitHeight
                        spacing: 6

                        Repeater {
                            model: raiz.gruposFiltro
                            delegate: Rectangle {
                                property bool seleccionado: raiz.filtroAtajos === modelData
                                width: textoFiltro.implicitWidth + 18
                                height: 26
                                radius: 8
                                color: seleccionado ? Paleta.acentoSuave : (areaFiltro.containsMouse ? Paleta.panelAlto : "transparent")
                                border.width: 1
                                border.color: seleccionado ? Paleta.primary : (areaFiltro.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                Text {
                                    id: textoFiltro
                                    anchors.centerIn: parent
                                    text: modelData
                                    color: seleccionado ? Paleta.primary : Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                MouseArea {
                                    id: areaFiltro
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.fijarFiltro(modelData)
                                }
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        Flickable {
                            id: flickAtajos
                            anchors.fill: parent
                            anchors.rightMargin: 14
                            contentWidth: width
                            contentHeight: gridAtajos.height + 8
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            flickableDirection: Flickable.VerticalFlick

                            GridLayout {
                                id: gridAtajos
                                width: flickAtajos.width
                                height: implicitHeight
                                columns: 2
                                columnSpacing: 12
                                rowSpacing: 8

                                Repeater {
                                    model: raiz.atajosVisibles
                                    delegate: Rectangle {
                                        id: filaAtajo
                                        property var atajo: modelData
                                        property bool capturando: raiz.capturandoId === atajo.id
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 48
                                        radius: 11
                                        color: Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: capturando ? Paleta.primary : (atajo.personalizado ? Paleta.borde : Paleta.outlineVariant)

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 8

                                            Item {
                                                visible: filaAtajo.atajo.custom
                                                Layout.preferredWidth: 24
                                                Layout.preferredHeight: 24

                                                Rectangle {
                                                    anchors.fill: parent
                                                    radius: 6
                                                    color: Paleta.panel
                                                    visible: imgAtajo.status !== Image.Ready
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "＋"
                                                        color: Paleta.primary
                                                        font.family: "JetBrainsMono Nerd Font"
                                                        font.pixelSize: 12
                                                        font.bold: true
                                                    }
                                                }

                                                Image {
                                                    id: imgAtajo
                                                    anchors.fill: parent
                                                    anchors.margins: 1
                                                    source: raiz.iconoApp(filaAtajo.atajo.icono)
                                                    sourceSize.width: 22
                                                    sourceSize.height: 22
                                                    fillMode: Image.PreserveAspectFit
                                                    asynchronous: true
                                                    smooth: true
                                                    visible: status === Image.Ready
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 0

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: filaAtajo.atajo.etiqueta
                                                    color: Paleta.onSurface
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 11
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    text: filaAtajo.atajo.grupo + (filaAtajo.atajo.custom
                                                          ? " · aplicación"
                                                          : (filaAtajo.atajo.personalizado ? " · personalizado" : ""))
                                                    color: (filaAtajo.atajo.personalizado || filaAtajo.atajo.custom) ? Paleta.primary : Paleta.onSurfaceVariant
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 9
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 172
                                                Layout.preferredHeight: 28
                                                radius: 8
                                                color: filaAtajo.capturando ? Paleta.acentoSuave : Paleta.panel
                                                border.width: 1
                                                border.color: filaAtajo.capturando ? Paleta.primary : Paleta.outlineVariant

                                                Text {
                                                    anchors.centerIn: parent
                                                    width: parent.width - 10
                                                    horizontalAlignment: Text.AlignHCenter
                                                    elide: Text.ElideRight
                                                    text: filaAtajo.capturando ? "Pulsa teclas…" : filaAtajo.atajo.tecla
                                                    color: filaAtajo.capturando ? Paleta.primary : Paleta.onSurface
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 68
                                                Layout.preferredHeight: 28
                                                radius: 8
                                                color: areaCambiar.containsMouse ? Paleta.panelAlto : "transparent"
                                                border.width: 1
                                                border.color: areaCambiar.containsMouse ? Paleta.primary : Paleta.outlineVariant

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "Cambiar"
                                                    color: Paleta.onSurface
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                }

                                                MouseArea {
                                                    id: areaCambiar
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.iniciarCaptura(filaAtajo.atajo.id)
                                                }
                                            }

                                            Rectangle {
                                                visible: filaAtajo.atajo.personalizado || filaAtajo.atajo.custom
                                                Layout.preferredWidth: 56
                                                Layout.preferredHeight: 28
                                                radius: 8
                                                color: areaRestablecer.containsMouse ? Paleta.panelAlto : "transparent"
                                                border.width: 1
                                                border.color: areaRestablecer.containsMouse
                                                              ? (filaAtajo.atajo.custom ? Paleta.error : Paleta.primary)
                                                              : Paleta.outlineVariant

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: filaAtajo.atajo.custom ? "Borrar" : "Reset"
                                                    color: areaRestablecer.containsMouse && filaAtajo.atajo.custom ? Paleta.error : Paleta.onSurface
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                }

                                                MouseArea {
                                                    id: areaRestablecer
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: {
                                                        if (filaAtajo.atajo.custom)
                                                            raiz.borrarAtajoCustom(filaAtajo.atajo.id)
                                                        else
                                                            raiz.restablecerAtajo(filaAtajo.atajo.id)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Text {
                            anchors.centerIn: parent
                            z: 2
                            visible: raiz.atajosVisibles.length === 0
                            text: raiz.filtroAtajos === "Personalizados"
                                  ? "No hay atajos personalizados. Pulsa «+ Nuevo atajo» para crear uno."
                                  : "No hay atajos en este grupo"
                            color: Paleta.onSurfaceVariant
                            font.family: "JetBrainsMono Nerd Font"
                            font.pixelSize: 12
                        }

                        Rectangle {
                            visible: flickAtajos.contentHeight > flickAtajos.height + 2
                            anchors {
                                top: parent.top
                                bottom: parent.bottom
                                right: parent.right
                            }
                            width: 6
                            radius: 3
                            color: Paleta.outlineVariant
                            opacity: 0.35

                            Rectangle {
                                width: parent.width
                                radius: 3
                                color: Paleta.primary
                                opacity: 0.9
                                height: Math.max(36, parent.height * flickAtajos.visibleArea.heightRatio)
                                y: Math.max(0, Math.min(parent.height - height, flickAtajos.visibleArea.yPosition * flickAtajos.height))
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: (mouse) => {
                                    var maxY = flickAtajos.contentHeight - flickAtajos.height
                                    if (maxY > 0)
                                        flickAtajos.contentY = Math.max(0, Math.min(maxY, (mouse.y / parent.height) * maxY))
                                }
                            }
                        }
                    }
                }
            }

            // ---------- Pie ----------
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: raiz.vista === "atajos"
                          ? "Atajos guardados en ~/.config/hypr/atajos_usuario.lua y atajos_custom.lua · Esc vuelve al panel · clic en el fondo cierra"
                          : "Clic en el fondo o Esc para cerrar  ·  SUPER+ALT+D abre/cierra el panel"
                    color: Paleta.onSurfaceVariant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "matugen  ·  Quickshell"
                    color: Paleta.onSurfaceVariant
                    opacity: 0.7
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
            }
        }

        // ---------- Diálogo: nuevo atajo gráfico (aplicaciones instaladas) ----------
        Rectangle {
            id: dialogoNuevoAtajo
            visible: raiz.dialogoNuevo
            anchors.fill: parent
            radius: 22
            color: "#c0000000"
            z: 50

            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            Rectangle {
                id: tarjetaNuevoAtajo
                anchors.centerIn: parent
                width: Math.min(940, parent.width - 60)
                height: Math.min(660, parent.height - 50)
                radius: 18
                color: Paleta.surfaceContainer
                border.width: 1
                border.color: Paleta.borde

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Text {
                                text: "NUEVO ATAJO"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 16
                                font.bold: true
                                font.letterSpacing: 1.5
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "Elige una aplicación de la lista, asígnale una combinación de teclas y pulsa «Crear atajo». No hace falta saber comandos."
                                color: Paleta.onSurfaceVariant
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                            }
                        }

                        Rectangle {
                            width: 78
                            height: 28
                            radius: 8
                            color: areaCerrarDialogo.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaCerrarDialogo.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Cancelar"
                                color: Paleta.onSurface
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 10
                                font.bold: true
                            }
                            MouseArea {
                                id: areaCerrarDialogo
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cerrarDialogoNuevo()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        spacing: 14

                        // ----- Columna izquierda: buscador y aplicaciones instaladas -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            spacing: 8

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 40
                                radius: 10
                                color: Paleta.panel
                                border.width: 1
                                border.color: busquedaInput.activeFocus ? Paleta.primary : Paleta.outlineVariant

                                Text {
                                    id: iconoBusqueda
                                    anchors.left: parent.left
                                    anchors.leftMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: "󰍉"
                                    color: Paleta.primary
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 15
                                }

                                Text {
                                    anchors.left: iconoBusqueda.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: busquedaInput.text.length === 0
                                    text: "Buscar aplicación…"
                                    color: Paleta.onSurfaceVariant
                                    opacity: 0.7
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                }

                                TextInput {
                                    id: busquedaInput
                                    anchors.left: iconoBusqueda.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    verticalAlignment: TextInput.AlignVCenter
                                    color: Paleta.onSurface
                                    selectionColor: Paleta.primary
                                    selectedTextColor: Paleta.surface
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 12
                                    text: raiz.busquedaApp
                                    onTextChanged: {
                                        if (raiz.busquedaApp !== text)
                                            raiz.busquedaApp = text
                                        raiz.aplicarFiltroApps()
                                    }
                                    Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    text: raiz.cargandoApps
                                          ? "Cargando aplicaciones instaladas…"
                                          : raiz.busquedaApp.trim() !== ""
                                            ? raiz.appsFiltradas.length + " coincidencias"
                                            : raiz.appsInstaladas.length + " aplicaciones instaladas"
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    elide: Text.ElideRight
                                }

                                Rectangle {
                                    visible: raiz.busquedaApp !== ""
                                    width: 62
                                    height: 24
                                    radius: 7
                                    color: areaLimpiarBusqueda.containsMouse ? Paleta.panelAlto : "transparent"
                                    border.width: 1
                                    border.color: areaLimpiarBusqueda.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "Limpiar"
                                        color: Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaLimpiarBusqueda
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.busquedaApp = ""
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                clip: true

                                Flickable {
                                    id: flickApps
                                    anchors.fill: parent
                                    anchors.rightMargin: 10
                                    contentWidth: width
                                    contentHeight: columnaApps.height + 4
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds
                                    flickableDirection: Flickable.VerticalFlick

                                    Flow {
                                        id: columnaApps
                                        width: flickApps.width
                                        spacing: 8

                                        Repeater {
                                            model: raiz.appsFiltradas
                                            delegate: Rectangle {
                                                id: tarjetaApp
                                                property var app: modelData
                                                property bool seleccionada: raiz.nuevoAppId === app.id && !raiz.modoComandoAvanzado
                                                width: Math.max(200, (columnaApps.width - columnaApps.spacing) / 2)
                                                height: 56
                                                radius: 10
                                                color: seleccionada
                                                       ? Paleta.acentoSuave
                                                       : (areaApp.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer)
                                                border.width: 1
                                                border.color: seleccionada
                                                             ? Paleta.primary
                                                             : (areaApp.containsMouse ? Paleta.borde : Paleta.outlineVariant)

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 10
                                                    anchors.rightMargin: 10
                                                    spacing: 10

                                                    Item {
                                                        Layout.preferredWidth: 34
                                                        Layout.preferredHeight: 34

                                                        Rectangle {
                                                            anchors.fill: parent
                                                            radius: 9
                                                            color: Paleta.panel
                                                            visible: imgApp.status !== Image.Ready
                                                            Text {
                                                                anchors.centerIn: parent
                                                                text: (tarjetaApp.app.nombre || "?").charAt(0).toUpperCase()
                                                                color: Paleta.primary
                                                                font.family: "JetBrainsMono Nerd Font"
                                                                font.pixelSize: 14
                                                                font.bold: true
                                                            }
                                                        }

                                                        Image {
                                                            id: imgApp
                                                            anchors.fill: parent
                                                            anchors.margins: 3
                                                            source: raiz.iconoApp(tarjetaApp.app.iconoRuta || tarjetaApp.app.icono)
                                                            sourceSize.width: 32
                                                            sourceSize.height: 32
                                                            fillMode: Image.PreserveAspectFit
                                                            asynchronous: true
                                                            smooth: true
                                                            visible: status === Image.Ready
                                                        }
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: 0

                                                        Text {
                                                            Layout.fillWidth: true
                                                            text: tarjetaApp.app.nombre
                                                            color: Paleta.onSurface
                                                            font.family: "JetBrainsMono Nerd Font"
                                                            font.pixelSize: 11
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            visible: (tarjetaApp.app.comentario || "") !== ""
                                                            text: tarjetaApp.app.comentario || ""
                                                            color: Paleta.onSurfaceVariant
                                                            font.family: "JetBrainsMono Nerd Font"
                                                            font.pixelSize: 9
                                                            elide: Text.ElideRight
                                                        }
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaApp
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.seleccionarApp(tarjetaApp.app)
                                                }
                                            }
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    z: 2
                                    width: parent.width - 30
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    visible: raiz.cargandoApps || raiz.appsFiltradas.length === 0
                                    text: raiz.cargandoApps
                                          ? "Cargando aplicaciones…"
                                          : "No hay aplicaciones que coincidan con «" + raiz.busquedaApp.trim() + "»"
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                }

                                Rectangle {
                                    visible: flickApps.contentHeight > flickApps.height + 2
                                    anchors {
                                        top: parent.top
                                        bottom: parent.bottom
                                        right: parent.right
                                    }
                                    width: 6
                                    radius: 3
                                    color: Paleta.outlineVariant
                                    opacity: 0.35
                                    z: 6

                                    Rectangle {
                                        width: parent.width
                                        radius: 3
                                        color: Paleta.primary
                                        opacity: 0.9
                                        height: Math.max(36, parent.height * flickApps.visibleArea.heightRatio)
                                        y: Math.max(0, Math.min(parent.height - height, flickApps.visibleArea.yPosition * flickApps.height))
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: (mouse) => {
                                            var maxY = flickApps.contentHeight - flickApps.height
                                            if (maxY > 0)
                                                flickApps.contentY = Math.max(0, Math.min(maxY, (mouse.y / parent.height) * maxY))
                                        }
                                    }
                                }
                            }
                        }

                        // ----- Columna derecha: resumen, tecla y guardar -----
                        Rectangle {
                            Layout.preferredWidth: 310
                            Layout.fillHeight: true
                            radius: 12
                            color: Paleta.panel
                            border.width: 1
                            border.color: Paleta.outlineVariant

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 9

                                Text {
                                    text: "ATAJO"
                                    color: Paleta.primary
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 11
                                    font.bold: true
                                    font.letterSpacing: 1.5
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 74
                                    radius: 11
                                    color: Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: (raiz.nuevoAppId !== "" && !raiz.modoComandoAvanzado)
                                                  ? Paleta.primary
                                                  : Paleta.outlineVariant

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 11
                                        spacing: 10

                                        Item {
                                            Layout.preferredWidth: 44
                                            Layout.preferredHeight: 44

                                            Rectangle {
                                                anchors.fill: parent
                                                radius: 11
                                                color: Paleta.panel
                                                visible: imgSeleccion.status !== Image.Ready
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado ? "✓" : "＋"
                                                    color: Paleta.primary
                                                    font.family: "JetBrainsMono Nerd Font"
                                                    font.pixelSize: 18
                                                    font.bold: true
                                                }
                                            }

                                            Image {
                                                id: imgSeleccion
                                                anchors.fill: parent
                                                anchors.margins: 4
                                                source: raiz.iconoApp(raiz.nuevoIcono)
                                                sourceSize.width: 42
                                                sourceSize.height: 42
                                                fillMode: Image.PreserveAspectFit
                                                asynchronous: true
                                                smooth: true
                                                visible: status === Image.Ready
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1

                                            Text {
                                                Layout.fillWidth: true
                                                text: raiz.modoComandoAvanzado
                                                      ? (raiz.nuevaEtiqueta || "Comando manual")
                                                      : (raiz.nuevoAppId !== "" ? (raiz.nuevaEtiqueta || "Aplicación") : "Ninguna aplicación")
                                                color: (raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado)
                                                       ? Paleta.onSurface
                                                       : Paleta.onSurfaceVariant
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 12
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                text: raiz.modoComandoAvanzado
                                                      ? "Modo avanzado"
                                                      : (raiz.nuevoAppId !== "" ? "Aplicación seleccionada" : "Elige una aplicación de la lista")
                                                color: raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado
                                                       ? Paleta.primary
                                                       : Paleta.onSurfaceVariant
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 9
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: "Nombre del atajo"
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    radius: 9
                                    color: Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: nombreInput.activeFocus ? Paleta.primary : Paleta.outlineVariant
                                    TextInput {
                                        id: nombreInput
                                        anchors.fill: parent
                                        anchors.margins: 9
                                        verticalAlignment: TextInput.AlignVCenter
                                        color: Paleta.onSurface
                                        selectionColor: Paleta.primary
                                        selectedTextColor: Paleta.surface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 11
                                        text: raiz.nuevaEtiqueta
                                        onTextChanged: if (raiz.nuevaEtiqueta !== text) raiz.nuevaEtiqueta = text
                                        Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                    }
                                }

                                Text {
                                    visible: raiz.modoComandoAvanzado
                                    text: "Comando manual"
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                Rectangle {
                                    visible: raiz.modoComandoAvanzado
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    radius: 9
                                    color: Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: comandoInput.activeFocus ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.fill: parent
                                        anchors.margins: 9
                                        verticalAlignment: Text.AlignVCenter
                                        visible: comandoInput.text.length === 0
                                        text: "p. ej. brave, kitty -e htop"
                                        color: Paleta.onSurfaceVariant
                                        opacity: 0.65
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 10
                                    }
                                    TextInput {
                                        id: comandoInput
                                        anchors.fill: parent
                                        anchors.margins: 9
                                        verticalAlignment: TextInput.AlignVCenter
                                        color: Paleta.onSurface
                                        selectionColor: Paleta.primary
                                        selectedTextColor: Paleta.surface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 11
                                        text: raiz.nuevoComando
                                        onTextChanged: if (raiz.nuevoComando !== text) raiz.nuevoComando = text
                                        Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                    }
                                }

                                Text {
                                    text: "Combinación de teclas"
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 50
                                    radius: 10
                                    color: raiz.capturandoId === "__nuevo__" ? Paleta.acentoSuave : Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: raiz.capturandoId === "__nuevo__" ? Paleta.primary : Paleta.outlineVariant

                                    Text {
                                        anchors.centerIn: parent
                                        width: parent.width - 16
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        text: raiz.capturandoId === "__nuevo__"
                                              ? "Pulsa tu combinación…"
                                              : (raiz.nuevaTecla !== "" ? raiz.nuevaTecla : "Sin asignar")
                                        color: raiz.capturandoId === "__nuevo__"
                                               ? Paleta.primary
                                               : (raiz.nuevaTecla !== "" ? Paleta.onSurface : Paleta.onSurfaceVariant)
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: (raiz.nuevaTecla !== "" && raiz.capturandoId !== "__nuevo__") ? 13 : 11
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    radius: 9
                                    color: areaCapturarNueva.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                                    border.width: 1
                                    border.color: (areaCapturarNueva.containsMouse || raiz.capturandoId === "__nuevo__")
                                                  ? Paleta.primary
                                                  : Paleta.outlineVariant

                                    Text {
                                        anchors.centerIn: parent
                                        text: raiz.capturandoId === "__nuevo__" ? "Escuchando teclas… (Esc cancela)" : "󰌌  Capturar tecla"
                                        color: raiz.capturandoId === "__nuevo__" ? Paleta.primary : Paleta.onSurface
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 11
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: areaCapturarNueva
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.capturarTeclaNuevo()
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    text: "Mantén pulsado SUPER, CTRL, ALT o SHIFT mientras eliges la tecla. Esc cancela la captura."
                                    color: Paleta.onSurfaceVariant
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 9
                                    wrapMode: Text.WordWrap
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: raiz.errorNuevo !== ""
                                    text: raiz.errorNuevo
                                    color: Paleta.error
                                    font.family: "JetBrainsMono Nerd Font"
                                    font.pixelSize: 10
                                    font.bold: true
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 26
                                    radius: 8
                                    color: areaAvanzado.containsMouse ? Paleta.panelAlto : "transparent"
                                    border.width: 1
                                    border.color: raiz.modoComandoAvanzado ? Paleta.primary : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        width: parent.width - 10
                                        horizontalAlignment: Text.AlignHCenter
                                        elide: Text.ElideRight
                                        text: raiz.modoComandoAvanzado
                                              ? "← Volver al selector de aplicaciones"
                                              : "¿Necesitas un comando? Modo avanzado"
                                        color: raiz.modoComandoAvanzado ? Paleta.primary : Paleta.onSurfaceVariant
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: 9
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: areaAvanzado
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.alternarComandoAvanzado()
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Item { Layout.fillWidth: true }

                                    Rectangle {
                                        width: 84
                                        height: 34
                                        radius: 9
                                        color: areaCancelarNuevo.containsMouse ? Paleta.panelAlto : "transparent"
                                        border.width: 1
                                        border.color: areaCancelarNuevo.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Cancelar"
                                            color: Paleta.onSurface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 10
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaCancelarNuevo
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.cerrarDialogoNuevo()
                                        }
                                    }

                                    Rectangle {
                                        width: 124
                                        height: 34
                                        radius: 9
                                        color: areaGuardarNuevo.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                                        border.width: 1
                                        border.color: (areaGuardarNuevo.containsMouse || (raiz.nuevaTecla !== "" && (raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado)))
                                                      ? Paleta.primary
                                                      : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Crear atajo"
                                            color: (raiz.nuevaTecla !== "" && (raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado))
                                                   ? Paleta.primary
                                                   : Paleta.onSurface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 10
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaGuardarNuevo
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.guardarNuevoAtajo()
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
}
