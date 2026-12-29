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
    property var gruposFiltro: ["Todos", "Aplicaciones", "Ventanas", "Espacios", "Layout", "Grupos", "Paneles", "Escritorio", "Sistema", "Capturas", "Personalizados"]
    property var ajustesValores: ({})
    property var ajustesDefectos: ({})
    property var ajustesOpciones: ({ layout: [], force_split: [], kb_layout: [], kb_options: [], fuente: [], follow_mouse: [], touchpad_drag_lock: [] })
    property var ajustesSobrescritos: []
    property var ajustesPerfiles: ({ escritorio: [], entrada: [], combinados: [] })
    property var ajustesPerfilActivo: ({ escritorio: "personalizado", entrada: "personalizado", combinado: "personalizado" })
    property var ajustesAuto: ({ escritorio: false, entrada: false })
    property string ajustesSeccion: "general"
    property string barraPosicion: "top"
    property int barraGrosor: 44
    property int barraGrosorMin: 28
    property int barraGrosorMax: 120
    property int barraOpacidad: 86
    property int barraOpacidadMin: 20
    property int barraOpacidadMax: 100
    property var barraOpciones: []
    property string mensajeAjustes: ""
    property bool cargandoAjustes: false
    property bool pantallaApagada: false
    property string temasActual: ""
    property var temasFondos: []
    property var temasPaletas: []
    property string paletaSeleccionada: "auto"
    property var temasEsquemas: []
    property var temasModos: []
    property string temaSeleccionado: ""
    property string esquemaSeleccionado: "scheme-tonal-spot"
    property string modoSeleccionado: "dark"
    property real contrasteSeleccionado: 0.0
    property string mensajeTema: ""
    property bool aplicandoTema: false
    property bool cargandoTemas: false
    property bool importandoTema: false
    property string seleccionImportada: ""
    property bool rotacionActiva: false
    property int rotacionMinutos: 30
    property string rotacionTexto: "30"
    property bool rotacionOcupada: false
    property var rolesPaleta: []
    property var coloresDraft: ({})
    property var coloresGuardados: ({})
    property var coloresActuales: ({})
    property var coloresPersonalizados: ({})
    property string colorSeleccionado: "primary"
    property string hexColor: "#000000"
    property string hexTexto: "#000000"
    property int colorR: 0
    property int colorG: 0
    property int colorB: 0
    property bool cargandoColor: false
    property bool cargandoColores: false
    property bool aplicandoColores: false
    property bool coloresSucios: false
    property string mensajeColores: ""
    property var temasGuardados: []
    property string nombreTemaNuevo: ""
    property string rendimientoFoco: "cpu"
    property var rendimiento: ({})
    readonly property var rendCPU: (rendimiento && rendimiento.cpu) ? rendimiento.cpu : ({})
    readonly property var rendMem: (rendimiento && rendimiento.memory) ? rendimiento.memory : ({})
    readonly property var rendGPU: (rendimiento && rendimiento.gpu) ? rendimiento.gpu : ({})
    property var histCPU: []
    property var histTempCPU: []
    property var histRAM: []
    property var histGPU: []
    property var histTempGPU: []
    property var histVRAM: []
    property int histVersion: 0
    property int histMax: 60
    property var redWifi: ({ disponible: false, habilitado: false, dispositivo: "", conectado: "", redes: [], guardadas: [] })
    property var redBluetooth: ({ disponible: false, encendido: false, nombre: "", dispositivos: [] })
    property var redConexiones: []
    property string mensajeRed: ""
    property bool cargandoRed: false
    property bool redEscaneada: false
    property var notificaciones: []
    property int notifActivas: 0
    property string mensajeNotif: ""
    property bool cargandoNotif: false
    property bool dialogoWifi: false
    property string wifiSsid: ""
    property string wifiPassword: ""
    property string wifiError: ""
    property bool wifiConectando: false
    property string teclaAccionSeleccionada: ""
    property bool dialogoNuevo: false
    property string nuevaEtiqueta: ""
    property string nuevoComando: ""
    property string nuevaTecla: ""
    property string errorNuevo: ""
    property var appsInstaladas: []
    property var elementosFiltrados: []
    property string pestanaNuevo: "aplicaciones"
    property string busquedaApp: ""
    property bool cargandoApps: false
    property string nuevoAppId: ""
    property string nuevoIcono: ""
    property string accionSeleccionadaId: ""
    property string simboloSeleccionado: ""
    property bool modoComandoAvanzado: false
    readonly property string fuenteUI: {
        var v = (ajustesValores && ajustesValores.fuente) ? String(ajustesValores.fuente) : ""
        return v !== "" ? v : "JetBrainsMono Nerd Font"
    }
    readonly property real escalaUI: {
        var v = Number((ajustesValores && ajustesValores.escala_fuente !== undefined) ? ajustesValores.escala_fuente : 1.0)
        return (v >= 0.8 && v <= 1.3) ? v : 1.0
    }

    function fs(n) {
        return Math.max(7, Math.round(Number(n) * raiz.escalaUI))
    }

    Component.onCompleted: raiz.cargarAjustes()

    readonly property var audioData: (datos && datos.audio) ? datos.audio : ({ sink: null, sources: [], streams: [] })
    readonly property var sinkData: (audioData && audioData.sink) ? audioData.sink : ({ vol: 0, mute: false, desc: "Sin salida de audio" })
    readonly property var sinksData: (audioData && audioData.sinks) ? audioData.sinks : []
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

    function abrirRendimiento(foco) {
        raiz.vista = "rendimiento"
        raiz.rendimientoFoco = (foco === "gpu") ? "gpu" : "cpu"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.mensajeAtajos = ""
        raiz.rendimiento = ({})
        raiz.histCPU = []
        raiz.histTempCPU = []
        raiz.histRAM = []
        raiz.histGPU = []
        raiz.histTempGPU = []
        raiz.histVRAM = []
        raiz.histVersion++
        procRendimiento.running = false
        procRendimiento.running = true
        focoEscape.forceActiveFocus()
    }

    function procesarRendimiento(texto) {
        try {
            var d = JSON.parse(texto)
            if (!d || typeof d !== "object")
                return
            raiz.rendimiento = d
            var c = d.cpu || ({})
            var m = d.memory || ({})
            var g = d.gpu || ({})
            var añadir = function(prev, valor) {
                var n = prev.slice()
                n.push(Math.max(0, Math.min(100, Number(valor) || 0)))
                if (n.length > raiz.histMax)
                    n.shift()
                return n
            }
            raiz.histCPU = añadir(raiz.histCPU, c.usage)
            raiz.histTempCPU = añadir(raiz.histTempCPU, c.temp)
            raiz.histRAM = añadir(raiz.histRAM, m.pct)
            raiz.histGPU = añadir(raiz.histGPU, g.util)
            raiz.histTempGPU = añadir(raiz.histTempGPU, g.temp)
            var vram = (g.mem_total && Number(g.mem_total) > 0)
                    ? (100 * Number(g.mem_used || 0) / Number(g.mem_total))
                    : 0
            raiz.histVRAM = añadir(raiz.histVRAM, vram)
            raiz.histVersion++
        } catch (e) {
        }
    }

    function cambiarFocoRendimiento(foco) {
        raiz.rendimientoFoco = (foco === "gpu") ? "gpu" : "cpu"
        focoEscape.forceActiveFocus()
    }

    function abrir() {
        timerMatar.stop()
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
        raiz.dialogoWifi = false
        raiz.wifiPassword = ""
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

    function cambiarSalidaAudio(nombre) {
        if (!nombre || nombre === raiz.sinkData.name)
            return
        audioProc.exec(["@HOME@/.local/bin/hypr-mixer", "--set-sink", String(nombre)])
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

    function abrirAjustes(seccion) {
        raiz.ajustesSeccion = (seccion === "interfaz") ? "interfaz" : "general"
        raiz.vista = "ajustes"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.dialogoWifi = false
        raiz.mensajeAjustes = ""
        raiz.cargandoAjustes = true
        raiz.cargarAjustes()
        raiz.cargarBarra()
        focoEscape.forceActiveFocus()
    }

    function cambiarSeccionAjustes(seccion) {
        raiz.ajustesSeccion = (seccion === "interfaz") ? "interfaz" : "general"
        try {
            flickAjustes.contentY = 0
        } catch (e) {
        }
        focoEscape.forceActiveFocus()
    }

    function navegarPanel(id) {
        if (id === "inicio") {
            raiz.volverPrincipal()
            raiz.actualizar()
            refrescoInicial.restart()
        } else if (id === "ajustes") {
            raiz.abrirAjustes("general")
        } else if (id === "temas") {
            raiz.abrirTemas()
        } else if (id === "colores") {
            raiz.abrirColores()
        } else if (id === "atajos") {
            raiz.abrirAtajos()
        } else if (id === "red") {
            raiz.abrirRed()
        } else if (id === "notificaciones") {
            raiz.abrirNotificaciones()
        } else if (id === "rendimiento") {
            raiz.abrirRendimiento("cpu")
        }
        focoEscape.forceActiveFocus()
    }

    function abrirVistaExterna(vista, sub) {
        raiz.abierto = true
        raiz.visible = true
        if (vista === "ajustes")
            raiz.abrirAjustes(sub)
        else if (vista === "temas")
            raiz.abrirTemas()
        else if (vista === "colores")
            raiz.abrirColores()
        else if (vista === "atajos")
            raiz.abrirAtajos()
        else if (vista === "red")
            raiz.abrirRed()
        else if (vista === "notificaciones")
            raiz.abrirNotificaciones()
        else if (vista === "rendimiento")
            raiz.abrirRendimiento("cpu")
        else
            raiz.volverPrincipal()
        focoEscape.forceActiveFocus()
    }

    function cargarBarra() {
        procBarraList.running = false
        procBarraList.running = true
    }

    function procesarBarra(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.ok) {
                raiz.barraPosicion = String(d.posicion || "top")
                raiz.barraGrosor = Number(d.grosor || 44)
                raiz.barraGrosorMin = Number(d.grosor_min || 28)
                raiz.barraGrosorMax = Number(d.grosor_max || 120)
                raiz.barraOpacidad = Number(d.opacidad_pct || 86)
                raiz.barraOpacidadMin = Number(d.opacidad_min || 20)
                raiz.barraOpacidadMax = Number(d.opacidad_max || 100)
                raiz.barraOpciones = d.posiciones || []
            }
        } catch (e) {
        }
    }

    function fijarBarraPosicion(pos) {
        raiz.barraPosicion = String(pos)
        raiz.mensajeAjustes = "Moviendo barra…"
        procBarraOp.command = ["@HOME@/.local/bin/hypr-barra", "--set-posicion", String(pos)]
        procBarraOp.running = true
    }

    function fijarBarraGrosor(n) {
        raiz.barraGrosor = Math.round(Number(n))
        raiz.mensajeAjustes = "Aplicando grosor de barra…"
        procBarraOp.command = ["@HOME@/.local/bin/hypr-barra", "--set-grosor", String(Math.round(Number(n)))]
        procBarraOp.running = true
    }

    function fijarBarraOpacidad(n) {
        raiz.barraOpacidad = Math.round(Number(n))
        raiz.mensajeAjustes = "Aplicando opacidad de barra…"
        procBarraOp.command = ["@HOME@/.local/bin/hypr-barra", "--set-opacidad", String(Math.round(Number(n)))]
        procBarraOp.running = true
    }

    function procesarRespuestaBarra(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok)
                raiz.mensajeAjustes = r.mensaje || "Barra actualizada"
            else if (r && r.error)
                raiz.mensajeAjustes = "Error: " + r.error
            else
                raiz.mensajeAjustes = "Respuesta inesperada"
        } catch (e) {
            raiz.mensajeAjustes = "Error al procesar la respuesta"
        }
        raiz.cargarBarra()
    }

    function nombrePosicionBarra(pos) {
        var lista = raiz.barraOpciones || []
        for (var i = 0; i < lista.length; i++) {
            if (String(lista[i][0]) === String(pos))
                return String(lista[i][1])
        }
        return String(pos)
    }

    function cargarAjustes() {
        procAjustesList.running = false
        procAjustesList.running = true
    }

    function procesarAjustes(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.ok) {
                raiz.ajustesValores = d.valores || ({})
                raiz.ajustesDefectos = d.defectos || ({})
                raiz.ajustesOpciones = d.opciones || ({ layout: [], force_split: [], kb_layout: [], kb_options: [], fuente: [], follow_mouse: [], touchpad_drag_lock: [] })
                raiz.ajustesSobrescritos = d.sobrescritos || []
                raiz.ajustesPerfiles = d.perfiles || ({ escritorio: [], entrada: [], combinados: [] })
                raiz.ajustesPerfilActivo = d.perfil_activo || ({ escritorio: "personalizado", entrada: "personalizado", combinado: "personalizado" })
                raiz.ajustesAuto = d.auto || ({ escritorio: false, entrada: false })
            }
        } catch (e) {
        }
        raiz.cargandoAjustes = false
    }

    function formatearAjuste(def, valor) {
        var n = Number(valor)
        if (def.porcentaje)
            return Math.round(n * 100) + "%"
        if (def.sufijo)
            return (Math.round(n * 10) / 10) + def.sufijo
        return String(Math.round(n * 100) / 100)
    }

    function fijarAjuste(clave, valor) {
        var v = valor
        if (typeof valor === "number")
            v = Math.round(valor * 100) / 100
        var copia = {}
        for (var k in raiz.ajustesValores)
            copia[k] = raiz.ajustesValores[k]
        copia[clave] = v
        raiz.ajustesValores = copia
        raiz.mensajeAjustes = "Aplicando…"
        procAjustesOp.command = ["@HOME@/.local/bin/hypr-ajustes", "--set", clave, String(v)]
        procAjustesOp.running = true
    }

    function alternarAjuste(clave) {
        raiz.fijarAjuste(clave, !(raiz.ajustesValores[clave] === true))
    }

    function alternarPantalla() {
        raiz.mensajeAjustes = "Cambiando el estado de la pantalla…"
        procPantallaOp.running = false
        procPantallaOp.running = true
    }

    function aplicarPerfil(id) {
        raiz.mensajeAjustes = "Aplicando perfil…"
        procAjustesOp.command = ["@HOME@/.local/bin/hypr-ajustes", "--perfil", String(id)]
        procAjustesOp.running = true
    }

    function nombrePerfilActivo(categoria) {
        var id = raiz.ajustesPerfilActivo ? raiz.ajustesPerfilActivo[categoria] : ""
        if (!id || id === "personalizado")
            return "Personalizado"
        var lista = (raiz.ajustesPerfiles && raiz.ajustesPerfiles[categoria]) ? raiz.ajustesPerfiles[categoria] : []
        for (var i = 0; i < lista.length; i++) {
            if (lista[i].id === id)
                return lista[i].nombre
        }
        return "Personalizado"
    }

    function alternarAuto(categoria) {
        var activo = raiz.ajustesAuto && raiz.ajustesAuto[categoria] === true
        raiz.mensajeAjustes = activo ? "Desactivando modo automático…" : "Activando modo automático…"
        procAutoOp.command = ["@HOME@/.local/bin/hypr-perfil-auto", "--" + categoria, activo ? "off" : "on"]
        procAutoOp.running = true
    }

    function procesarRespuestaAuto(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok)
                raiz.mensajeAjustes = r.mensaje || "Automatización actualizada"
            else if (r && r.error)
                raiz.mensajeAjustes = "Error: " + r.error
            else
                raiz.mensajeAjustes = "Respuesta inesperada"
        } catch (e) {
            raiz.mensajeAjustes = "Error al procesar la respuesta"
        }
        raiz.cargarAjustes()
    }

    function restablecerAjustes() {
        raiz.mensajeAjustes = "Restableciendo…"
        procAjustesOp.command = ["@HOME@/.local/bin/hypr-ajustes", "--reset-all"]
        procAjustesOp.running = true
    }

    function procesarRespuestaAjustes(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok)
                raiz.mensajeAjustes = r.mensaje || "Ajuste aplicado"
            else if (r && r.error)
                raiz.mensajeAjustes = "Error: " + r.error
            else
                raiz.mensajeAjustes = "Respuesta inesperada"
        } catch (e) {
            raiz.mensajeAjustes = "Error al procesar la respuesta"
        }
        raiz.cargarAjustes()
    }

    function urlArchivo(ruta) {
        return encodeURI("file://" + String(ruta || ""))
    }

    function clonarColores(origen) {
        var salida = {}
        if (origen && typeof origen === "object") {
            for (var k in origen)
                salida[k] = String(origen[k])
        }
        return salida
    }

    function hexValido(valor) {
        return /^#[0-9a-fA-F]{6}$/.test(String(valor || ""))
    }

    function componenteHex(hex, indice) {
        var v = String(hex || "#000000").replace("#", "")
        if (v.length !== 6)
            return 0
        var n = parseInt(v.substr(indice * 2, 2), 16)
        return isNaN(n) ? 0 : n
    }

    function hexDesdeRGB(r, g, b) {
        function dos(n) {
            var s = Math.max(0, Math.min(255, Math.round(Number(n)))).toString(16)
            return s.length < 2 ? "0" + s : s
        }
        return "#" + dos(r) + dos(g) + dos(b)
    }

    function etiquetaColor(id) {
        for (var i = 0; i < raiz.rolesPaleta.length; i++) {
            if (raiz.rolesPaleta[i][0] === id)
                return raiz.rolesPaleta[i][1]
        }
        return id
    }

    function colorOrdenVista(indice) {
        var ids = ["primary", "secondary", "tertiary", "surface_container", "error"]
        return ids[indice] || "primary"
    }

    function colorDraft(rol, defecto) {
        var valor = raiz.coloresDraft ? raiz.coloresDraft[rol] : ""
        return raiz.hexValido(valor) ? valor : defecto
    }

    function actualizarHexEnVivo(texto) {
        if (!raiz.hexValido(texto))
            return
        var hex = String(texto).toLowerCase()
        if (raiz.coloresDraft[raiz.colorSeleccionado] === hex)
            return
        raiz.actualizarColorDraft(raiz.colorSeleccionado, hex)
        raiz.hexColor = hex
        raiz.cargandoColor = true
        raiz.colorR = raiz.componenteHex(hex, 0)
        raiz.colorG = raiz.componenteHex(hex, 1)
        raiz.colorB = raiz.componenteHex(hex, 2)
        Qt.callLater(function() { raiz.cargandoColor = false })
    }

    function cargarSlidersColor(id) {
        var hex = raiz.coloresDraft[id] || "#000000"
        raiz.cargandoColor = true
        raiz.hexColor = hex
        raiz.hexTexto = hex
        raiz.colorR = raiz.componenteHex(hex, 0)
        raiz.colorG = raiz.componenteHex(hex, 1)
        raiz.colorB = raiz.componenteHex(hex, 2)
        Qt.callLater(function() { raiz.cargandoColor = false })
    }

    function seleccionarColor(id) {
        raiz.colorSeleccionado = id
        raiz.cargarSlidersColor(id)
        raiz.mensajeColores = ""
    }

    function actualizarColorDraft(id, hex) {
        if (!raiz.hexValido(hex))
            return
        var nuevo = raiz.clonarColores(raiz.coloresDraft)
        nuevo[id] = hex.toLowerCase()
        raiz.coloresDraft = nuevo
        raiz.coloresSucios = true
        raiz.mensajeColores = ""
    }

    function cambiarSliderColor() {
        if (raiz.cargandoColor)
            return
        raiz.hexColor = raiz.hexDesdeRGB(raiz.colorR, raiz.colorG, raiz.colorB)
        raiz.hexTexto = raiz.hexColor
        raiz.actualizarColorDraft(raiz.colorSeleccionado, raiz.hexColor)
    }

    function fijarHexColor(texto) {
        var v = String(texto || "").trim()
        if (v !== "" && v.charAt(0) !== "#")
            v = "#" + v
        if (!raiz.hexValido(v)) {
            raiz.mensajeColores = "Color no válido: usa #RRGGBB"
            raiz.cargarSlidersColor(raiz.colorSeleccionado)
            return
        }
        var hex = v.toLowerCase()
        raiz.actualizarColorDraft(raiz.colorSeleccionado, hex)
        raiz.cargarSlidersColor(raiz.colorSeleccionado)
    }

    function fijarColorPorRol(rol, hex) {
        if (!raiz.rolesPaleta.length)
            return
        if (!raiz.hexValido(hex)) {
            raiz.mensajeColores = "Color no válido: usa #RRGGBB"
            return
        }
        raiz.actualizarColorDraft(rol, hex)
        if (raiz.colorSeleccionado === rol)
            raiz.cargarSlidersColor(rol)
    }

    function abrirColores() {
        raiz.vista = "colores"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.dialogoWifi = false
        raiz.mensajeColores = ""
        raiz.aplicandoColores = false
        raiz.cargandoColores = true
        raiz.cargarColores()
        focoEscape.forceActiveFocus()
    }

    function cargarColores() {
        procColoresList.running = false
        procColoresList.running = true
    }

    function procesarColores(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.roles_paleta) {
                raiz.rolesPaleta = d.roles_paleta || []
                var guardados = (d.paleta_personalizada && d.paleta_personalizada.colores)
                        ? d.paleta_personalizada.colores : ({})
                raiz.coloresGuardados = raiz.clonarColores(guardados)
                raiz.coloresDraft = raiz.clonarColores(guardados)
                raiz.coloresActuales = raiz.clonarColores(d.colores_actuales || guardados)
                raiz.coloresPersonalizados = raiz.clonarColores(guardados)
                raiz.temasGuardados = d.temas_personalizados || []
                raiz.coloresSucios = false
                raiz.mensajeColores = ""
                if (!raiz.colorSeleccionado || !raiz.coloresDraft[raiz.colorSeleccionado]) {
                    raiz.colorSeleccionado = raiz.rolesPaleta.length > 0
                            ? raiz.rolesPaleta[0][0] : "primary"
                }
                raiz.cargarSlidersColor(raiz.colorSeleccionado)
            }
        } catch (e) {
        }
        raiz.cargandoColores = false
    }

    function guardarTemaActual() {
        var nombre = String(raiz.nombreTemaNuevo || "").trim()
        if (nombre === "") {
            raiz.mensajeColores = "Escribe un nombre para guardar el tema"
            return
        }
        raiz.mensajeColores = "Guardando tema «" + nombre + "»…"
        procTemaGuardadoOp.command = ["@HOME@/.local/bin/hypr-wallpaper", "--guardar-tema",
                                      nombre, JSON.stringify(raiz.coloresDraft)]
        procTemaGuardadoOp.running = false
        procTemaGuardadoOp.running = true
    }

    function borrarTemaGuardado(nombre) {
        raiz.mensajeColores = "Borrando tema «" + nombre + "»…"
        procTemaGuardadoOp.command = ["@HOME@/.local/bin/hypr-wallpaper", "--borrar-tema", String(nombre)]
        procTemaGuardadoOp.running = false
        procTemaGuardadoOp.running = true
    }

    function usarTemaGuardado(nombre) {
        for (var i = 0; i < raiz.temasGuardados.length; i++) {
            var t = raiz.temasGuardados[i]
            if (t && t.nombre === nombre) {
                raiz.coloresDraft = raiz.clonarColores(t.colores || ({}))
                raiz.coloresSucios = true
                raiz.cargarSlidersColor(raiz.colorSeleccionado)
                raiz.mensajeColores = "Tema cargado en el editor: «" + nombre
                        + "» · pulsa Aplicar paleta personalizada"
                return
            }
        }
    }

    function procesarRespuestaTemaGuardado(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.ok) {
                raiz.temasGuardados = d.temas || []
                raiz.mensajeColores = d.mensaje || "Temas actualizados"
                if (d.accion === "guardar")
                    raiz.nombreTemaNuevo = ""
            } else {
                raiz.mensajeColores = "Error: " + ((d && d.error) ? d.error : "no se pudo guardar el tema")
            }
        } catch (e) {
            raiz.mensajeColores = "Error al procesar la respuesta de temas guardados"
        }
    }

    function capturarColoresActuales() {
        raiz.coloresDraft = raiz.clonarColores(raiz.coloresActuales)
        raiz.coloresSucios = true
        raiz.cargarSlidersColor(raiz.colorSeleccionado)
        raiz.mensajeColores = "Colores copiados del tema actual; pulsa Aplicar paleta para usarlos"
    }

    function restablecerColores() {
        raiz.coloresDraft = raiz.clonarColores(raiz.coloresGuardados)
        raiz.coloresSucios = false
        raiz.cargarSlidersColor(raiz.colorSeleccionado)
        raiz.mensajeColores = "Cambios descartados"
    }

    function aplicarPaletaPersonalizada() {
        if (raiz.aplicandoColores)
            return
        for (var i = 0; i < raiz.rolesPaleta.length; i++) {
            var id = raiz.rolesPaleta[i][0]
            if (!raiz.hexValido(raiz.coloresDraft[id])) {
                raiz.colorSeleccionado = id
                raiz.cargarSlidersColor(id)
                raiz.mensajeColores = "Color no válido en " + raiz.etiquetaColor(id)
                return
            }
        }
        raiz.aplicandoColores = true
        raiz.mensajeColores = "Aplicando paleta personalizada… (el panel se reiniciará)"
        raiz.lanzar(["@HOME@/.local/bin/hypr-wallpaper", "--aplicar-paleta-personalizada",
                     JSON.stringify(raiz.coloresDraft)])
    }

    function abrirTemas() {
        raiz.vista = "temas"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.mensajeTema = ""
        raiz.seleccionImportada = ""
        raiz.cargandoTemas = true
        raiz.cargarTemas()
        focoEscape.forceActiveFocus()
    }

    function importarFondos() {
        if (raiz.importandoTema)
            return
        raiz.importandoTema = true
        raiz.mensajeTema = ""
        raiz.cerrar()
        procTemaImport.running = false
        procTemaImport.running = true
    }

    function reabrirTemas() {
        raiz.vista = "temas"
        raiz.abierto = true
        raiz.visible = true
        raiz.cargandoTemas = true
        raiz.cargarTemas()
        focoEscape.forceActiveFocus()
    }

    function procesarImportacionTema(texto) {
        raiz.importandoTema = false
        var mensaje = ""
        var importado = ""
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                if (!r.cancelado) {
                    mensaje = r.mensaje || "Fondos importados"
                    if (r.importados && r.importados.length > 0)
                        importado = r.importados[0]
                }
            } else if (r && r.error) {
                mensaje = "Error: " + r.error
            } else {
                mensaje = "Error: respuesta inesperada al importar"
            }
        } catch (e) {
            mensaje = "Error al procesar la importación"
        }
        raiz.mensajeTema = mensaje
        raiz.seleccionImportada = importado
        raiz.reabrirTemas()
    }

    function cargarTemas() {
        procTemasList.running = false
        procTemasList.running = true
    }

    function procesarTemas(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.fondos !== undefined) {
                raiz.temasActual = d.actual || ""
                raiz.temasFondos = d.fondos || []
                raiz.temasEsquemas = d.esquemas || []
                raiz.temasModos = d.modos || []
                raiz.temasPaletas = d.paletas || []
                raiz.temaSeleccionado = raiz.temasActual !== ""
                        ? raiz.temasActual
                        : (raiz.temasFondos.length > 0 ? raiz.temasFondos[0] : "")
                if (raiz.seleccionImportada !== "" && raiz.temasFondos.indexOf(raiz.seleccionImportada) >= 0) {
                    raiz.temaSeleccionado = raiz.seleccionImportada
                    raiz.seleccionImportada = ""
                }
                var t = d.tema || ({})
                raiz.esquemaSeleccionado = t.esquema || "scheme-tonal-spot"
                raiz.modoSeleccionado = t.modo || "dark"
                raiz.contrasteSeleccionado = Number(t.contraste !== undefined ? t.contraste : 0)
                raiz.paletaSeleccionada = t.paleta || "auto"
                var custom = (d.paleta_personalizada && d.paleta_personalizada.colores)
                        ? d.paleta_personalizada.colores : ({})
                raiz.coloresPersonalizados = raiz.clonarColores(custom)
                raiz.coloresGuardados = raiz.clonarColores(custom)
                raiz.temasGuardados = d.temas_personalizados || []
                var rot = d.rotacion || ({})
                raiz.rotacionActiva = rot.activo === true
                var mins = parseInt(rot.minutos, 10)
                raiz.rotacionMinutos = (mins >= 1 && mins <= 43200) ? mins : 30
                raiz.rotacionTexto = String(raiz.rotacionMinutos)
            }
        } catch (e) {
        }
        raiz.cargandoTemas = false
    }

    function ejecutarRotacion(argumentos) {
        if (raiz.rotacionOcupada)
            return
        raiz.rotacionOcupada = true
        raiz.mensajeTema = "Actualizando rotación…"
        var cmd = ["@HOME@/.local/bin/hypr-wallpaper", "--rotacion"]
        for (var i = 0; i < argumentos.length; i++)
            cmd.push(String(argumentos[i]))
        procTemaRotacion.command = cmd
        procTemaRotacion.running = false
        procTemaRotacion.running = true
    }

    function alternarRotacion() {
        raiz.ejecutarRotacion(raiz.rotacionActiva ? ["off"] : ["on"])
    }

    function fijarMinutosRotacion(valor) {
        var n = parseInt(String(valor), 10)
        if (isNaN(n))
            n = raiz.rotacionMinutos
        n = Math.max(1, Math.min(43200, n))
        raiz.rotacionTexto = String(n)
        if (!raiz.rotacionActiva) {
            raiz.rotacionMinutos = n
            raiz.ejecutarRotacion(["on", String(n)])
            return
        }
        if (n === raiz.rotacionMinutos) {
            raiz.rotacionMinutos = n
            return
        }
        raiz.rotacionMinutos = n
        raiz.ejecutarRotacion(["minutos", String(n)])
    }

    function procesarRespuestaRotacion(texto) {
        raiz.rotacionOcupada = false
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                raiz.mensajeTema = r.mensaje || "Rotación actualizada"
                var rot = r.rotacion || ({})
                raiz.rotacionActiva = rot.activo === true
                var mins = parseInt(rot.minutos, 10)
                raiz.rotacionMinutos = (mins >= 1 && mins <= 43200) ? mins : 30
                raiz.rotacionTexto = String(raiz.rotacionMinutos)
            } else {
                raiz.mensajeTema = "Error: " + ((r && r.error) ? r.error : "no se pudo actualizar la rotación")
            }
        } catch (e) {
            raiz.mensajeTema = "Error al procesar la rotación"
        }
        raiz.cargarTemas()
    }

    function seleccionarTemaFondo(ruta) {
        raiz.temaSeleccionado = ruta
        raiz.mensajeTema = ""
    }

    function seleccionarTemaEsquema(valor) {
        raiz.esquemaSeleccionado = valor
        raiz.mensajeTema = ""
    }

    function seleccionarTemaModo(valor) {
        raiz.modoSeleccionado = valor
        raiz.mensajeTema = ""
    }

    function seleccionarTemaPaleta(valor) {
        raiz.paletaSeleccionada = valor
        raiz.mensajeTema = ""
    }

    function paletaPorId(id) {
        for (var i = 0; i < raiz.temasPaletas.length; i++) {
            if (raiz.temasPaletas[i].id === id)
                return raiz.temasPaletas[i]
        }
        return null
    }

    function colorVistaPrevia(indice) {
        if (raiz.paletaSeleccionada === "personalizada") {
            var c = raiz.coloresPersonalizados || ({})
            var valor = c[raiz.colorOrdenVista(indice)]
            if (valor)
                return valor
        } else if (raiz.paletaSeleccionada !== "auto") {
            var p = raiz.paletaPorId(raiz.paletaSeleccionada)
            if (p && p.colores && p.colores.length > indice)
                return p.colores[indice]
        }
        var actuales = [Paleta.primary, Paleta.secondary, Paleta.tertiary, Paleta.surfaceContainer, Paleta.error]
        return actuales[indice] || Paleta.primary
    }

    function fijarContrasteTema(valor) {
        raiz.contrasteSeleccionado = Math.round(Number(valor) * 10) / 10
        raiz.mensajeTema = ""
    }

    function aplicarTema() {
        if (raiz.aplicandoTema)
            return
        if (raiz.temaSeleccionado === "") {
            raiz.mensajeTema = "Error: elige un fondo de pantalla"
            return
        }
        raiz.aplicandoTema = true
        raiz.mensajeTema = "Aplicando tema con matugen… (el panel se reiniciará)"
        // Se lanza desacoplado: matugen reinicia el panel y el tema debe terminar de generarse.
        raiz.lanzar(["@HOME@/.local/bin/hypr-wallpaper", "--set", raiz.temaSeleccionado,
                     "--paleta", raiz.paletaSeleccionada,
                     "--esquema", raiz.esquemaSeleccionado,
                     "--modo", raiz.modoSeleccionado,
                     "--contraste", String(Math.round(raiz.contrasteSeleccionado * 100) / 100)])
    }

    function procesarRespuestaTema(texto) {
        raiz.aplicandoTema = false
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                raiz.mensajeTema = r.mensaje || "Tema aplicado"
                if (r.fondo)
                    raiz.temasActual = r.fondo
            } else if (r && r.error) {
                raiz.mensajeTema = "Error: " + r.error
            } else if (r && r.mensaje) {
                raiz.mensajeTema = "Error: " + r.mensaje
            } else {
                raiz.mensajeTema = "Respuesta inesperada"
            }
        } catch (e) {
            raiz.mensajeTema = "Error al procesar la respuesta"
        }
        raiz.cargarTemas()
    }

    function iconoWifi(senal) {
        var n = Number(senal || 0)
        if (n >= 75) return "󰤨"
        if (n >= 50) return "󰤢"
        if (n >= 25) return "󰤟"
        return "󰤯"
    }

    function abrirRed() {
        raiz.vista = "red"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.dialogoWifi = false
        raiz.mensajeRed = ""
        raiz.redEscaneada = false
        raiz.cargandoRed = true
        raiz.cargarRed()
        focoEscape.forceActiveFocus()
    }

    function cargarRed() {
        procRedList.running = false
        procRedList.running = true
    }

    function aplicarDatosRed(d) {
        if (!d)
            return
        raiz.redWifi = d.wifi || ({ disponible: false, habilitado: false, dispositivo: "", conectado: "", redes: [], guardadas: [] })
        raiz.redBluetooth = d.bluetooth || ({ disponible: false, encendido: false, nombre: "", dispositivos: [] })
        raiz.redConexiones = d.conexiones || []
    }

    function procesarRed(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.ok)
                raiz.aplicarDatosRed(d)
        } catch (e) {
        }
        raiz.cargandoRed = false
        if (raiz.vista === "red" && !raiz.redEscaneada && raiz.redWifi.disponible
                && raiz.redWifi.habilitado && raiz.redWifi.redes.length === 0) {
            raiz.redEscaneada = true
            raiz.buscarRedesWifi()
        }
    }

    function accionRed(argumentos) {
        procRedOp.running = false
        procRedOp.command = ["@HOME@/.local/bin/hypr-red-bt"].concat(argumentos)
        procRedOp.running = true
    }

    function alternarWifi() {
        if (!raiz.redWifi.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Wi-Fi disponible"
            return
        }
        raiz.mensajeRed = raiz.redWifi.habilitado ? "Desactivando Wi-Fi…" : "Activando Wi-Fi…"
        raiz.accionRed(["--wifi-toggle"])
    }

    function buscarRedesWifi() {
        if (!raiz.redWifi.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Wi-Fi disponible"
            return
        }
        if (!raiz.redWifi.habilitado) {
            raiz.mensajeRed = "Error: el Wi-Fi está desactivado"
            return
        }
        raiz.mensajeRed = "Buscando redes Wi-Fi…"
        raiz.accionRed(["--wifi-escanear"])
    }

    function desconectarWifi() {
        raiz.mensajeRed = "Desconectando Wi-Fi…"
        raiz.accionRed(["--wifi-desconectar"])
    }

    function conectarWifi(red) {
        if (!raiz.redWifi.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Wi-Fi disponible"
            return
        }
        if (red.actual)
            return
        if (red.seguridad !== "" && !red.guardada) {
            raiz.wifiSsid = red.ssid || ""
            raiz.wifiPassword = ""
            raiz.wifiError = ""
            raiz.wifiConectando = false
            raiz.dialogoWifi = true
            focoWifiDialogo.restart()
            return
        }
        raiz.mensajeRed = "Conectando a «" + red.ssid + "»…"
        raiz.accionRed(["--wifi-conectar", red.ssid])
    }

    function abrirDialogoWifiPorSsid(ssid) {
        raiz.wifiSsid = ssid || ""
        raiz.wifiPassword = ""
        raiz.wifiError = ""
        raiz.wifiConectando = false
        raiz.dialogoWifi = true
        focoWifiDialogo.restart()
    }

    function cerrarDialogoWifi() {
        raiz.dialogoWifi = false
        raiz.wifiPassword = ""
        raiz.wifiError = ""
        raiz.wifiConectando = false
        focoEscape.forceActiveFocus()
    }

    function conectarWifiConPassword() {
        if (raiz.wifiConectando)
            return
        if (raiz.wifiPassword === "") {
            raiz.wifiError = "Escribe la contraseña de la red"
            focoWifiDialogo.restart()
            return
        }
        raiz.wifiConectando = true
        raiz.wifiError = ""
        procWifiConnect.running = false
        procWifiConnect.command = ["@HOME@/.local/bin/hypr-red-bt", "--wifi-conectar",
                                   raiz.wifiSsid, "--password-stdin"]
        procWifiConnect.running = true
    }

    function procesarRespuestaRed(texto) {
        var ok = false
        var msg = ""
        var err = ""
        try {
            var r = JSON.parse(texto)
            if (r && r.ok) {
                ok = true
                msg = r.mensaje || "Hecho"
                if (r.datos)
                    raiz.aplicarDatosRed(r.datos)
            } else if (r) {
                err = r.error || r.mensaje || "Error desconocido"
                if (r.datos)
                    raiz.aplicarDatosRed(r.datos)
            }
        } catch (e) {
            err = "Error al procesar la respuesta"
        }
        raiz.wifiConectando = false
        if (ok) {
            raiz.mensajeRed = msg
            if (raiz.dialogoWifi) {
                raiz.dialogoWifi = false
                raiz.wifiPassword = ""
                focoEscape.forceActiveFocus()
            }
        } else {
            raiz.mensajeRed = "Error: " + err
            if (raiz.dialogoWifi)
                raiz.wifiError = err
        }
        raiz.cargarRed()
    }

    function abrirNotificaciones() {
        raiz.vista = "notificaciones"
        raiz.capturandoId = ""
        raiz.dialogoNuevo = false
        raiz.dialogoWifi = false
        raiz.mensajeNotif = ""
        raiz.cargandoNotif = true
        raiz.cargarNotificaciones()
        focoEscape.forceActiveFocus()
    }

    function cargarNotificaciones() {
        procNotifList.running = false
        procNotifList.running = true
    }

    function procesarNotificaciones(texto) {
        try {
            var d = JSON.parse(texto)
            if (d && d.ok) {
                raiz.notificaciones = d.historial || []
                raiz.notifActivas = Number(d.activas || 0)
            }
        } catch (e) {
        }
        raiz.cargandoNotif = false
    }

    function copiarNotificacion(id) {
        raiz.mensajeNotif = "Copiando…"
        procNotifOp.running = false
        procNotifOp.command = ["@HOME@/.local/bin/hypr-notificaciones", "--copy", String(id)]
        procNotifOp.running = true
    }

    function descartarNotificaciones() {
        raiz.mensajeNotif = "Descartando…"
        procNotifOp.running = false
        procNotifOp.command = ["@HOME@/.local/bin/hypr-notificaciones", "--dismiss-all"]
        procNotifOp.running = true
    }

    function procesarRespuestaNotif(texto) {
        try {
            var r = JSON.parse(texto)
            if (r && r.ok)
                raiz.mensajeNotif = r.mensaje || "Hecho"
            else if (r && r.error)
                raiz.mensajeNotif = "Error: " + r.error
            else
                raiz.mensajeNotif = "Respuesta inesperada"
        } catch (e) {
            raiz.mensajeNotif = "Error al procesar la respuesta"
        }
        raiz.cargarNotificaciones()
    }

    function alternarBluetooth() {
        if (!raiz.redBluetooth.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Bluetooth disponible"
            return
        }
        raiz.mensajeRed = raiz.redBluetooth.encendido ? "Apagando Bluetooth…" : "Encendiendo Bluetooth…"
        raiz.accionRed(["--bt-toggle"])
    }

    function buscarBluetooth() {
        if (!raiz.redBluetooth.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Bluetooth disponible"
            return
        }
        if (!raiz.redBluetooth.encendido) {
            raiz.mensajeRed = "Error: enciende el Bluetooth para buscar dispositivos"
            return
        }
        raiz.mensajeRed = "Buscando dispositivos Bluetooth…"
        raiz.accionRed(["--bt-escanear"])
    }

    function accionBluetooth(accion, dispositivo) {
        if (!raiz.redBluetooth.disponible) {
            raiz.mensajeRed = "Error: no hay adaptador Bluetooth disponible"
            return
        }
        if (accion === "emparejar") {
            raiz.mensajeRed = "Emparejando «" + dispositivo.nombre + "»…"
            raiz.accionRed(["--bt-emparejar", dispositivo.mac])
        } else if (accion === "conectar") {
            raiz.mensajeRed = "Conectando «" + dispositivo.nombre + "»…"
            raiz.accionRed(["--bt-conectar", dispositivo.mac])
        } else if (accion === "desconectar") {
            raiz.mensajeRed = "Desconectando «" + dispositivo.nombre + "»…"
            raiz.accionRed(["--bt-desconectar", dispositivo.mac])
        }
    }

    function accionConexion(conexion, activar) {
        raiz.mensajeRed = (activar ? "Activando " : "Desactivando ") + conexion.nombre + "…"
        raiz.accionRed([acento(activar), conexion.nombre])
    }

    function acento(activar) {
        return activar ? "--conexion-activar" : "--conexion-desactivar"
    }

    function abrirConexionesRed() {
        raiz.cerrar()
        raiz.lanzar(["nm-connection-editor"])
    }

    function abrirAsistenteBluetooth() {
        raiz.cerrar()
        raiz.lanzar(["bluedevil-wizard"])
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
        raiz.dialogoWifi = false
        raiz.wifiPassword = ""
        raiz.vista = "principal"
        raiz.mensajeAtajos = ""
        raiz.mensajeNotif = ""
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

    function normalizarBusqueda(texto) {
        return String(texto || "").toLowerCase()
            .replace(/[áàäâ]/g, "a").replace(/[éèëê]/g, "e").replace(/[íìïî]/g, "i")
            .replace(/[óòöô]/g, "o").replace(/[úùüû]/g, "u").replace(/ñ/g, "n")
    }

    function aplicarFiltroNuevo() {
        var q = raiz.normalizarBusqueda(raiz.busquedaApp.trim())
        var res = []
        if (raiz.pestanaNuevo === "acciones") {
            for (var i = 0; i < raiz.listaAtajos.length; i++) {
                var a = raiz.listaAtajos[i]
                if (a.custom)
                    continue
                if (q === "" || String(a.busqueda || raiz.normalizarBusqueda(a.etiqueta + " " + a.grupo)).indexOf(q) >= 0)
                    res.push(a)
            }
        } else {
            for (var j = 0; j < raiz.appsInstaladas.length; j++) {
                var app = raiz.appsInstaladas[j]
                if (q === "" || String(app.busqueda || raiz.normalizarBusqueda(app.nombre)).indexOf(q) >= 0)
                    res.push(app)
            }
        }
        raiz.elementosFiltrados = res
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
        raiz.aplicarFiltroNuevo()
    }

    function cambiarPestana(pestana) {
        if (raiz.pestanaNuevo === pestana)
            return
        raiz.pestanaNuevo = pestana
        raiz.busquedaApp = ""
        raiz.nuevoAppId = ""
        raiz.accionSeleccionadaId = ""
        raiz.nuevoIcono = ""
        raiz.simboloSeleccionado = ""
        raiz.teclaAccionSeleccionada = ""
        raiz.nuevoComando = ""
        raiz.nuevaEtiqueta = ""
        raiz.errorNuevo = ""
        raiz.capturandoId = ""
        raiz.modoComandoAvanzado = false
        if (pestana === "acciones" && raiz.listaAtajos.length === 0)
            raiz.cargarAtajos()
        raiz.aplicarFiltroNuevo()
        focoBusquedaDialogo.restart()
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
        raiz.accionSeleccionadaId = ""
        raiz.simboloSeleccionado = ""
        raiz.teclaAccionSeleccionada = ""
        raiz.modoComandoAvanzado = false
        raiz.pestanaNuevo = "aplicaciones"
        raiz.busquedaApp = ""
        raiz.elementosFiltrados = raiz.appsInstaladas
        raiz.dialogoNuevo = true
        raiz.cargandoApps = true
        procApps.running = false
        procApps.running = true
        raiz.cargarAtajos()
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
        raiz.accionSeleccionadaId = ""
        raiz.simboloSeleccionado = ""
        raiz.teclaAccionSeleccionada = ""
        raiz.modoComandoAvanzado = false
        raiz.errorNuevo = ""
    }

    function seleccionarAppPorId(appId) {
        var app = raiz.appPorId(appId)
        if (app)
            raiz.seleccionarApp(app)
    }

    function seleccionarAccion(accion) {
        raiz.accionSeleccionadaId = accion.id || ""
        raiz.nuevoAppId = ""
        raiz.nuevoComando = ""
        raiz.nuevoIcono = ""
        raiz.simboloSeleccionado = accion.simbolo || "＋"
        raiz.nuevaEtiqueta = accion.etiqueta || ""
        raiz.teclaAccionSeleccionada = accion.tecla || ""
        raiz.modoComandoAvanzado = false
        raiz.errorNuevo = ""
    }

    function seleccionarAccionPorId(accionId) {
        for (var i = 0; i < raiz.listaAtajos.length; i++) {
            if (!raiz.listaAtajos[i].custom && raiz.listaAtajos[i].id === accionId) {
                raiz.seleccionarAccion(raiz.listaAtajos[i])
                return
            }
        }
    }

    function aplicarPestanaDialogo(pestana) {
        raiz.abrirDialogoNuevo()
        raiz.cambiarPestana(pestana)
    }

    function haySeleccionNueva() {
        if (raiz.modoComandoAvanzado)
            return true
        if (raiz.pestanaNuevo === "acciones")
            return raiz.accionSeleccionadaId !== ""
        return raiz.nuevoAppId !== ""
    }

    function puedeGuardarNuevo() {
        return raiz.nuevaTecla !== "" && raiz.haySeleccionNueva()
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
        if (raiz.modoComandoAvanzado) {
            if (raiz.nuevoComando.trim() === "") {
                raiz.errorNuevo = "Escribe el nombre o comando del programa"
                return
            }
        } else if (raiz.pestanaNuevo === "acciones") {
            if (raiz.accionSeleccionadaId === "") {
                raiz.errorNuevo = "Elige una acción de la lista"
                return
            }
        } else if (raiz.nuevoAppId === "") {
            raiz.errorNuevo = "Elige una aplicación de la lista"
            return
        }
        if (raiz.nuevaEtiqueta.trim() === "") {
            raiz.errorNuevo = raiz.pestanaNuevo === "acciones"
                    ? "Ponle un nombre al atajo o elige una acción"
                    : "Ponle un nombre al atajo o elige una aplicación"
            return
        }
        if (raiz.nuevaTecla === "") {
            raiz.errorNuevo = "Pulsa «Capturar tecla» y elige una combinación"
            return
        }
        raiz.errorNuevo = ""
        if (raiz.modoComandoAvanzado)
            procAtajosCustom.command = ["@HOME@/.local/bin/hypr-atajos", "--add-custom", raiz.nuevaEtiqueta, raiz.nuevoComando, raiz.nuevaTecla]
        else if (raiz.pestanaNuevo === "acciones")
            procAtajosCustom.command = ["@HOME@/.local/bin/hypr-atajos", "--add-action", raiz.nuevaEtiqueta, raiz.accionSeleccionadaId, raiz.nuevaTecla]
        else
            procAtajosCustom.command = ["@HOME@/.local/bin/hypr-atajos", "--add-app", raiz.nuevaEtiqueta, raiz.nuevoAppId, raiz.nuevaTecla]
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
        raiz.accionSeleccionadaId = ""
        raiz.simboloSeleccionado = ""
        raiz.teclaAccionSeleccionada = ""
        raiz.pestanaNuevo = "aplicaciones"
        raiz.modoComandoAvanzado = true
        raiz.dialogoNuevo = true
        raiz.guardarNuevoAtajo()
    }

    function addAppShortcut(etiqueta, appId, tecla) {
        raiz.nuevaEtiqueta = etiqueta
        raiz.nuevoAppId = appId
        raiz.nuevaTecla = tecla
        raiz.accionSeleccionadaId = ""
        raiz.simboloSeleccionado = ""
        raiz.teclaAccionSeleccionada = ""
        raiz.pestanaNuevo = "aplicaciones"
        raiz.modoComandoAvanzado = false
        raiz.dialogoNuevo = true
        raiz.guardarNuevoAtajo()
    }

    function addActionShortcut(etiqueta, accionId, tecla) {
        raiz.nuevaEtiqueta = etiqueta
        raiz.accionSeleccionadaId = accionId
        raiz.nuevaTecla = tecla
        raiz.nuevoAppId = ""
        raiz.nuevoIcono = ""
        raiz.nuevoComando = ""
        raiz.simboloSeleccionado = "＋"
        raiz.teclaAccionSeleccionada = ""
        raiz.pestanaNuevo = "acciones"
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
                raiz.filtroAtajos = (raiz.pestanaNuevo === "acciones" && raiz.teclaAccionSeleccionada === "")
                        ? "Todos" : "Personalizados"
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
        id: procRendimiento
        command: ["@HOME@/.local/bin/hypr-rendimiento", "--datos"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRendimiento(this.text)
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
                        raiz.aplicarFiltroNuevo()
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

    Process {
        id: procAjustesList
        command: ["@HOME@/.local/bin/hypr-ajustes", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarAjustes(this.text)
        }
    }

    Process {
        id: procAjustesOp
        command: ["@HOME@/.local/bin/hypr-ajustes", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaAjustes(this.text)
        }
    }

    Process {
        id: procAutoOp
        command: ["@HOME@/.local/bin/hypr-perfil-auto", "--status"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaAuto(this.text)
        }
    }

    Process {
        id: procPantallaEstado
        command: ["@HOME@/.local/bin/hypr-apagar-pantalla", "--estado"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(this.text)
                    raiz.pantallaApagada = !!(d && d.apagada === true)
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procPantallaOp
        command: ["@HOME@/.local/bin/hypr-apagar-pantalla", "--alternar"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(this.text)
                    if (d && d.ok === false) {
                        raiz.mensajeAjustes = String(d.error || "Error: no se pudo cambiar la pantalla")
                        raiz.pantallaApagada = false
                        return
                    }
                    raiz.pantallaApagada = !!(d && d.apagada === true)
                    raiz.mensajeAjustes = raiz.pantallaApagada ? "Pantalla apagada" : "Pantalla encendida"
                } catch (e) {
                }
            }
        }
    }

    Process {
        id: procBarraList
        command: ["@HOME@/.local/bin/hypr-barra", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarBarra(this.text)
        }
    }

    Process {
        id: procBarraOp
        command: ["@HOME@/.local/bin/hypr-barra", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaBarra(this.text)
        }
    }

    Process {
        id: procTemasList
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarTemas(this.text)
        }
    }

    Process {
        id: procTemaOp
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaTema(this.text)
        }
    }

    Process {
        id: procColoresList
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarColores(this.text)
        }
    }

    Process {
        id: procTemaGuardadoOp
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaTemaGuardado(this.text)
        }
    }

    Process {
        id: procTemaImport
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--import", "--json"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarImportacionTema(this.text)
        }
    }

    Process {
        id: procTemaRotacion
        command: ["@HOME@/.local/bin/hypr-wallpaper", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaRotacion(this.text)
        }
    }

    Process {
        id: procRedList
        command: ["@HOME@/.local/bin/hypr-red-bt", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRed(this.text)
        }
    }

    Process {
        id: procRedOp
        command: ["@HOME@/.local/bin/hypr-red-bt", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaRed(this.text)
        }
    }

    Process {
        id: procWifiConnect
        command: ["@HOME@/.local/bin/hypr-red-bt", "--wifi-conectar", "", "--password-stdin"]
        stdinEnabled: true
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaRed(this.text)
        }
        onStarted: {
            procWifiConnect.write(raiz.wifiPassword + "\n")
        }
    }

    Process {
        id: procNotifList
        command: ["@HOME@/.local/bin/hypr-notificaciones", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarNotificaciones(this.text)
        }
    }

    Process {
        id: procNotifOp
        command: ["@HOME@/.local/bin/hypr-notificaciones", "--list"]
        stdout: StdioCollector {
            onStreamFinished: raiz.procesarRespuestaNotif(this.text)
        }
    }

    Timer {
        id: focoWifiDialogo
        interval: 90
        repeat: false
        onTriggered: {
            if (raiz.dialogoWifi)
                wifiPasswordInput.forceActiveFocus()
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
    Process { id: procMatar; running: false }

    Timer {
        id: timerMatar
        interval: 220
        repeat: false
        onTriggered: {
            procMatar.command = ["pkill", "-f", "(^|/)(qs|quickshell) -n -c panel -d$"]
            procMatar.startDetached()
        }
    }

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
        running: raiz.abierto && !raiz.arrastrando && raiz.vista !== "rendimiento"
        repeat: true
        onTriggered: raiz.actualizar()
    }

    Timer {
        id: timerRendimiento
        interval: 1000
        running: raiz.abierto && raiz.vista === "rendimiento"
        repeat: true
        onTriggered: {
            if (!procRendimiento.running) {
                procRendimiento.running = false
                procRendimiento.running = true
            }
        }
    }

    Timer {
        id: timerPantalla
        interval: 2000
        running: raiz.abierto && raiz.vista === "ajustes" && raiz.ajustesSeccion === "interfaz"
        repeat: true
        onTriggered: {
            if (!procPantallaEstado.running) {
                procPantallaEstado.running = false
                procPantallaEstado.running = true
            }
        }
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
                if (raiz.dialogoWifi)
                    raiz.cerrarDialogoWifi()
                else if (raiz.dialogoNuevo)
                    raiz.cerrarDialogoNuevo()
                else if (raiz.vista === "atajos" || raiz.vista === "ajustes"
                         || raiz.vista === "temas" || raiz.vista === "colores" || raiz.vista === "red"
                         || raiz.vista === "notificaciones" || raiz.vista === "rendimiento")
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
        function setNewShortcutTab(pestana: string): void { raiz.aplicarPestanaDialogo(pestana) }
        function selectAppById(appId: string): void { raiz.seleccionarAppPorId(appId) }
        function selectActionById(accionId: string): void { raiz.seleccionarAccionPorId(accionId) }
        function addCustomShortcut(etiqueta: string, comando: string, tecla: string): void { raiz.addCustomShortcut(etiqueta, comando, tecla) }
        function addAppShortcut(etiqueta: string, appId: string, tecla: string): void { raiz.addAppShortcut(etiqueta, appId, tecla) }
        function addActionShortcut(etiqueta: string, accionId: string, tecla: string): void { raiz.addActionShortcut(etiqueta, accionId, tecla) }
        function deleteCustomShortcut(id: string): void { raiz.borrarAtajoCustom(id) }
        function openAjustes(): void { raiz.abrirAjustes() }
        function openAjustesSeccion(seccion: string): void { raiz.abrirAjustes(seccion) }
        function closeAjustes(): void { raiz.volverPrincipal() }
        function vistaActual(): string { return raiz.vista }
        function seccionAjustes(): string { return raiz.ajustesSeccion }
        function abrirVista(vista: string, sub: string): void { raiz.abrirVistaExterna(vista, sub) }
        function setSetting(clave: string, valor: string): void { raiz.fijarAjuste(clave, valor) }
        function applyProfile(id: string): void { raiz.aplicarPerfil(id) }
        function toggleAuto(categoria: string): void { raiz.alternarAuto(categoria) }
        function setBarPosition(pos: string): void { raiz.fijarBarraPosicion(pos) }
        function setBarThickness(n: string): void { raiz.fijarBarraGrosor(Number(n)) }
        function setBarOpacity(n: string): void { raiz.fijarBarraOpacidad(Number(n)) }
        function resetAllSettings(): void { raiz.restablecerAjustes() }
        function reloadSettings(): void { raiz.cargarAjustes() }
        function openTemas(): void { raiz.abrirTemas() }
        function closeTemas(): void { raiz.volverPrincipal() }
        function openColores(): void { raiz.abrirColores() }
        function closeColores(): void { raiz.volverPrincipal() }
        function selectColor(rol: string): void { raiz.seleccionarColor(rol) }
        function setCustomColor(rol: string, hex: string): void { raiz.fijarColorPorRol(rol, hex) }
        function applyCustomPalette(): void { raiz.aplicarPaletaPersonalizada() }
        function captureCurrentColors(): void { raiz.capturarColoresActuales() }
        function resetCustomColors(): void { raiz.restablecerColores() }
        function saveCustomTheme(nombre: string): void { raiz.nombreTemaNuevo = nombre; raiz.guardarTemaActual() }
        function loadCustomTheme(nombre: string): void { raiz.usarTemaGuardado(nombre) }
        function deleteCustomTheme(nombre: string): void { raiz.borrarTemaGuardado(nombre) }
        function selectThemeWallpaper(ruta: string): void { raiz.seleccionarTemaFondo(ruta) }
        function selectThemeScheme(valor: string): void { raiz.seleccionarTemaEsquema(valor) }
        function selectThemeMode(valor: string): void { raiz.seleccionarTemaModo(valor) }
        function selectThemePalette(valor: string): void { raiz.seleccionarTemaPaleta(valor) }
        function setThemeContrast(valor: string): void { raiz.fijarContrasteTema(valor) }
        function applyTheme(): void { raiz.aplicarTema() }
        function openRed(): void { raiz.abrirRed() }
        function closeRed(): void { raiz.volverPrincipal() }
        function reloadRed(): void { raiz.cargarRed() }
        function openNotificaciones(): void { raiz.abrirNotificaciones() }
        function closeNotificaciones(): void { raiz.volverPrincipal() }
        function reloadNotifications(): void { raiz.cargarNotificaciones() }
        function openRendimiento(foco: string): void { raiz.abrirRendimiento(foco) }
        function wifiToggle(): void { raiz.alternarWifi() }
        function wifiScan(): void { raiz.buscarRedesWifi() }
        function wifiDisconnect(): void { raiz.desconectarWifi() }
        function wifiConnect(ssid: string, password: string): void {
            raiz.abrirDialogoWifiPorSsid(ssid)
            raiz.wifiPassword = password
            raiz.conectarWifiConPassword()
        }
        function bluetoothToggle(): void { raiz.alternarBluetooth() }
        function bluetoothScan(): void { raiz.buscarBluetooth() }
        function openWifiDialog(ssid: string): void { raiz.abrirDialogoWifiPorSsid(ssid) }
        function closeWifiDialog(): void { raiz.cerrarDialogoWifi() }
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
        width: Math.min(1280, parent.width - 28)
        height: Math.min(920, parent.height - 32)
        radius: 22
        color: Paleta.surface
        border.width: 1
        border.color: Paleta.borde
        clip: true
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

        // Captura los clics dentro de la tarjeta para que solo se cierre al pulsar fuera
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton
            onClicked: {}
        }

        // ---------- Navegación lateral ----------
        Rectangle {
            id: barraLateral
            anchors {
                top: parent.top
                bottom: parent.bottom
                left: parent.left
                margins: 12
            }
            width: 148
            radius: 16
            color: Paleta.surfaceContainer
            border.width: 1
            border.color: Paleta.outlineVariant

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 6

                RowLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 8

                    Rectangle {
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        radius: 9
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: Paleta.primary }
                            GradientStop { position: 1.0; color: Paleta.tertiary }
                        }
                        Text {
                            anchors.centerIn: parent
                            text: "󰣇"
                            color: Paleta.onPrimary
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(15)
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
                            text: "AURORA"
                            color: Paleta.onSurface
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            font.bold: true
                            font.letterSpacing: 1.2
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "Hyprland"
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(8)
                            elide: Text.ElideRight
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Paleta.outlineVariant
                    opacity: 0.6
                }

                Text {
                    text: "NAVEGACIÓN"
                    color: Paleta.onSurfaceVariant
                    font.family: raiz.fuenteUI
                    font.pixelSize: raiz.fs(8)
                    font.bold: true
                    font.letterSpacing: 1.0
                    Layout.leftMargin: 4
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 3

                    Repeater {
                        model: [
                            { id: "inicio", icono: "󰋜", etiqueta: "Inicio" },
                            { id: "ajustes", icono: "󰒓", etiqueta: "Ajustes" },
                            { id: "temas", icono: "󰸉", etiqueta: "Temas" },
                            { id: "colores", icono: "󰏘", etiqueta: "Colores" },
                            { id: "atajos", icono: "󰌌", etiqueta: "Atajos" },
                            { id: "red", icono: "󰤨", etiqueta: "Red/BT" },
                            { id: "notificaciones", icono: "󰂚", etiqueta: "Notificaciones" },
                            { id: "rendimiento", icono: "󰓅", etiqueta: "Rendimiento" }
                        ]

                        delegate: Rectangle {
                            id: botonNav
                            property string idVista: modelData.id
                            property bool activo: (idVista === "inicio" && raiz.vista === "principal")
                                               || (idVista !== "inicio" && raiz.vista === idVista)
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 36
                            radius: 10
                            color: activo ? Paleta.acentoSuave : (areaNav.containsMouse ? Paleta.panelAlto : "transparent")
                            border.width: 1
                            border.color: activo ? Paleta.primary : (areaNav.containsMouse ? Paleta.primary : "transparent")

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 8
                                anchors.rightMargin: 8
                                spacing: 7

                                Text {
                                    text: modelData.icono
                                    color: botonNav.activo ? Paleta.primary : Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                }
                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: modelData.etiqueta
                                    color: botonNav.activo ? Paleta.primary : Paleta.onSurface
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                    elide: Text.ElideRight
                                }
                            }

                            MouseArea {
                                id: areaNav
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.navegarPanel(botonNav.idVista)
                            }
                        }
                    }
                }

                Item { Layout.fillHeight: true }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Paleta.outlineVariant
                    opacity: 0.6
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 4
                    Rectangle { Layout.preferredWidth: 11; Layout.preferredHeight: 11; radius: 6; color: Paleta.primary }
                    Rectangle { Layout.preferredWidth: 11; Layout.preferredHeight: 11; radius: 6; color: Paleta.secondary }
                    Rectangle { Layout.preferredWidth: 11; Layout.preferredHeight: 11; radius: 6; color: Paleta.tertiary }
                    Rectangle { Layout.preferredWidth: 11; Layout.preferredHeight: 11; radius: 6; color: Paleta.error }
                    Item { Layout.fillWidth: true }
                    Text {
                        text: raiz.hora
                        color: Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        font.bold: true
                        elide: Text.ElideRight
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 9
                    color: areaNavAyuda.containsMouse ? Paleta.panelAlto : "transparent"
                    border.width: 1
                    border.color: areaNavAyuda.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "󰋖  Ayuda"
                        color: Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(9)
                        font.bold: true
                    }
                    MouseArea {
                        id: areaNavAyuda
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.abrirAyuda()
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    radius: 9
                    color: areaNavCerrar.containsMouse ? Paleta.panelAlto : Paleta.panel
                    border.width: 1
                    border.color: areaNavCerrar.containsMouse ? Paleta.primary : Paleta.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: "󰅖  Cerrar"
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(9)
                        font.bold: true
                    }
                    MouseArea {
                        id: areaNavCerrar
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.cerrar()
                    }
                }
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.leftMargin: 170
            anchors.rightMargin: 14
            anchors.topMargin: 18
            anchors.bottomMargin: 14
            spacing: 12

            // ---------- Cabecera ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 10

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    spacing: 2
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        elide: Text.ElideRight
                        text: raiz.vista === "atajos" ? "ATAJOS DE TECLADO"
                              : (raiz.vista === "ajustes" ? "AJUSTES DEL ESCRITORIO"
                                 : (raiz.vista === "temas" ? "TEMAS Y COLORES"
                                    : (raiz.vista === "colores" ? "COLORES DEL TEMA"
                                       : (raiz.vista === "red" ? "RED Y BLUETOOTH"
                                          : (raiz.vista === "notificaciones" ? "NOTIFICACIONES"
                                             : (raiz.vista === "rendimiento" ? "RENDIMIENTO" : "PANEL DE CONTROL"))))))
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(22)
                        font.bold: true
                        font.letterSpacing: 1
                    }
                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        elide: Text.ElideRight
                        text: raiz.vista === "atajos"
                              ? "Personaliza las combinaciones · se aplican al instante"
                              : (raiz.vista === "ajustes"
                                 ? (raiz.ajustesSeccion === "interfaz"
                                    ? "Apariencia, efectos, ventanas, entrada y teclado · se aplican al instante"
                                    : "Perfiles, barra y overview · se aplican al instante")
                                 : (raiz.vista === "temas"
                                    ? "Fondo, esquema de color, modo y contraste · matugen"
                                    : (raiz.vista === "colores"
                                       ? "Edita los 15 roles de la paleta personalizada y aplícala al escritorio"
                                       : (raiz.vista === "red"
                                          ? "Wi-Fi, conexiones y Bluetooth · NetworkManager / BlueZ"
                                          : (raiz.vista === "notificaciones"
                                             ? "Historial de mako · pulsa Copiar para guardar el texto"
                                             : (raiz.vista === "rendimiento"
                                                ? (raiz.rendimientoFoco === "gpu"
                                                   ? "GPU y VRAM · seguimiento en tiempo real"
                                                   : "CPU, temperatura y memoria · seguimiento en tiempo real")
                                                : "Hyprland  ·  " + (raiz.gpuData.name || "GPU") + "  ·  " + (raiz.monData.mode || "—")))))))
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(11)
                    }
                }

                RowLayout {
                    spacing: 5
                    Rectangle { width: 12; height: 12; radius: 6; color: Paleta.primary }
                    Rectangle { width: 12; height: 12; radius: 6; color: Paleta.secondary }
                    Rectangle { width: 12; height: 12; radius: 6; color: Paleta.tertiary }
                    Rectangle { width: 12; height: 12; radius: 6; color: Paleta.error }
                }

                ColumnLayout {
                    Layout.preferredWidth: 165
                    Layout.minimumWidth: 0
                    spacing: 2
                    Text {
                        text: raiz.hora
                        color: Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(26)
                        font.bold: true
                        Layout.alignment: Qt.AlignRight
                    }
                    Text {
                        text: raiz.fecha
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        elide: Text.ElideRight
                        Layout.alignment: Qt.AlignRight
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                height: 1
                color: Paleta.borde
            }

            // ---------- Contenido principal ----------
            Item {
                visible: raiz.vista === "principal"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                clip: true

                Flickable {
                    id: flickPrincipal
                    anchors.fill: parent
                    anchors.rightMargin: 10
                    contentWidth: width
                    contentHeight: filaPrincipal.implicitHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    flickableDirection: Flickable.VerticalFlick
                    WheelHandler {
                        onWheel: (event) => {
                            var maxY = flickPrincipal.contentHeight - flickPrincipal.height
                            if (maxY > 0)
                                flickPrincipal.contentY = Math.max(0, Math.min(maxY, flickPrincipal.contentY - event.angleDelta.y * 0.5))
                        }
                    }

                    RowLayout {
                        id: filaPrincipal
                        width: flickPrincipal.width
                        height: implicitHeight
                        spacing: 26

                // ===== Columna izquierda: audio =====
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    Layout.fillHeight: true
                    Layout.preferredWidth: 620
                    spacing: 12

                    Text {
                        text: "AUDIO"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(13)
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    // Salida maestra
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(17)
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
                                Layout.minimumWidth: 0
                                spacing: 2

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8
                                    Text {
                                        text: raiz.sinkData.desc
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                    }
                                    Text {
                                        text: Math.round(masterSlider.value) + "%"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                    }
                                }

                                Deslizador {
                                    id: masterSlider
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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

                    // Salidas de audio disponibles
                    ColumnLayout {
                        visible: raiz.sinksData.length > 0
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 6

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Text {
                                text: "SALIDAS DE AUDIO"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                                font.letterSpacing: 1.2
                            }
                            Item { Layout.fillWidth: true }
                            Text {
                                text: raiz.sinksData.length + (raiz.sinksData.length === 1 ? " salida · elige cuál usar" : " salidas · elige cuál usar")
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                            }
                        }

                        ListView {
                            id: listaSalidas
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 36
                            orientation: ListView.Horizontal
                            spacing: 8
                            clip: true
                            interactive: true
                            boundsBehavior: Flickable.StopAtBounds
                            model: raiz.sinksData
                            WheelHandler {
                                onWheel: (event) => {
                                    var maxX = listaSalidas.contentWidth - listaSalidas.width
                                    if (maxX > 0)
                                        listaSalidas.contentX = Math.max(0, Math.min(maxX, listaSalidas.contentX - event.angleDelta.y * 0.5))
                                }
                            }

                            delegate: Rectangle {
                                id: chipSalida
                                property var salida: modelData
                                property bool actual: raiz.sinkData.name === salida.name
                                width: 270
                                height: 34
                                radius: 10
                                color: actual ? Paleta.acentoSuave : (areaSalida.containsMouse ? Paleta.panelAlto : Paleta.panel)
                                border.width: 1
                                border.color: actual ? Paleta.primary : (areaSalida.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 6

                                    Text {
                                        text: salida.mute ? "󰝟" : "󰕾"
                                        color: salida.mute ? Paleta.secondary : Paleta.tertiary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(13)
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: (actual ? "● " : "") + salida.desc
                                        color: actual ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: actual
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: Math.round(Number(salida.vol || 0)) + "%"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
                                    }
                                }

                                MouseArea {
                                    id: areaSalida
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.cambiarSalidaAudio(chipSalida.salida.name)
                                }
                            }
                        }
                    }

                    // Micrófono
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(16)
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
                                Layout.minimumWidth: 0
                                spacing: 2
                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Text {
                                        text: raiz.micInfo.desc
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                    }
                                    Text {
                                        text: Math.round(micSlider.value) + "%"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                    }
                                }
                                Deslizador {
                                    id: micSlider
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(12)
                        }
                    }

                    // Aplicaciones con audio
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Text {
                            text: "APLICACIONES"
                            color: Paleta.primary
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(13)
                            font.bold: true
                            font.letterSpacing: 1.5
                        }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: raiz.streamsData.length + " con audio"
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                        }
                    }

                    ListView {
                        id: listaApps
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredHeight: raiz.streamsData.length > 0 ? Math.min(190, Math.max(58, contentHeight)) : 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        width: 150
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: filaApp.fila.media ? filaApp.fila.media : "Audio"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        width: 150
                                        elide: Text.ElideRight
                                    }
                                }

                                Deslizador {
                                    id: streamSlider
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(11)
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(14)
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
                        Layout.minimumWidth: 0
                        Layout.preferredHeight: 40
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: "Sin aplicaciones reproduciendo audio"
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(12)
                    }

                    Item { Layout.fillHeight: true }

                    // Atajos de referencia
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                                font.letterSpacing: 1.5
                            }
                            Text {
                                text: "F1 / SUPER+F1   Ayuda y atajos\nSUPER+Tab       Overview de ventanas\nSUPER+ALT+D     Panel de control\nSUPER+ALT+W     Selector de fondo\nSUPER+ALT+V     Mezclador de audio\nSUPER+CTRL+F    Pantalla completa\nSUPER+L         Bloquear pantalla"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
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
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(13)
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                Layout.minimumWidth: 0
                                spacing: 8
                                Text {
                                    text: "󰃟"
                                    color: Paleta.secondary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(16)
                                }
                                Deslizador {
                                    id: brilloSlider
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    Layout.preferredWidth: 40
                                    horizontalAlignment: Text.AlignRight
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Text {
                                    text: (raiz.monData.name || "Monitor") + "  ·  " + (raiz.monData.mode || "—")
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                }
                                Text {
                                    text: "DDC/CI"
                                    color: Paleta.onSurfaceVariant
                                    opacity: 0.7
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                }
                            }
                        }
                    }

                    Text {
                        text: "ACCIONES"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(13)
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    GridLayout {
                        id: gridAcciones
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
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

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredHeight: 36
                        radius: 11
                        color: areaAbrirNotif.containsMouse ? Paleta.panelAlto : Paleta.panel
                        border.width: 1
                        border.color: areaAbrirNotif.containsMouse ? Paleta.primary : Paleta.outlineVariant
                        Text {
                            anchors.centerIn: parent
                            text: "󰋚  Ver historial de notificaciones"
                            color: areaAbrirNotif.containsMouse ? Paleta.primary : Paleta.onSurface
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            font.bold: true
                        }
                        MouseArea {
                            id: areaAbrirNotif
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: raiz.abrirNotificaciones()
                        }
                    }

                    Text {
                        text: "SISTEMA"
                        color: Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(13)
                        font.bold: true
                        font.letterSpacing: 1.5
                    }

                    GridLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        columns: 2
                        columnSpacing: 10
                        rowSpacing: 10

                        Repeater {
                            model: raiz.sistemaTarjetas
                            delegate: Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(17)
                                        Layout.alignment: Qt.AlignVCenter
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 0

                                        RowLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 4
                                            Text {
                                                text: modelData.titulo
                                                color: Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(9)
                                                font.bold: true
                                            }
                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                horizontalAlignment: Text.AlignRight
                                                elide: Text.ElideRight
                                                text: modelData.valor
                                                color: Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(11)
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: modelData.detalle
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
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
                }

                Rectangle {
                    visible: flickPrincipal.contentHeight > flickPrincipal.height + 2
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
                        height: Math.max(36, parent.height * flickPrincipal.visibleArea.heightRatio)
                        y: Math.max(0, Math.min(parent.height - height, flickPrincipal.visibleArea.yPosition * flickPrincipal.height))
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: (mouse) => {
                            var maxY = flickPrincipal.contentHeight - flickPrincipal.height
                            if (maxY > 0)
                                flickPrincipal.contentY = Math.max(0, Math.min(maxY, (mouse.y / parent.height) * maxY))
                        }
                    }
                }
            }

            // ---------- Vista de red y Bluetooth ----------
            Rectangle {
                visible: raiz.vista === "red"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "Busca y conecta redes Wi-Fi, activa o desactiva conexiones y empareja dispositivos Bluetooth. Para redes ocultas, VPN o configuración avanzada usa «Conexiones de red»."
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            width: 122
                            height: 32
                            radius: 9
                            color: areaRefrescarRed.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaRefrescarRed.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: raiz.cargandoRed ? "Cargando…" : "Actualizar"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaRefrescarRed
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cargarRed()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        visible: raiz.mensajeRed !== ""
                        text: raiz.mensajeRed
                        color: raiz.mensajeRed.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(11)
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        spacing: 14

                        // ----- Columna izquierda: Wi-Fi -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: 600
                            spacing: 8

                            Text {
                                text: "WI-FI"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 76
                                radius: 12
                                color: Paleta.surfaceContainer
                                border.width: 1
                                border.color: (raiz.redWifi.disponible && raiz.redWifi.habilitado)
                                              ? (raiz.redWifi.conectado !== "" ? Paleta.primary : Paleta.outlineVariant)
                                              : Paleta.outlineVariant

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 12

                                    Text {
                                        text: !raiz.redWifi.disponible
                                              ? "󰤮"
                                              : (raiz.redWifi.habilitado
                                                 ? (raiz.redWifi.conectado !== "" ? "󰤨" : "󰤫")
                                                 : "󰤮")
                                        color: (raiz.redWifi.disponible && raiz.redWifi.habilitado) ? Paleta.primary : Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(26)
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 1

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: !raiz.redWifi.disponible
                                                  ? "Sin adaptador Wi-Fi"
                                                  : (!raiz.redWifi.habilitado
                                                     ? "Wi-Fi desactivado"
                                                     : (raiz.redWifi.conectado !== ""
                                                        ? "Conectado a " + raiz.redWifi.conectado
                                                        : "Wi-Fi activado · sin conexión"))
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(12)
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: raiz.redWifi.disponible
                                                  ? ("Interfaz: " + raiz.redWifi.dispositivo)
                                                  : "NetworkManager no detecta un dispositivo Wi-Fi"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 40
                                        Layout.preferredHeight: 22
                                        radius: 11
                                        opacity: raiz.redWifi.disponible ? 1.0 : 0.45
                                        color: (raiz.redWifi.disponible && raiz.redWifi.habilitado)
                                               ? Paleta.primary
                                               : Paleta.panel
                                        border.width: 1
                                        border.color: (raiz.redWifi.disponible && raiz.redWifi.habilitado)
                                                      ? Paleta.primary
                                                      : Paleta.outlineVariant

                                        Rectangle {
                                            width: 16
                                            height: 16
                                            radius: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            x: (raiz.redWifi.disponible && raiz.redWifi.habilitado) ? parent.width - width - 3 : 3
                                            color: (raiz.redWifi.disponible && raiz.redWifi.habilitado)
                                                   ? Paleta.onPrimary
                                                   : Paleta.onSurfaceVariant
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            enabled: raiz.redWifi.disponible
                                            onClicked: raiz.alternarWifi()
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Text {
                                    text: "REDES DISPONIBLES"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    width: 120
                                    height: 30
                                    radius: 9
                                    opacity: (raiz.redWifi.disponible && raiz.redWifi.habilitado) ? 1.0 : 0.45
                                    color: areaBuscarWifi.containsMouse ? Paleta.acentoSuave : "transparent"
                                    border.width: 1
                                    border.color: areaBuscarWifi.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰍉  Buscar redes"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaBuscarWifi
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: raiz.redWifi.disponible && raiz.redWifi.habilitado
                                        onClicked: raiz.buscarRedesWifi()
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.fillHeight: true
                                clip: true

                                Flickable {
                                    id: flickWifi
                                    anchors.fill: parent
                                    anchors.rightMargin: 10
                                    contentWidth: width
                                    contentHeight: columnaWifi.height + 4
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds
                                    flickableDirection: Flickable.VerticalFlick
                                    WheelHandler {
                                        onWheel: (event) => {
                                            var maxY = flickWifi.contentHeight - flickWifi.height
                                            if (maxY > 0)
                                                flickWifi.contentY = Math.max(0, Math.min(maxY, flickWifi.contentY - event.angleDelta.y * 0.5))
                                        }
                                    }

                                    ColumnLayout {
                                        id: columnaWifi
                                        width: flickWifi.width
                                        spacing: 6

                                        Repeater {
                                            model: raiz.redWifi.redes
                                            delegate: Rectangle {
                                                id: filaRed
                                                property var red: modelData
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 50
                                                radius: 10
                                                color: red.actual ? Paleta.acentoSuave : Paleta.surfaceContainer
                                                border.width: 1
                                                border.color: red.actual ? Paleta.primary : Paleta.outlineVariant

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 8
                                                    spacing: 9

                                                    Text {
                                                        text: raiz.iconoWifi(filaRed.red.senal)
                                                        color: Paleta.primary
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(19)
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        spacing: 0

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: filaRed.red.ssid
                                                            color: Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(11)
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: (filaRed.red.seguridad !== "" ? filaRed.red.seguridad : "Abierta")
                                                                  + " · " + filaRed.red.senal + "%"
                                                                  + (filaRed.red.guardada ? " · guardada" : "")
                                                                  + (filaRed.red.actual ? " · conectada" : "")
                                                            color: filaRed.red.actual ? Paleta.primary : Paleta.onSurfaceVariant
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            elide: Text.ElideRight
                                                        }
                                                    }

                                                    Rectangle {
                                                        width: filaRed.red.actual ? 98 : 82
                                                        height: 28
                                                        radius: 8
                                                        color: areaBotonWifi.containsMouse ? Paleta.panelAlto : Paleta.panel
                                                        border.width: 1
                                                        border.color: areaBotonWifi.containsMouse
                                                                      ? (filaRed.red.actual ? Paleta.error : Paleta.primary)
                                                                      : Paleta.outlineVariant

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: filaRed.red.actual ? "Desconectar" : "Conectar"
                                                            color: areaBotonWifi.containsMouse && filaRed.red.actual ? Paleta.error : Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            font.bold: true
                                                        }

                                                        MouseArea {
                                                            id: areaBotonWifi
                                                            anchors.fill: parent
                                                            hoverEnabled: true
                                                            onClicked: {
                                                                if (filaRed.red.actual)
                                                                    raiz.desconectarWifi()
                                                                else
                                                                    raiz.conectarWifi(filaRed.red)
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
                                    width: parent.width - 36
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    visible: raiz.redWifi.redes.length === 0
                                    text: !raiz.redWifi.disponible
                                          ? "No hay adaptador Wi-Fi en este equipo"
                                          : (!raiz.redWifi.habilitado
                                             ? "El Wi-Fi está desactivado. Actívalo para buscar redes"
                                             : "No hay redes visibles. Pulsa «Buscar redes»")
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(11)
                                }

                                Rectangle {
                                    visible: flickWifi.contentHeight > flickWifi.height + 2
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
                                        height: Math.max(36, parent.height * flickWifi.visibleArea.heightRatio)
                                        y: Math.max(0, Math.min(parent.height - height, flickWifi.visibleArea.yPosition * flickWifi.height))
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Pulsa «Conectar» en una red protegida e introduce la contraseña. Las redes guardadas y las abiertas se conectan directamente. Para redes ocultas, VPN o Ethernet usa «Abrir Conexiones de red»."
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(9)
                                wrapMode: Text.WordWrap
                            }
                        }

                        // ----- Columna derecha: Bluetooth y conexiones -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: 430
                            spacing: 8

                            Text {
                                text: "BLUETOOTH"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 72
                                radius: 12
                                color: Paleta.surfaceContainer
                                border.width: 1
                                border.color: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido)
                                              ? Paleta.primary
                                              : Paleta.outlineVariant

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 12
                                    spacing: 12

                                    Text {
                                        text: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido) ? "󰂯" : "󰂲"
                                        color: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido) ? Paleta.primary : Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(24)
                                    }

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 1

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: !raiz.redBluetooth.disponible
                                                  ? "Sin adaptador Bluetooth"
                                                  : (raiz.redBluetooth.encendido ? "Bluetooth encendido" : "Bluetooth apagado")
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(12)
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: !raiz.redBluetooth.disponible
                                                  ? "Activa el servicio Bluetooth o conecta un adaptador"
                                                  : (raiz.redBluetooth.nombre !== "" ? raiz.redBluetooth.nombre : "Adaptador Bluetooth")
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 40
                                        Layout.preferredHeight: 22
                                        radius: 11
                                        opacity: raiz.redBluetooth.disponible ? 1.0 : 0.45
                                        color: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido)
                                               ? Paleta.primary
                                               : Paleta.panel
                                        border.width: 1
                                        border.color: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido)
                                                      ? Paleta.primary
                                                      : Paleta.outlineVariant

                                        Rectangle {
                                            width: 16
                                            height: 16
                                            radius: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            x: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido) ? parent.width - width - 3 : 3
                                            color: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido)
                                                   ? Paleta.onPrimary
                                                   : Paleta.onSurfaceVariant
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            enabled: raiz.redBluetooth.disponible
                                            onClicked: raiz.alternarBluetooth()
                                        }
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Rectangle {
                                    width: 96
                                    height: 30
                                    radius: 9
                                    opacity: (raiz.redBluetooth.disponible && raiz.redBluetooth.encendido) ? 1.0 : 0.45
                                    color: areaBuscarBt.containsMouse ? Paleta.acentoSuave : "transparent"
                                    border.width: 1
                                    border.color: areaBuscarBt.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰍉  Buscar"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaBuscarBt
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: raiz.redBluetooth.disponible && raiz.redBluetooth.encendido
                                        onClicked: raiz.buscarBluetooth()
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    height: 30
                                    radius: 9
                                    opacity: raiz.redBluetooth.disponible ? 1.0 : 0.45
                                    color: areaAnadirBt.containsMouse ? Paleta.acentoSuave : "transparent"
                                    border.width: 1
                                    border.color: areaAnadirBt.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰐕  Añadir dispositivo"
                                        color: areaAnadirBt.containsMouse ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaAnadirBt
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: raiz.redBluetooth.disponible
                                        onClicked: raiz.abrirAsistenteBluetooth()
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.fillHeight: true
                                clip: true

                                Flickable {
                                    id: flickBt
                                    anchors.fill: parent
                                    anchors.rightMargin: 10
                                    contentWidth: width
                                    contentHeight: columnaBt.height + 4
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds
                                    flickableDirection: Flickable.VerticalFlick
                                    WheelHandler {
                                        onWheel: (event) => {
                                            var maxY = flickBt.contentHeight - flickBt.height
                                            if (maxY > 0)
                                                flickBt.contentY = Math.max(0, Math.min(maxY, flickBt.contentY - event.angleDelta.y * 0.5))
                                        }
                                    }

                                    ColumnLayout {
                                        id: columnaBt
                                        width: flickBt.width
                                        spacing: 6

                                        Repeater {
                                            model: raiz.redBluetooth.dispositivos
                                            delegate: Rectangle {
                                                id: filaBt
                                                property var dev: modelData
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 52
                                                radius: 10
                                                color: dev.conectado ? Paleta.acentoSuave : Paleta.surfaceContainer
                                                border.width: 1
                                                border.color: dev.conectado ? Paleta.primary : Paleta.outlineVariant

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 8
                                                    spacing: 8

                                                    Text {
                                                        text: "󰂯"
                                                        color: Paleta.primary
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(17)
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        spacing: 0

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: filaBt.dev.nombre
                                                            color: Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(11)
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: filaBt.dev.mac
                                                                  + (filaBt.dev.conectado ? " · conectado" : (filaBt.dev.emparejado ? " · emparejado" : " · disponible"))
                                                            color: filaBt.dev.conectado ? Paleta.primary : Paleta.onSurfaceVariant
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            elide: Text.ElideRight
                                                        }
                                                    }

                                                    Rectangle {
                                                        width: filaBt.dev.conectado ? 96 : 80
                                                        height: 28
                                                        radius: 8
                                                        color: areaBotonBt.containsMouse ? Paleta.panelAlto : Paleta.panel
                                                        border.width: 1
                                                        border.color: areaBotonBt.containsMouse
                                                                      ? (filaBt.dev.conectado ? Paleta.error : Paleta.primary)
                                                                      : Paleta.outlineVariant

                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: filaBt.dev.conectado ? "Desconectar" : (filaBt.dev.emparejado ? "Conectar" : "Emparejar")
                                                            color: areaBotonBt.containsMouse && filaBt.dev.conectado ? Paleta.error : Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            font.bold: true
                                                        }

                                                        MouseArea {
                                                            id: areaBotonBt
                                                            anchors.fill: parent
                                                            hoverEnabled: true
                                                            onClicked: raiz.accionBluetooth(
                                                                filaBt.dev.conectado ? "desconectar"
                                                                                     : (filaBt.dev.emparejado ? "conectar" : "emparejar"),
                                                                filaBt.dev)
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
                                    width: parent.width - 30
                                    horizontalAlignment: Text.AlignHCenter
                                    wrapMode: Text.WordWrap
                                    visible: raiz.redBluetooth.dispositivos.length === 0
                                    text: !raiz.redBluetooth.disponible
                                          ? "No hay adaptador Bluetooth. Conecta uno y activa el servicio bluetooth."
                                          : (!raiz.redBluetooth.encendido
                                             ? "Enciende el Bluetooth para ver dispositivos"
                                             : "No hay dispositivos. Pulsa «Buscar» o «Añadir dispositivo».")
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                }

                                Rectangle {
                                    visible: flickBt.contentHeight > flickBt.height + 2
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
                                        height: Math.max(36, parent.height * flickBt.visibleArea.heightRatio)
                                        y: Math.max(0, Math.min(parent.height - height, flickBt.visibleArea.yPosition * flickBt.height))
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Text {
                                    text: "CONEXIONES"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    width: 170
                                    height: 28
                                    radius: 8
                                    color: areaConexionesEditor.containsMouse ? Paleta.acentoSuave : "transparent"
                                    border.width: 1
                                    border.color: areaConexionesEditor.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰒓  Abrir Conexiones de red…"
                                        color: areaConexionesEditor.containsMouse ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaConexionesEditor
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.abrirConexionesRed()
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 96
                                clip: true

                                Flickable {
                                    id: flickConexiones
                                    anchors.fill: parent
                                    contentWidth: width
                                    contentHeight: columnaConexiones.height + 2
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds
                                    flickableDirection: Flickable.VerticalFlick
                                    WheelHandler {
                                        onWheel: (event) => {
                                            var maxY = flickConexiones.contentHeight - flickConexiones.height
                                            if (maxY > 0)
                                                flickConexiones.contentY = Math.max(0, Math.min(maxY, flickConexiones.contentY - event.angleDelta.y * 0.5))
                                        }
                                    }

                                    ColumnLayout {
                                        id: columnaConexiones
                                        width: flickConexiones.width
                                        spacing: 4

                                        Repeater {
                                            model: raiz.redConexiones
                                            delegate: Rectangle {
                                                property var conexion: modelData
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 30
                                                radius: 7
                                                color: Paleta.surfaceContainer

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 8
                                                    anchors.rightMargin: 8
                                                    spacing: 6

                                                    Rectangle {
                                                        width: 8
                                                        height: 8
                                                        radius: 4
                                                        color: conexion.activo ? Paleta.primary : Paleta.outlineVariant
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        spacing: 0
                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: conexion.nombre
                                                            color: Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }
                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: conexion.etiqueta + (conexion.dispositivo !== "" ? " · " + conexion.dispositivo : "")
                                                            color: Paleta.onSurfaceVariant
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(8)
                                                            elide: Text.ElideRight
                                                        }
                                                    }

                                                    Rectangle {
                                                        width: 70
                                                        height: 22
                                                        radius: 7
                                                        color: areaConexionBtn.containsMouse ? Paleta.panelAlto : "transparent"
                                                        border.width: 1
                                                        border.color: areaConexionBtn.containsMouse
                                                                      ? (conexion.activo ? Paleta.error : Paleta.primary)
                                                                      : Paleta.outlineVariant
                                                        Text {
                                                            anchors.centerIn: parent
                                                            text: conexion.activo ? "Desactivar" : "Activar"
                                                            color: areaConexionBtn.containsMouse && conexion.activo ? Paleta.error : Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(8)
                                                            font.bold: true
                                                        }
                                                        MouseArea {
                                                            id: areaConexionBtn
                                                            anchors.fill: parent
                                                            hoverEnabled: true
                                                            onClicked: raiz.accionConexion(conexion, !conexion.activo)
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
            }

            // ---------- Vista de notificaciones (historial de mako) ----------
            Rectangle {
                visible: raiz.vista === "notificaciones"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            wrapMode: Text.WordWrap
                            text: raiz.cargandoNotif
                                  ? "Cargando notificaciones…"
                                  : (raiz.notificaciones.length === 0
                                     ? "No hay notificaciones en el historial."
                                     : (raiz.notificaciones.length + (raiz.notificaciones.length === 1 ? " notificación" : " notificaciones")
                                        + " en el historial"
                                        + (raiz.notifActivas > 0 ? " · " + raiz.notifActivas + " visible(s) ahora" : "")))
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                        }

                        Rectangle {
                            width: 112
                            height: 32
                            radius: 9
                            color: areaRefrescarNotif.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaRefrescarNotif.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: raiz.cargandoNotif ? "Cargando…" : "Actualizar"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaRefrescarNotif
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cargarNotificaciones()
                            }
                        }

                        Rectangle {
                            width: 142
                            height: 32
                            radius: 9
                            opacity: raiz.notifActivas > 0 ? 1.0 : 0.55
                            color: areaDescartarNotif.containsMouse ? Paleta.acentoSuave : "transparent"
                            border.width: 1
                            border.color: areaDescartarNotif.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Descartar visibles"
                                color: areaDescartarNotif.containsMouse ? Paleta.primary : Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaDescartarNotif
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.descartarNotificaciones()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        visible: raiz.mensajeNotif !== ""
                        text: raiz.mensajeNotif
                        color: raiz.mensajeNotif.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(11)
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        clip: true

                        Flickable {
                            id: flickNotif
                            anchors.fill: parent
                            anchors.rightMargin: 10
                            contentWidth: width
                            contentHeight: columnaNotif.height + 4
                            clip: true
                            boundsBehavior: Flickable.StopAtBounds
                            flickableDirection: Flickable.VerticalFlick
                            WheelHandler {
                                onWheel: (event) => {
                                    var maxY = flickNotif.contentHeight - flickNotif.height
                                    if (maxY > 0)
                                        flickNotif.contentY = Math.max(0, Math.min(maxY, flickNotif.contentY - event.angleDelta.y * 0.5))
                                }
                            }

                            ColumnLayout {
                                id: columnaNotif
                                width: flickNotif.width
                                spacing: 8

                                Repeater {
                                    model: raiz.notificaciones
                                    delegate: Rectangle {
                                        id: tarjetaNotif
                                        property var n: modelData
                                        property bool esVisible: n.visible === true
                                        property string cuerpo: n.body ? String(n.body) : ""
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: Math.max(64, colNotifTexto.implicitHeight + 24)
                                        radius: 12
                                        color: Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: esVisible ? Paleta.primary : Paleta.outlineVariant

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 12
                                            spacing: 12

                                            ColumnLayout {
                                                id: colNotifTexto
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 3

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    spacing: 8

                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        elide: Text.ElideRight
                                                        text: (tarjetaNotif.esVisible ? "󰂚  " : "󰋚  ")
                                                              + (tarjetaNotif.n.app_name !== "" ? tarjetaNotif.n.app_name : "Notificación")
                                                        color: Paleta.primary
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(10)
                                                        font.bold: true
                                                    }

                                                    Rectangle {
                                                        visible: tarjetaNotif.esVisible
                                                        Layout.preferredWidth: textoEstadoNotif.implicitWidth + 14
                                                        Layout.preferredHeight: 19
                                                        radius: 6
                                                        color: Paleta.acentoSuave
                                                        border.width: 1
                                                        border.color: Paleta.primary
                                                        Text {
                                                            id: textoEstadoNotif
                                                            anchors.centerIn: parent
                                                            text: "visible"
                                                            color: Paleta.primary
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(8)
                                                            font.bold: true
                                                        }
                                                    }

                                                    Rectangle {
                                                        visible: tarjetaNotif.n.urgency === "critical" || tarjetaNotif.n.urgency === "low"
                                                        Layout.preferredWidth: textoUrgenciaNotif.implicitWidth + 14
                                                        Layout.preferredHeight: 19
                                                        radius: 6
                                                        color: "transparent"
                                                        border.width: 1
                                                        border.color: tarjetaNotif.n.urgency === "critical" ? Paleta.error : Paleta.outlineVariant
                                                        Text {
                                                            id: textoUrgenciaNotif
                                                            anchors.centerIn: parent
                                                            text: tarjetaNotif.n.urgency === "critical" ? "crítica" : "baja"
                                                            color: tarjetaNotif.n.urgency === "critical" ? Paleta.error : Paleta.onSurfaceVariant
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(8)
                                                            font.bold: true
                                                        }
                                                    }
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: tarjetaNotif.n.summary !== "" ? tarjetaNotif.n.summary : "(sin título)"
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(12)
                                                    font.bold: true
                                                    wrapMode: Text.WordWrap
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    visible: tarjetaNotif.cuerpo !== ""
                                                    text: tarjetaNotif.cuerpo
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    wrapMode: Text.WordWrap
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 72
                                                Layout.preferredHeight: 28
                                                Layout.alignment: Qt.AlignTop
                                                radius: 8
                                                color: areaCopiarNotif.containsMouse ? Paleta.panelAlto : "transparent"
                                                border.width: 1
                                                border.color: areaCopiarNotif.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "Copiar"
                                                    color: areaCopiarNotif.containsMouse ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(9)
                                                    font.bold: true
                                                }
                                                MouseArea {
                                                    id: areaCopiarNotif
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.copiarNotificacion(tarjetaNotif.n.id)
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
                            visible: !raiz.cargandoNotif && raiz.notificaciones.length === 0
                            text: "No hay notificaciones en el historial"
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(12)
                        }

                        Rectangle {
                            visible: flickNotif.contentHeight > flickNotif.height + 2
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
                                height: Math.max(36, parent.height * flickNotif.visibleArea.heightRatio)
                                y: Math.max(0, Math.min(parent.height - height, flickNotif.visibleArea.yPosition * flickNotif.height))
                            }
                        }
                    }
                }
            }

            // ---------- Vista de temas y colores ----------
            Rectangle {
                visible: raiz.vista === "temas"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            spacing: 2

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Elige un fondo de pantalla y cómo matugen genera la paleta. El tema se aplica a Waybar, wofi, mako, bordes de Hyprland, hyprlock y los tres paneles de Quickshell."
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                wrapMode: Text.WordWrap
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                visible: raiz.mensajeTema !== ""
                                text: raiz.mensajeTema
                                color: raiz.mensajeTema.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                                elide: Text.ElideRight
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        spacing: 14

                        // ----- Columna izquierda: fondos disponibles -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: 590
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Text {
                                    text: "FONDO DE PANTALLA"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                Item { Layout.fillWidth: true }

                                Rectangle {
                                    width: 148
                                    height: 30
                                    radius: 9
                                    color: areaImportarFondos.containsMouse ? Paleta.acentoSuave : "transparent"
                                    border.width: 1
                                    border.color: areaImportarFondos.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                    opacity: raiz.importandoTema ? 0.6 : 1.0

                                    Text {
                                        anchors.centerIn: parent
                                        text: raiz.importandoTema ? "Importando…" : "󰐕  Importar fondos"
                                        color: areaImportarFondos.containsMouse ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: areaImportarFondos
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !raiz.importandoTema
                                        onClicked: raiz.importarFondos()
                                    }
                                }
                            }

                            Item {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.fillHeight: true
                                clip: true

                                Flickable {
                                    id: flickTemas
                                    anchors.fill: parent
                                    anchors.rightMargin: 10
                                    contentWidth: width
                                    contentHeight: flujoTemas.height + 4
                                    clip: true
                                    boundsBehavior: Flickable.StopAtBounds
                                    flickableDirection: Flickable.VerticalFlick
                                    WheelHandler {
                                        onWheel: (event) => {
                                            var maxY = flickTemas.contentHeight - flickTemas.height
                                            if (maxY > 0)
                                                flickTemas.contentY = Math.max(0, Math.min(maxY, flickTemas.contentY - event.angleDelta.y * 0.5))
                                        }
                                    }

                                    Flow {
                                        id: flujoTemas
                                        width: flickTemas.width
                                        spacing: 8

                                        Repeater {
                                            model: raiz.temasFondos
                                            delegate: Rectangle {
                                                id: tarjetaFondo
                                                property string ruta: modelData
                                                property bool seleccionado: raiz.temaSeleccionado === ruta
                                                property bool actual: raiz.temasActual === ruta
                                                width: (flujoTemas.width - flujoTemas.spacing) / 2
                                                height: 162
                                                radius: 11
                                                color: Paleta.surfaceContainer
                                                border.width: 1
                                                border.color: seleccionado
                                                             ? Paleta.primary
                                                             : (areaFondo.containsMouse ? Paleta.borde : Paleta.outlineVariant)
                                                clip: true

                                                Image {
                                                    anchors.top: parent.top
                                                    anchors.left: parent.left
                                                    anchors.right: parent.right
                                                    height: parent.height - 28
                                                    source: raiz.urlArchivo(tarjetaFondo.ruta)
                                                    fillMode: Image.PreserveAspectCrop
                                                    asynchronous: true
                                                    sourceSize.width: 300
                                                    sourceSize.height: 150
                                                    clip: true
                                                }

                                                Rectangle {
                                                    anchors.bottom: parent.bottom
                                                    anchors.left: parent.left
                                                    anchors.right: parent.right
                                                    height: 28
                                                    color: seleccionado ? Paleta.acentoSuave : Paleta.panel

                                                    Text {
                                                        anchors.left: parent.left
                                                        anchors.leftMargin: 8
                                                        anchors.right: parent.right
                                                        anchors.rightMargin: 8
                                                        anchors.verticalCenter: parent.verticalCenter
                                                        text: tarjetaFondo.ruta.split("/").pop().replace(/\.[^.]+$/, "")
                                                        color: tarjetaFondo.seleccionado ? Paleta.primary : Paleta.onSurface
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(10)
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                Rectangle {
                                                    visible: tarjetaFondo.actual
                                                    anchors.top: parent.top
                                                    anchors.right: parent.right
                                                    anchors.margins: 7
                                                    width: textoActualFondo.implicitWidth + 14
                                                    height: 20
                                                    radius: 7
                                                    color: "#cc0a0f12"
                                                    border.width: 1
                                                    border.color: Paleta.primary

                                                    Text {
                                                        id: textoActualFondo
                                                        anchors.centerIn: parent
                                                        text: "● actual"
                                                        color: Paleta.primary
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(8)
                                                        font.bold: true
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaFondo
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.seleccionarTemaFondo(tarjetaFondo.ruta)
                                                }
                                            }
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: !raiz.cargandoTemas && raiz.temasFondos.length === 0
                                    text: "No hay fondos en @PICTURES@/fondos"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                }

                                Rectangle {
                                    visible: flickTemas.contentHeight > flickTemas.height + 2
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
                                        height: Math.max(36, parent.height * flickTemas.visibleArea.heightRatio)
                                        y: Math.max(0, Math.min(parent.height - height, flickTemas.visibleArea.yPosition * flickTemas.height))
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: (mouse) => {
                                            var maxY = flickTemas.contentHeight - flickTemas.height
                                            if (maxY > 0)
                                                flickTemas.contentY = Math.max(0, Math.min(maxY, (mouse.y / parent.height) * maxY))
                                        }
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Pulsa «Importar fondos» para copiar imágenes (PNG, JPG, WEBP o BMP) a tu carpeta de fondos (@PICTURES@/fondos); también puedes añadirlas a mano y aparecerán aquí."
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(9)
                                wrapMode: Text.WordWrap
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 118
                                radius: 12
                                color: Paleta.surfaceContainer
                                border.width: 1
                                border.color: raiz.rotacionActiva ? Paleta.primary : Paleta.outlineVariant

                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 8

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: "ROTACIÓN AUTOMÁTICA"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(11)
                                            font.bold: true
                                            font.letterSpacing: 1.2
                                            elide: Text.ElideRight
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 136
                                            Layout.preferredHeight: 28
                                            radius: 9
                                            color: raiz.rotacionActiva ? Paleta.acentoSuave : (areaRotacionToggle.containsMouse ? Paleta.panelAlto : "transparent")
                                            border.width: 1
                                            border.color: (raiz.rotacionActiva || areaRotacionToggle.containsMouse) ? Paleta.primary : Paleta.outlineVariant
                                            opacity: raiz.rotacionOcupada ? 0.6 : 1.0

                                            Text {
                                                anchors.centerIn: parent
                                                text: raiz.rotacionActiva ? "󰑎  Activada" : "󰑎  Desactivada"
                                                color: raiz.rotacionActiva ? Paleta.primary : Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(9)
                                                font.bold: true
                                            }

                                            MouseArea {
                                                id: areaRotacionToggle
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                enabled: !raiz.rotacionOcupada
                                                onClicked: raiz.alternarRotacion()
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 4

                                        Text {
                                            text: "Cada"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 50
                                            Layout.preferredHeight: 26
                                            radius: 8
                                            color: Paleta.panel
                                            border.width: 1
                                            border.color: inputMinutosRotacion.activeFocus ? Paleta.primary : Paleta.outlineVariant

                                            TextInput {
                                                id: inputMinutosRotacion
                                                anchors.fill: parent
                                                anchors.margins: 4
                                                horizontalAlignment: TextInput.AlignHCenter
                                                verticalAlignment: TextInput.AlignVCenter
                                                text: raiz.rotacionTexto
                                                color: Paleta.onSurface
                                                selectionColor: Paleta.primary
                                                selectedTextColor: Paleta.surface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(10)
                                                font.bold: true
                                                inputMethodHints: Qt.ImhDigitsOnly
                                                validator: IntValidator { bottom: 1; top: 43200 }
                                                onTextChanged: if (raiz.rotacionTexto !== text) raiz.rotacionTexto = text
                                                onEditingFinished: raiz.fijarMinutosRotacion(text)
                                                Keys.onReturnPressed: {
                                                    raiz.fijarMinutosRotacion(text)
                                                    focus = false
                                                }
                                                Keys.onEscapePressed: {
                                                    raiz.rotacionTexto = String(raiz.rotacionMinutos)
                                                    focus = false
                                                }
                                            }
                                        }

                                        Text {
                                            text: "min"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                        }

                                        Item { Layout.fillWidth: true }

                                        Repeater {
                                            model: [
                                                { m: 5, t: "5m" },
                                                { m: 15, t: "15m" },
                                                { m: 30, t: "30m" },
                                                { m: 60, t: "1h" },
                                                { m: 120, t: "2h" },
                                                { m: 360, t: "6h" },
                                                { m: 1440, t: "24h" }
                                            ]
                                            delegate: Rectangle {
                                                property bool sel: raiz.rotacionMinutos === modelData.m
                                                Layout.preferredWidth: 29
                                                Layout.preferredHeight: 26
                                                radius: 8
                                                color: sel ? Paleta.acentoSuave : (areaPresetRotacion.containsMouse ? Paleta.panelAlto : "transparent")
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaPresetRotacion.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                                opacity: raiz.rotacionOcupada ? 0.6 : 1.0

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData.t
                                                    color: parent.sel ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    font.bold: true
                                                }

                                                MouseArea {
                                                    id: areaPresetRotacion
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    enabled: !raiz.rotacionOcupada
                                                    onClicked: raiz.fijarMinutosRotacion(modelData.m)
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: raiz.rotacionActiva
                                              ? "Cambiará al siguiente fondo cada " + raiz.rotacionMinutos + " min (con paleta Automática se regeneran los colores)."
                                              : "Elige un intervalo o pulsa «Activada» para empezar a rotar. Con paleta Automática también cambian los colores."
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(8)
                                        wrapMode: Text.WordWrap
                                    }
                                }
                            }
                        }

                        // ----- Columna derecha: esquema, modo, contraste y aplicar -----
                        Rectangle {
                            Layout.preferredWidth: 360
                            Layout.fillHeight: true
                            radius: 12
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 8

                                Text {
                                    text: "TIPO DE PALETA"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 6

                                    Rectangle {
                                        property bool sel: raiz.paletaSeleccionada === "auto"
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 28
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaTipoAuto.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaTipoAuto.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Automática"
                                            color: parent.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaTipoAuto
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.seleccionarTemaPaleta("auto")
                                        }
                                    }

                                    Rectangle {
                                        property bool sel: raiz.paletaSeleccionada !== "auto"
                                                  && raiz.paletaSeleccionada !== "personalizada"
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 28
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaTipoFamoso.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaTipoFamoso.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Famosos"
                                            color: parent.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaTipoFamoso
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: {
                                                if (raiz.paletaSeleccionada === "auto"
                                                        || raiz.paletaSeleccionada === "personalizada")
                                                    raiz.seleccionarTemaPaleta(raiz.temasPaletas.length > 0 ? raiz.temasPaletas[0].id : "auto")
                                            }
                                        }
                                    }

                                    Rectangle {
                                        property bool sel: raiz.paletaSeleccionada === "personalizada"
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 28
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaTipoPersonalizada.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaTipoPersonalizada.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Personalizada"
                                            color: parent.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaTipoPersonalizada
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.seleccionarTemaPaleta("personalizada")
                                        }
                                    }
                                }

                                ColumnLayout {
                                    visible: raiz.paletaSeleccionada === "auto"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.topMargin: 2
                                        text: "ESQUEMA DE COLOR"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }

                                    Flow {
                                        id: flujoEsquemas
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: implicitHeight
                                        spacing: 6

                                        Repeater {
                                            model: raiz.temasEsquemas
                                            delegate: Rectangle {
                                                id: chipEsquema
                                                property bool sel: raiz.esquemaSeleccionado === modelData[0]
                                                width: (flujoEsquemas.width - flujoEsquemas.spacing) / 2
                                                height: 28
                                                radius: 8
                                                color: sel ? Paleta.acentoSuave : (areaEsquema.containsMouse ? Paleta.panelAlto : "transparent")
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaEsquema.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                Text {
                                                    anchors.centerIn: parent
                                                    width: parent.width - 12
                                                    horizontalAlignment: Text.AlignHCenter
                                                    elide: Text.ElideRight
                                                    text: modelData[1]
                                                    color: chipEsquema.sel ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(9)
                                                    font.bold: true
                                                }

                                                MouseArea {
                                                    id: areaEsquema
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.seleccionarTemaEsquema(modelData[0])
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.topMargin: 2
                                        text: "MODO"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 6

                                        Repeater {
                                            model: raiz.temasModos
                                            delegate: Rectangle {
                                                id: chipModo
                                                property bool sel: raiz.modoSeleccionado === modelData[0]
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 28
                                                radius: 8
                                                color: sel ? Paleta.acentoSuave : (areaModo.containsMouse ? Paleta.panelAlto : "transparent")
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaModo.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: modelData[1]
                                                    color: chipModo.sel ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(9)
                                                    font.bold: true
                                                }

                                                MouseArea {
                                                    id: areaModo
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.seleccionarTemaModo(modelData[0])
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.topMargin: 2
                                        text: "CONTRASTE"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 8

                                        Text {
                                            text: "Mínimo"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(8)
                                        }

                                        Deslizador {
                                            id: sliderContraste
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            from: -1
                                            to: 1
                                            stepSize: 0.1
                                            value: raiz.contrasteSeleccionado
                                            onValueChanged: {
                                                var v = Math.round(value * 10) / 10
                                                if (Math.abs(raiz.contrasteSeleccionado - v) > 0.0001)
                                                    raiz.contrasteSeleccionado = v
                                            }
                                        }

                                        Text {
                                            text: "Máximo"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(8)
                                        }

                                        Text {
                                            Layout.preferredWidth: 40
                                            horizontalAlignment: Text.AlignRight
                                            text: (raiz.contrasteSeleccionado > 0 ? "+" : "") + Number(raiz.contrasteSeleccionado).toFixed(1)
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                    }
                                }

                                ColumnLayout {
                                    visible: raiz.paletaSeleccionada === "personalizada"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.topMargin: 2
                                        text: "PALETA PERSONALIZADA"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: "Usa tu propia paleta de 15 colores. Puedes editar cada rol en el módulo Colores y aplicar los cambios a Waybar, wofi, mako, bordes, hyprlock y Quickshell."
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
                                        wrapMode: Text.WordWrap
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 34
                                        radius: 9
                                        color: areaEditarColoresTema.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                                        border.width: 1
                                        border.color: areaEditarColoresTema.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰏘  Editar colores personalizados"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaEditarColoresTema
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.abrirColores()
                                        }
                                    }
                                }

                                ColumnLayout {
                                    visible: raiz.paletaSeleccionada !== "auto"
                                             && raiz.paletaSeleccionada !== "personalizada"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 6

                                    Text {
                                        Layout.topMargin: 2
                                        text: "TEMAS FAMOSOS (paleta fija)"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }

                                    Flow {
                                        id: flujoPaletas
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: implicitHeight
                                        spacing: 6

                                        Repeater {
                                            model: raiz.temasPaletas
                                            delegate: Rectangle {
                                                id: tarjetaPaleta
                                                property var paleta: modelData
                                                property bool sel: raiz.paletaSeleccionada === paleta.id
                                                width: (flujoPaletas.width - flujoPaletas.spacing) / 2
                                                height: 32
                                                radius: 8
                                                color: sel ? Paleta.acentoSuave : (areaPaleta.containsMouse ? Paleta.panelAlto : "transparent")
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaPaleta.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.leftMargin: 7
                                                    anchors.rightMargin: 7
                                                    spacing: 5

                                                    Row {
                                                        spacing: 2
                                                        Repeater {
                                                            model: 4
                                                            delegate: Rectangle {
                                                                width: 8
                                                                height: 8
                                                                radius: 4
                                                                color: tarjetaPaleta.paleta && tarjetaPaleta.paleta.colores
                                                                       ? tarjetaPaleta.paleta.colores[index]
                                                                       : Paleta.primary
                                                            }
                                                        }
                                                    }

                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        text: tarjetaPaleta.paleta.nombre
                                                        color: tarjetaPaleta.sel ? Paleta.primary : Paleta.onSurface
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(8)
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaPaleta
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.seleccionarTemaPaleta(tarjetaPaleta.paleta.id)
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: "Paletas de los temas más populares de Hyprland y editores. La paleta manda sobre el esquema/modo/contraste automático; el fondo se aplica igualmente."
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
                                        wrapMode: Text.WordWrap
                                    }
                                }

                                Text {
                                    Layout.topMargin: 2
                                    text: "PALETA ACTUAL"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Repeater {
                                        model: 5
                                        delegate: Rectangle {
                                            Layout.preferredWidth: 34
                                            Layout.preferredHeight: 34
                                            radius: 9
                                            color: raiz.colorVistaPrevia(index)
                                            border.width: 1
                                            border.color: Paleta.outlineVariant
                                        }
                                    }

                                    Item { Layout.fillWidth: true }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: "Al aplicar, hyprpaper cambia el fondo y matugen regenera Waybar, wofi, mako, bordes de Hyprland, hyprlock y los paneles. El panel se reiniciará para cargar la paleta nueva."
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 38
                                    radius: 10
                                    color: raiz.aplicandoTema
                                           ? Paleta.panel
                                           : (areaAplicarTema.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto)
                                    border.width: 1
                                    border.color: (raiz.aplicandoTema || areaAplicarTema.containsMouse || raiz.temaSeleccionado !== "")
                                                  ? Paleta.primary
                                                  : Paleta.outlineVariant
                                    opacity: raiz.aplicandoTema ? 0.65 : 1.0

                                    Text {
                                        anchors.centerIn: parent
                                        text: raiz.aplicandoTema ? "Aplicando tema…" : "󰏘  Aplicar tema"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: areaAplicarTema
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !raiz.aplicandoTema
                                        onClicked: raiz.aplicarTema()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // ---------- Vista de colores personalizados ----------
            Rectangle {
                visible: raiz.vista === "colores"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "Elige un rol y ajusta su color con los deslizadores RGB o el código hexadecimal. Al aplicar, la paleta se guarda como «Personalizada» y matugen regenera Waybar, wofi, mako, bordes de Hyprland, hyprlock y Quickshell."
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            wrapMode: Text.WordWrap
                        }

                        Text {
                            visible: raiz.mensajeColores !== ""
                            Layout.preferredWidth: 260
                            Layout.maximumWidth: 320
                            horizontalAlignment: Text.AlignRight
                            text: raiz.mensajeColores
                            color: raiz.mensajeColores.indexOf("Error") === 0
                                   || raiz.mensajeColores.indexOf("Color no válido") === 0
                                   ? Paleta.error : Paleta.primary
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(10)
                            font.bold: true
                            wrapMode: Text.WordWrap
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        spacing: 14

                        // Lista de roles de la paleta
                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredWidth: 440
                            Layout.fillHeight: true
                            radius: 12
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 12
                                spacing: 8

                                Text {
                                    text: "ROLES DE LA PALETA"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                Item {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.fillHeight: true

                                    Flickable {
                                        id: flickColores
                                        anchors.fill: parent
                                        clip: true
                                        contentWidth: width
                                        contentHeight: flowRoles.height + 4
                                        boundsBehavior: Flickable.StopAtBounds
                                        flickableDirection: Flickable.VerticalFlick
                                        WheelHandler {
                                            onWheel: (event) => {
                                                var maxY = flickColores.contentHeight - flickColores.height
                                                if (maxY > 0)
                                                    flickColores.contentY = Math.max(0, Math.min(maxY, flickColores.contentY - event.angleDelta.y * 0.5))
                                            }
                                        }

                                        Flow {
                                            id: flowRoles
                                            width: flickColores.width
                                            spacing: 6

                                            Repeater {
                                                model: raiz.rolesPaleta
                                                delegate: Rectangle {
                                                    id: chipColorRol
                                                    property string rol: modelData[0]
                                                    property string etiqueta: modelData[1]
                                                    property string valor: raiz.coloresDraft[chipColorRol.rol] || "#000000"
                                                    property bool sel: raiz.colorSeleccionado === chipColorRol.rol
                                                    width: (flowRoles.width - flowRoles.spacing) / 2
                                                    height: 38
                                                    radius: 9
                                                    color: sel ? Paleta.acentoSuave : (areaColorRol.containsMouse ? Paleta.panelAlto : "transparent")
                                                    border.width: 1
                                                    border.color: sel ? Paleta.primary : (areaColorRol.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                    RowLayout {
                                                        anchors.fill: parent
                                                        anchors.margins: 6
                                                        spacing: 7

                                                        Rectangle {
                                                            Layout.preferredWidth: 20
                                                            Layout.preferredHeight: 20
                                                            radius: 6
                                                            color: chipColorRol.valor
                                                            border.width: 1
                                                            border.color: Paleta.outlineVariant
                                                        }

                                                        ColumnLayout {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            spacing: 0

                                                            Text {
                                                                Layout.fillWidth: true
                                                                Layout.minimumWidth: 0
                                                                text: chipColorRol.etiqueta
                                                                color: chipColorRol.sel ? Paleta.primary : Paleta.onSurface
                                                                font.family: raiz.fuenteUI
                                                                font.pixelSize: raiz.fs(9)
                                                                font.bold: true
                                                                elide: Text.ElideRight
                                                            }
                                                            Text {
                                                                Layout.fillWidth: true
                                                                Layout.minimumWidth: 0
                                                                text: chipColorRol.valor.toUpperCase()
                                                                color: Paleta.onSurfaceVariant
                                                                font.family: raiz.fuenteUI
                                                                font.pixelSize: raiz.fs(8)
                                                                elide: Text.ElideRight
                                                            }
                                                        }
                                                    }

                                                    MouseArea {
                                                        id: areaColorRol
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        onClicked: raiz.seleccionarColor(chipColorRol.rol)
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: "MIS TEMAS GUARDADOS"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                    font.letterSpacing: 1.0
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 6

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 30
                                        radius: 8
                                        color: Paleta.panel
                                        border.width: 1
                                        border.color: inputNombreTema.activeFocus ? Paleta.primary : Paleta.outlineVariant

                                        TextInput {
                                            id: inputNombreTema
                                            anchors.fill: parent
                                            anchors.margins: 7
                                            verticalAlignment: TextInput.AlignVCenter
                                            text: raiz.nombreTemaNuevo
                                            color: Paleta.onSurface
                                            selectionColor: Paleta.primary
                                            selectedTextColor: Paleta.surface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            selectByMouse: true
                                            clip: true
                                            onTextChanged: if (raiz.nombreTemaNuevo !== text) raiz.nombreTemaNuevo = text
                                            onAccepted: raiz.guardarTemaActual()
                                            Keys.onReturnPressed: {
                                                raiz.guardarTemaActual()
                                                focus = false
                                            }
                                        }

                                        Text {
                                            visible: raiz.nombreTemaNuevo === "" && !inputNombreTema.activeFocus
                                            anchors.left: parent.left
                                            anchors.leftMargin: 8
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: "Nombre del tema…"
                                            color: Paleta.onSurfaceVariant
                                            opacity: 0.65
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 94
                                        Layout.preferredHeight: 30
                                        radius: 8
                                        color: areaGuardarTema.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                                        border.width: 1
                                        border.color: areaGuardarTema.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰆓  Guardar tema"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(8)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaGuardarTema
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.guardarTemaActual()
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 84
                                    radius: 8
                                    color: Paleta.panel
                                    border.width: 1
                                    border.color: Paleta.outlineVariant
                                    clip: true

                                    Flickable {
                                        id: flickTemasGuardados
                                        anchors.fill: parent
                                        anchors.margins: 5
                                        clip: true
                                        contentWidth: width
                                        contentHeight: colTemasGuardados.height
                                        boundsBehavior: Flickable.StopAtBounds
                                        flickableDirection: Flickable.VerticalFlick
                                        WheelHandler {
                                            onWheel: (event) => {
                                                var maxY = flickTemasGuardados.contentHeight - flickTemasGuardados.height
                                                if (maxY > 0)
                                                    flickTemasGuardados.contentY = Math.max(0, Math.min(maxY, flickTemasGuardados.contentY - event.angleDelta.y * 0.5))
                                            }
                                        }

                                        Column {
                                            id: colTemasGuardados
                                            width: flickTemasGuardados.width
                                            spacing: 4

                                            Repeater {
                                                model: raiz.temasGuardados
                                                delegate: Rectangle {
                                                    id: filaTemaGuardado
                                                    property var tema: modelData
                                                    property var cols: tema && tema.colores ? tema.colores : ({})
                                                    width: parent.width
                                                    height: 28
                                                    radius: 6
                                                    color: areaTemaGuardado.containsMouse ? Paleta.acentoSuave : "transparent"
                                                    border.width: 1
                                                    border.color: areaTemaGuardado.containsMouse ? Paleta.primary : Paleta.outlineVariant

                                                    RowLayout {
                                                        anchors.fill: parent
                                                        anchors.leftMargin: 5
                                                        anchors.rightMargin: 4
                                                        spacing: 4

                                                        Row {
                                                            spacing: 2
                                                            Repeater {
                                                                model: ["primary", "secondary", "tertiary", "surface_container"]
                                                                delegate: Rectangle {
                                                                    width: 9
                                                                    height: 9
                                                                    radius: 3
                                                                    color: filaTemaGuardado.cols[modelData] || "#000000"
                                                                    border.width: 1
                                                                    border.color: Paleta.outlineVariant
                                                                }
                                                            }
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: filaTemaGuardado.tema ? filaTemaGuardado.tema.nombre : ""
                                                            color: Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(8)
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }

                                                        Rectangle {
                                                            Layout.preferredWidth: 36
                                                            Layout.preferredHeight: 20
                                                            radius: 5
                                                            color: areaUsarTema.containsMouse ? Paleta.primary : Paleta.panelAlto
                                                            border.width: 1
                                                            border.color: areaUsarTema.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                                            Text {
                                                                anchors.centerIn: parent
                                                                text: "Usar"
                                                                color: areaUsarTema.containsMouse ? Paleta.onPrimary : Paleta.onSurface
                                                                font.family: raiz.fuenteUI
                                                                font.pixelSize: raiz.fs(7)
                                                                font.bold: true
                                                            }
                                                            MouseArea {
                                                                id: areaUsarTema
                                                                anchors.fill: parent
                                                                hoverEnabled: true
                                                                onClicked: raiz.usarTemaGuardado(filaTemaGuardado.tema.nombre)
                                                            }
                                                        }

                                                        Rectangle {
                                                            Layout.preferredWidth: 40
                                                            Layout.preferredHeight: 20
                                                            radius: 5
                                                            color: areaBorrarTema.containsMouse ? Paleta.errorFondo : "transparent"
                                                            border.width: 1
                                                            border.color: areaBorrarTema.containsMouse ? Paleta.error : Paleta.outlineVariant
                                                            Text {
                                                                anchors.centerIn: parent
                                                                text: "Borrar"
                                                                color: Paleta.error
                                                                font.family: raiz.fuenteUI
                                                                font.pixelSize: raiz.fs(7)
                                                                font.bold: true
                                                            }
                                                            MouseArea {
                                                                id: areaBorrarTema
                                                                anchors.fill: parent
                                                                hoverEnabled: true
                                                                onClicked: raiz.borrarTemaGuardado(filaTemaGuardado.tema.nombre)
                                                            }
                                                        }
                                                    }

                                                    MouseArea {
                                                        id: areaTemaGuardado
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        acceptedButtons: Qt.NoButton
                                                    }
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        visible: raiz.temasGuardados.length === 0
                                        anchors.centerIn: parent
                                        text: "Aún no hay temas guardados; escribe un nombre y pulsa Guardar tema"
                                        color: Paleta.onSurfaceVariant
                                        opacity: 0.7
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(8)
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 6

                                    Text {
                                        text: "Vista previa"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
                                    }
                                    Repeater {
                                        model: 5
                                        delegate: Rectangle {
                                            Layout.preferredWidth: 22
                                            Layout.preferredHeight: 22
                                            radius: 6
                                            color: raiz.coloresDraft[raiz.colorOrdenVista(index)] || "#000000"
                                            border.width: 1
                                            border.color: Paleta.outlineVariant
                                        }
                                    }
                                    Item { Layout.fillWidth: true }
                                }
                            }
                        }

                        // Editor del color seleccionado
                        Rectangle {
                            Layout.preferredWidth: 330
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            radius: 12
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 14
                                spacing: 10

                                Text {
                                    text: "EDITAR COLOR"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: raiz.etiquetaColor(raiz.colorSeleccionado) + "  (" + raiz.colorSeleccionado + ")"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: raiz.hexColor.toUpperCase()
                                        color: Paleta.primary
                                        font.family: "JetBrainsMono Nerd Font"
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 92
                                    radius: 10
                                    color: raiz.hexColor
                                    border.width: 1
                                    border.color: Paleta.outlineVariant
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        text: "Hex"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    Rectangle {
                                        Layout.preferredWidth: 120
                                        Layout.preferredHeight: 32
                                        radius: 8
                                        color: Paleta.panel
                                        border.width: 1
                                        border.color: raiz.hexValido(raiz.hexTexto) ? Paleta.outlineVariant : Paleta.error
                                        TextInput {
                                            anchors.fill: parent
                                            anchors.margins: 7
                                            verticalAlignment: TextInput.AlignVCenter
                                            horizontalAlignment: TextInput.AlignHCenter
                                            text: raiz.hexTexto
                                            color: Paleta.onSurface
                                            selectionColor: Paleta.primary
                                            selectedTextColor: Paleta.surface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: raiz.fs(11)
                                            font.bold: true
                                            selectByMouse: true
                                            onTextChanged: {
                                                if (raiz.hexTexto !== text)
                                                    raiz.hexTexto = text
                                                if (raiz.hexValido(text))
                                                    raiz.actualizarHexEnVivo(text)
                                            }
                                            onEditingFinished: raiz.fijarHexColor(text)
                                            Keys.onReturnPressed: {
                                                raiz.fijarHexColor(text)
                                                focus = false
                                            }
                                            Keys.onEscapePressed: {
                                                raiz.cargarSlidersColor(raiz.colorSeleccionado)
                                                focus = false
                                            }
                                        }
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        text: "Formato #RRGGBB · Enter para aplicar"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(8)
                                        elide: Text.ElideRight
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.preferredWidth: 16
                                        text: "R"
                                        color: Paleta.error
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    Deslizador {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: 0
                                        to: 255
                                        stepSize: 1
                                        value: raiz.colorR
                                        onValueChanged: {
                                            if (raiz.cargandoColor)
                                                return
                                            var v = Math.round(value)
                                            if (v !== raiz.colorR) {
                                                raiz.colorR = v
                                                raiz.cambiarSliderColor()
                                            }
                                        }
                                    }
                                    Text {
                                        Layout.preferredWidth: 30
                                        horizontalAlignment: Text.AlignRight
                                        text: String(raiz.colorR)
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.preferredWidth: 16
                                        text: "G"
                                        color: Paleta.secondary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    Deslizador {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: 0
                                        to: 255
                                        stepSize: 1
                                        value: raiz.colorG
                                        onValueChanged: {
                                            if (raiz.cargandoColor)
                                                return
                                            var v = Math.round(value)
                                            if (v !== raiz.colorG) {
                                                raiz.colorG = v
                                                raiz.cambiarSliderColor()
                                            }
                                        }
                                    }
                                    Text {
                                        Layout.preferredWidth: 30
                                        horizontalAlignment: Text.AlignRight
                                        text: String(raiz.colorG)
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.preferredWidth: 16
                                        text: "B"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    Deslizador {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: 0
                                        to: 255
                                        stepSize: 1
                                        value: raiz.colorB
                                        onValueChanged: {
                                            if (raiz.cargandoColor)
                                                return
                                            var v = Math.round(value)
                                            if (v !== raiz.colorB) {
                                                raiz.colorB = v
                                                raiz.cambiarSliderColor()
                                            }
                                        }
                                    }
                                    Text {
                                        Layout.preferredWidth: 30
                                        horizontalAlignment: Text.AlignRight
                                        text: String(raiz.colorB)
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                Text {
                                    text: "VISTA PREVIA EN VIVO (sin aplicar)"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 0.8
                                }

                                Rectangle {
                                    id: vistaPreviaViva
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 174
                                    radius: 10
                                    color: raiz.colorDraft("surface", Paleta.surface)
                                    border.width: 1
                                    border.color: raiz.colorDraft("outline_variant", Paleta.outlineVariant)
                                    clip: true

                                    // Mini barra superior
                                    Rectangle {
                                        x: 6
                                        y: 6
                                        width: parent.width - 12
                                        height: 26
                                        radius: 8
                                        color: raiz.colorDraft("surface_container_lowest", Paleta.surfaceLowest)
                                        border.width: 1
                                        border.color: raiz.colorDraft("outline_variant", Paleta.outlineVariant)

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 5
                                            anchors.rightMargin: 6
                                            spacing: 4

                                            Rectangle {
                                                Layout.preferredWidth: 10
                                                Layout.preferredHeight: 10
                                                radius: 5
                                                color: raiz.colorDraft("primary", Paleta.primary)
                                            }
                                            Rectangle {
                                                Layout.preferredWidth: 24
                                                Layout.preferredHeight: 16
                                                radius: 6
                                                gradient: Gradient {
                                                    GradientStop { position: 0.0; color: raiz.colorDraft("primary", Paleta.primary) }
                                                    GradientStop { position: 1.0; color: raiz.colorDraft("tertiary", Paleta.tertiary) }
                                                }
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: "1"
                                                    color: raiz.colorDraft("on_primary", Paleta.onPrimary)
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(7)
                                                    font.bold: true
                                                }
                                            }
                                            Text {
                                                text: "2  3"
                                                color: raiz.colorDraft("on_surface_variant", Paleta.onSurfaceVariant)
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(7)
                                                font.bold: true
                                            }
                                            Item { Layout.fillWidth: true }
                                            Text {
                                                text: "󰥔 12:30"
                                                color: raiz.colorDraft("on_surface", Paleta.onSurface)
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(7)
                                                font.bold: true
                                            }
                                        }
                                    }

                                    // Mini panel de control
                                    Rectangle {
                                        x: 10
                                        y: 38
                                        width: parent.width - 20
                                        height: 98
                                        radius: 9
                                        color: raiz.colorDraft("surface_container", Paleta.surfaceContainer)
                                        border.width: 1
                                        border.color: raiz.colorDraft("outline_variant", Paleta.outlineVariant)

                                        ColumnLayout {
                                            anchors.fill: parent
                                            anchors.margins: 8
                                            spacing: 3

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 5

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: "PANEL DE CONTROL"
                                                    color: raiz.colorDraft("primary", Paleta.primary)
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }
                                                Rectangle {
                                                    Layout.preferredWidth: 32
                                                    Layout.preferredHeight: 14
                                                    radius: 5
                                                    color: raiz.colorDraft("primary_container", Paleta.surfaceHigh)
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "PRO"
                                                        color: raiz.colorDraft("on_surface", Paleta.onSurface)
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(6)
                                                        font.bold: true
                                                    }
                                                }
                                            }

                                            Text {
                                                text: "Texto principal de ejemplo"
                                                color: raiz.colorDraft("on_surface", Paleta.onSurface)
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(8)
                                                font.bold: true
                                            }
                                            Text {
                                                text: "Texto secundario y descripciones"
                                                color: raiz.colorDraft("on_surface_variant", Paleta.onSurfaceVariant)
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(7)
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 5

                                                Rectangle {
                                                    Layout.preferredWidth: 62
                                                    Layout.preferredHeight: 19
                                                    radius: 6
                                                    color: raiz.colorDraft("primary", Paleta.primary)
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "Aplicar"
                                                        color: raiz.colorDraft("on_primary", Paleta.onPrimary)
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(7)
                                                        font.bold: true
                                                    }
                                                }
                                                Rectangle {
                                                    Layout.preferredWidth: 42
                                                    Layout.preferredHeight: 19
                                                    radius: 6
                                                    color: "transparent"
                                                    border.width: 1
                                                    border.color: raiz.colorDraft("outline", Paleta.outlineVariant)
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "Cancelar"
                                                        color: raiz.colorDraft("secondary", Paleta.secondary)
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(6)
                                                        font.bold: true
                                                    }
                                                }
                                                Rectangle {
                                                    Layout.preferredWidth: 42
                                                    Layout.preferredHeight: 19
                                                    radius: 6
                                                    color: raiz.colorDraft("error", Paleta.error)
                                                    Text {
                                                        anchors.centerIn: parent
                                                        text: "Error"
                                                        color: raiz.colorDraft("on_error", Paleta.onError)
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(6)
                                                        font.bold: true
                                                    }
                                                }
                                            }

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 5
                                                Rectangle {
                                                    Layout.preferredWidth: 8
                                                    Layout.preferredHeight: 8
                                                    radius: 4
                                                    color: raiz.colorDraft("tertiary", Paleta.tertiary)
                                                }
                                                Text {
                                                    text: "Acento terciario"
                                                    color: raiz.colorDraft("tertiary", Paleta.tertiary)
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(7)
                                                    font.bold: true
                                                }
                                                Item { Layout.fillWidth: true }
                                                Rectangle {
                                                    Layout.preferredWidth: 8
                                                    Layout.preferredHeight: 8
                                                    radius: 4
                                                    color: raiz.colorDraft("secondary", Paleta.secondary)
                                                }
                                                Text {
                                                    text: "Secundario"
                                                    color: raiz.colorDraft("secondary", Paleta.secondary)
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(7)
                                                }
                                            }
                                        }
                                    }

                                    // Notificación y campo con contorno
                                    Rectangle {
                                        x: 10
                                        y: 143
                                        width: (parent.width - 26) / 2
                                        height: 23
                                        radius: 7
                                        color: raiz.colorDraft("surface_container_high", Paleta.surfaceHigh)
                                        border.width: 1
                                        border.color: raiz.colorDraft("outline_variant", Paleta.outlineVariant)
                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰂚 Notificación"
                                            color: raiz.colorDraft("on_surface", Paleta.onSurface)
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(6)
                                            font.bold: true
                                        }
                                    }
                                    Rectangle {
                                        x: 16 + (parent.width - 26) / 2
                                        y: 143
                                        width: (parent.width - 26) / 2
                                        height: 23
                                        radius: 7
                                        color: raiz.colorDraft("surface_container_lowest", Paleta.surfaceLowest)
                                        border.width: 1
                                        border.color: raiz.colorDraft("outline", Paleta.outlineVariant)
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Campo / tooltip"
                                            color: raiz.colorDraft("on_surface_variant", Paleta.onSurfaceVariant)
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(6)
                                        }
                                    }
                                }

                                Item { Layout.fillHeight: true }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 32
                                        radius: 9
                                        color: areaCapturarColores.containsMouse ? Paleta.panelAlto : "transparent"
                                        border.width: 1
                                        border.color: areaCapturarColores.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Capturar tema actual"
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaCapturarColores
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.capturarColoresActuales()
                                        }
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 32
                                        radius: 9
                                        color: areaDescartarColores.containsMouse ? Paleta.panelAlto : "transparent"
                                        border.width: 1
                                        border.color: areaDescartarColores.containsMouse ? Paleta.primary : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Descartar cambios"
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaDescartarColores
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.restablecerColores()
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 38
                                    radius: 10
                                    color: raiz.aplicandoColores
                                           ? Paleta.panel
                                           : (areaAplicarColores.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto)
                                    border.width: 1
                                    border.color: (raiz.aplicandoColores || areaAplicarColores.containsMouse)
                                                  ? Paleta.primary : Paleta.outlineVariant
                                    opacity: raiz.aplicandoColores ? 0.65 : 1.0

                                    Text {
                                        anchors.centerIn: parent
                                        text: raiz.aplicandoColores
                                              ? "Aplicando paleta…"
                                              : "󰏘  Aplicar paleta personalizada"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }

                                    MouseArea {
                                        id: areaAplicarColores
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !raiz.aplicandoColores
                                        onClicked: raiz.aplicarPaletaPersonalizada()
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: "Al aplicar se guarda en ~/.config/hypr/paleta_personalizada.json y se marca «Personalizada» en el tema; el panel se reiniciará para cargar los colores nuevos."
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(8)
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }
                }
            }

            // ---------- Vista de ajustes visuales y de teclado ----------
            Rectangle {
                visible: raiz.vista === "ajustes"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: raiz.ajustesSeccion === "interfaz"
                                  ? "Apariencia, efectos, tipografía, distribución de ventanas, entrada y teclado. Cada cambio se guarda y se aplica al instante."
                                  : "Perfiles de escritorio y entrada, combinaciones, perfiles automáticos, barra Waybar y overview. Cada cambio se guarda y se aplica al instante."
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                            wrapMode: Text.WordWrap
                        }

                        Rectangle {
                            width: 182
                            height: 32
                            radius: 9
                            color: areaResetAjustes.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaResetAjustes.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Restablecer ajustes"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaResetAjustes
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.restablecerAjustes()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 6

                        Rectangle {
                            property bool sel: raiz.ajustesSeccion === "general"
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 32
                            radius: 9
                            color: sel ? Paleta.acentoSuave : (areaAjustesGeneral.containsMouse ? Paleta.panelAlto : "transparent")
                            border.width: 1
                            border.color: sel ? Paleta.primary : (areaAjustesGeneral.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                            Text {
                                anchors.centerIn: parent
                                text: "󰒓  Escritorio y barra"
                                color: parent.sel ? Paleta.primary : Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaAjustesGeneral
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cambiarSeccionAjustes("general")
                            }
                        }

                        Rectangle {
                            property bool sel: raiz.ajustesSeccion === "interfaz"
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 32
                            radius: 9
                            color: sel ? Paleta.acentoSuave : (areaAjustesInterfaz.containsMouse ? Paleta.panelAlto : "transparent")
                            border.width: 1
                            border.color: sel ? Paleta.primary : (areaAjustesInterfaz.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                            Text {
                                anchors.centerIn: parent
                                text: "󰌘  Interfaz, ventanas y teclado"
                                color: parent.sel ? Paleta.primary : Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaAjustesInterfaz
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cambiarSeccionAjustes("interfaz")
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        visible: raiz.mensajeAjustes !== ""
                        text: raiz.mensajeAjustes
                        color: raiz.mensajeAjustes.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(11)
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Flickable {
                        id: flickAjustes
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        contentWidth: width
                        contentHeight: colAjustesContenido.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        flickableDirection: Flickable.VerticalFlick

                        WheelHandler {
                            onWheel: (event) => {
                                var maxY = flickAjustes.contentHeight - flickAjustes.height
                                if (maxY > 0)
                                    flickAjustes.contentY = Math.max(0, Math.min(maxY, flickAjustes.contentY - event.angleDelta.y * 0.5))
                            }
                        }

                        ColumnLayout {
                            id: colAjustesContenido
                            width: flickAjustes.width
                            spacing: 10

                            // ----- Perfiles modulares: escritorio y entrada -----
                            RowLayout {
                                visible: raiz.ajustesSeccion === "general"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 14

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredWidth: 540
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Text {
                                            Layout.fillWidth: true
                                            text: "MODO DE ESCRITORIO"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(12)
                                            font.bold: true
                                            font.letterSpacing: 1.4
                                        }
                                        Text {
                                            text: "Actual: " + raiz.nombrePerfilActivo("escritorio")
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 6

                                        Repeater {
                                            model: raiz.ajustesPerfiles.escritorio
                                            delegate: Rectangle {
                                                id: tarjetaPerfilEscritorio
                                                property var perfil: modelData
                                                property bool sel: raiz.ajustesPerfilActivo && raiz.ajustesPerfilActivo.escritorio === perfil.id
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 68
                                                radius: 10
                                                color: sel ? Paleta.acentoSuave : (areaPerfilEscritorio.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer)
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaPerfilEscritorio.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                ColumnLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 9
                                                    spacing: 2
                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        text: tarjetaPerfilEscritorio.perfil.nombre
                                                        color: tarjetaPerfilEscritorio.sel ? Paleta.primary : Paleta.onSurface
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(11)
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                    }
                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        text: tarjetaPerfilEscritorio.perfil.descripcion
                                                        color: Paleta.onSurfaceVariant
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(8)
                                                        wrapMode: Text.WordWrap
                                                        maximumLineCount: 2
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaPerfilEscritorio
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.aplicarPerfil(tarjetaPerfilEscritorio.perfil.id)
                                                }
                                            }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredWidth: 450
                                    spacing: 6

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Text {
                                            Layout.fillWidth: true
                                            text: "PERFIL DE ENTRADA"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(12)
                                            font.bold: true
                                            font.letterSpacing: 1.4
                                        }
                                        Text {
                                            text: "Actual: " + raiz.nombrePerfilActivo("entrada")
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 6

                                        Repeater {
                                            model: raiz.ajustesPerfiles.entrada
                                            delegate: Rectangle {
                                                id: tarjetaPerfilEntrada
                                                property var perfil: modelData
                                                property bool sel: raiz.ajustesPerfilActivo && raiz.ajustesPerfilActivo.entrada === perfil.id
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                Layout.preferredHeight: 68
                                                radius: 10
                                                color: sel ? Paleta.acentoSuave : (areaPerfilEntrada.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer)
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaPerfilEntrada.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                                ColumnLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 9
                                                    spacing: 2
                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        text: tarjetaPerfilEntrada.perfil.nombre
                                                        color: tarjetaPerfilEntrada.sel ? Paleta.primary : Paleta.onSurface
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(11)
                                                        font.bold: true
                                                        elide: Text.ElideRight
                                                    }
                                                    Text {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        text: tarjetaPerfilEntrada.perfil.descripcion
                                                        color: Paleta.onSurfaceVariant
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(8)
                                                        wrapMode: Text.WordWrap
                                                        maximumLineCount: 2
                                                        elide: Text.ElideRight
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaPerfilEntrada
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.aplicarPerfil(tarjetaPerfilEntrada.perfil.id)
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // ----- Combinaciones rápidas (escritorio + entrada) -----
                            ColumnLayout {
                                visible: raiz.ajustesSeccion === "general"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Text {
                                        Layout.fillWidth: true
                                        text: "COMBINACIONES RÁPIDAS"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }
                                    Text {
                                        text: "Actual: " + raiz.nombrePerfilActivo("combinado")
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 6

                                    Repeater {
                                        model: raiz.ajustesPerfiles.combinados || []
                                        delegate: Rectangle {
                                            id: tarjetaCombinado
                                            property var perfil: modelData
                                            property bool sel: raiz.ajustesPerfilActivo && raiz.ajustesPerfilActivo.combinado === perfil.id
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            Layout.preferredHeight: 58
                                            radius: 10
                                            color: sel ? Paleta.acentoSuave : (areaCombinado.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer)
                                            border.width: 1
                                            border.color: sel ? Paleta.primary : (areaCombinado.containsMouse ? Paleta.primary : Paleta.outlineVariant)

                                            ColumnLayout {
                                                anchors.fill: parent
                                                anchors.margins: 9
                                                spacing: 2
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: tarjetaCombinado.perfil.nombre
                                                    color: tarjetaCombinado.sel ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(11)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: tarjetaCombinado.perfil.descripcion
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            MouseArea {
                                                id: areaCombinado
                                                anchors.fill: parent
                                                hoverEnabled: true
                                                onClicked: raiz.aplicarPerfil(tarjetaCombinado.perfil.id)
                                            }
                                        }
                                    }
                                }
                            }

                            // ----- Perfiles automáticos -----
                            ColumnLayout {
                                visible: raiz.ajustesSeccion === "general"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 6

                                Text {
                                    text: "PERFILES AUTOMÁTICOS"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Rectangle {
                                        id: tileAutoEscritorio
                                        property bool activo: raiz.ajustesAuto && raiz.ajustesAuto.escritorio === true
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 56
                                        radius: 11
                                        color: areaAutoEscritorio.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 8

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 0
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: "Escritorio automático"
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: "Batería → Rendimiento · corriente → Bonito"
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 36
                                                Layout.preferredHeight: 20
                                                radius: 10
                                                color: tileAutoEscritorio.activo ? Paleta.primary : Paleta.panel
                                                border.width: 1
                                                border.color: tileAutoEscritorio.activo ? Paleta.primary : Paleta.outlineVariant

                                                Rectangle {
                                                    width: 14
                                                    height: 14
                                                    radius: 7
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    x: tileAutoEscritorio.activo ? parent.width - width - 3 : 3
                                                    color: tileAutoEscritorio.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: areaAutoEscritorio
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.alternarAuto("escritorio")
                                        }
                                    }

                                    Rectangle {
                                        id: tileAutoEntrada
                                        property bool activo: raiz.ajustesAuto && raiz.ajustesAuto.entrada === true
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 56
                                        radius: 11
                                        color: areaAutoEntrada.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 8

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 0
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: "Entrada automática"
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }
                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: "Touchpad detectado → Touchpad · si no → Ratón"
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 36
                                                Layout.preferredHeight: 20
                                                radius: 10
                                                color: tileAutoEntrada.activo ? Paleta.primary : Paleta.panel
                                                border.width: 1
                                                border.color: tileAutoEntrada.activo ? Paleta.primary : Paleta.outlineVariant

                                                Rectangle {
                                                    width: 14
                                                    height: 14
                                                    radius: 7
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    x: tileAutoEntrada.activo ? parent.width - width - 3 : 3
                                                    color: tileAutoEntrada.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: areaAutoEntrada
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.alternarAuto("entrada")
                                        }
                                    }
                                }
                            }

                            // ----- Barra (Waybar): posición y grosor -----
                            ColumnLayout {
                                visible: raiz.ajustesSeccion === "general"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Text {
                                        Layout.fillWidth: true
                                        text: "BARRA (WAYBAR)"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(12)
                                        font.bold: true
                                        font.letterSpacing: 1.4
                                    }
                                    Text {
                                        text: "Posición: " + raiz.nombrePosicionBarra(raiz.barraPosicion) + " · Grosor: " + raiz.barraGrosor + " px · Opacidad: " + raiz.barraOpacidad + " %"
                                        color: Paleta.onSurfaceVariant
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 12

                                    Flow {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: implicitHeight
                                        spacing: 6

                                        Repeater {
                                            model: raiz.barraOpciones
                                            delegate: Rectangle {
                                                id: chipPosicionBarra
                                                property bool sel: String(raiz.barraPosicion) === String(modelData[0])
                                                width: textoChipPosicion.implicitWidth + 20
                                                height: 28
                                                radius: 8
                                                color: sel ? Paleta.acentoSuave : (areaChipPosicion.containsMouse ? Paleta.panelAlto : "transparent")
                                                border.width: 1
                                                border.color: sel ? Paleta.primary : (areaChipPosicion.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                                Text {
                                                    id: textoChipPosicion
                                                    anchors.centerIn: parent
                                                    text: modelData[1]
                                                    color: chipPosicionBarra.sel ? Paleta.primary : Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    font.bold: true
                                                }
                                                MouseArea {
                                                    id: areaChipPosicion
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: raiz.fijarBarraPosicion(modelData[0])
                                                }
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.preferredWidth: 250
                                        Layout.minimumWidth: 0
                                        spacing: 8
                                        Text {
                                            text: "Grosor"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                        }
                                        Deslizador {
                                            id: sliderGrosorBarra
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            from: raiz.barraGrosorMin
                                            to: raiz.barraGrosorMax
                                            stepSize: 2
                                            value: raiz.barraGrosor
                                            onPressedChanged: {
                                                if (pressed) {
                                                    raiz.arrastrando = true
                                                } else {
                                                    raiz.arrastrando = false
                                                    var nuevo = Math.round(Number(value) / 2) * 2
                                                    if (Math.abs(nuevo - raiz.barraGrosor) >= 2)
                                                        raiz.fijarBarraGrosor(nuevo)
                                                }
                                            }
                                        }
                                        Text {
                                            Layout.preferredWidth: 44
                                            horizontalAlignment: Text.AlignRight
                                            text: Math.round(sliderGrosorBarra.value) + " px"
                                            color: Paleta.primary
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 8

                                    Text {
                                        Layout.preferredWidth: 120
                                        text: "Opacidad del fondo"
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                    }
                                    Deslizador {
                                        id: sliderOpacidadBarra
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: raiz.barraOpacidadMin
                                        to: raiz.barraOpacidadMax
                                        stepSize: 2
                                        value: raiz.barraOpacidad
                                        onPressedChanged: {
                                            if (pressed) {
                                                raiz.arrastrando = true
                                            } else {
                                                raiz.arrastrando = false
                                                var nuevo = Math.round(Number(value))
                                                if (Math.abs(nuevo - raiz.barraOpacidad) >= 2)
                                                    raiz.fijarBarraOpacidad(nuevo)
                                            }
                                        }
                                    }
                                    Text {
                                        Layout.preferredWidth: 44
                                        horizontalAlignment: Text.AlignRight
                                        text: Math.round(sliderOpacidadBarra.value) + " %"
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: "Waybar reserva su hueco automáticamente: Hyprland recoloca ventanas, mitades y flotantes, y mako cambia su anclaje para no solaparse."
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    wrapMode: Text.WordWrap
                                }
                            }

                            // ----- Overview: vista previa de espacios -----
                            ColumnLayout {
                                visible: raiz.ajustesSeccion === "general"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 6

                                Text {
                                    text: "OVERVIEW (SUPER + TAB) Y WAYBAR"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    font.bold: true
                                    font.letterSpacing: 1.4
                                }

                                Rectangle {
                                    id: tileOverviewVistas
                                    property bool activo: raiz.ajustesValores.overview_vistas_previas !== false
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 56
                                    radius: 11
                                    color: areaOverviewVistas.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 8

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 0

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: "Vista previa de los espacios de trabajo"
                                                color: Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(10)
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: "Miniaturas en vivo de las ventanas en cada tarjeta del overview; desactivado muestra solo los títulos"
                                                color: Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(8)
                                                elide: Text.ElideRight
                                            }
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 36
                                            Layout.preferredHeight: 20
                                            radius: 10
                                            color: tileOverviewVistas.activo ? Paleta.primary : Paleta.panel
                                            border.width: 1
                                            border.color: tileOverviewVistas.activo ? Paleta.primary : Paleta.outlineVariant

                                            Rectangle {
                                                width: 14
                                                height: 14
                                                radius: 7
                                                anchors.verticalCenter: parent.verticalCenter
                                                x: tileOverviewVistas.activo ? parent.width - width - 3 : 3
                                                color: tileOverviewVistas.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: areaOverviewVistas
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.alternarAjuste("overview_vistas_previas")
                                    }
                                }

                                Rectangle {
                                    id: tileWaybarVistas
                                    property bool activo: raiz.ajustesValores.waybar_vistas_previas !== false
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 56
                                    radius: 11
                                    color: areaWaybarVistas.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.margins: 10
                                        spacing: 8

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 0

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: "Vista previa al pasar por los espacios de Waybar"
                                                color: Paleta.onSurface
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(10)
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: "Al pasar el puntero por un icono de espacio muestra su miniatura en vivo; desactivado no mantiene proceso de vista previa"
                                                color: Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(8)
                                                elide: Text.ElideRight
                                            }
                                        }

                                        Rectangle {
                                            Layout.preferredWidth: 36
                                            Layout.preferredHeight: 20
                                            radius: 10
                                            color: tileWaybarVistas.activo ? Paleta.primary : Paleta.panel
                                            border.width: 1
                                            border.color: tileWaybarVistas.activo ? Paleta.primary : Paleta.outlineVariant

                                            Rectangle {
                                                width: 14
                                                height: 14
                                                radius: 7
                                                anchors.verticalCenter: parent.verticalCenter
                                                x: tileWaybarVistas.activo ? parent.width - width - 3 : 3
                                                color: tileWaybarVistas.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: areaWaybarVistas
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.alternarAjuste("waybar_vistas_previas")
                                    }
                                }
                            }

                            RowLayout {
                                visible: raiz.ajustesSeccion === "interfaz"
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 14

                        // ----- Columna izquierda: apariencia y efectos -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: 540
                            spacing: 8

                            Text {
                                text: "APARIENCIA Y MÁRGENES"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Repeater {
                                model: [
                                    { clave: "gaps_in", etiqueta: "Margen entre ventanas", min: 0, max: 40, paso: 1, sufijo: " px" },
                                    { clave: "gaps_out", etiqueta: "Margen exterior (pantalla)", min: 0, max: 80, paso: 1, sufijo: " px" },
                                    { clave: "border_size", etiqueta: "Grosor del borde", min: 0, max: 12, paso: 1, sufijo: " px" },
                                    { clave: "rounding", etiqueta: "Redondeo de esquinas", min: 0, max: 30, paso: 1, sufijo: " px" },
                                    { clave: "active_opacity", etiqueta: "Opacidad ventana activa", min: 0.3, max: 1.0, paso: 0.05, porcentaje: true },
                                    { clave: "inactive_opacity", etiqueta: "Opacidad ventana inactiva", min: 0.3, max: 1.0, paso: 0.05, porcentaje: true },
                                    { clave: "blur_size", etiqueta: "Intensidad del desenfoque", min: 1, max: 16, paso: 1 },
                                    { clave: "scrolling_column_width", etiqueta: "Ancho columna en scrolling", min: 0.1, max: 1.0, paso: 0.05, porcentaje: true },
                                    { clave: "escala_fuente", etiqueta: "Escala de fuente", min: 0.8, max: 1.3, paso: 0.05, porcentaje: true }
                                ]
                                delegate: RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 10

                                    Text {
                                        Layout.preferredWidth: 190
                                        text: modelData.etiqueta
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        elide: Text.ElideRight
                                    }

                                    Deslizador {
                                        id: sliderAjuste
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: modelData.min
                                        to: modelData.max
                                        stepSize: modelData.paso
                                        value: {
                                            var v = raiz.ajustesValores[modelData.clave]
                                            return v === undefined ? modelData.min : Number(v)
                                        }
                                        onPressedChanged: {
                                            if (pressed) {
                                                raiz.arrastrando = true
                                            } else {
                                                raiz.arrastrando = false
                                                var actual = raiz.ajustesValores[modelData.clave]
                                                if (Math.abs(Number(value) - Number(actual)) > 0.0001)
                                                    raiz.fijarAjuste(modelData.clave, Number(value))
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.preferredWidth: 54
                                        horizontalAlignment: Text.AlignRight
                                        text: raiz.formatearAjuste(modelData, sliderAjuste.value)
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "EFECTOS Y CONDUCTA"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Flow {
                                id: flujoAjustesToggles
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 8

                                Repeater {
                                    model: [
                                        { clave: "smart_gaps", etiqueta: "Smart gaps", detalle: "Sin márgenes ni borde con una sola ventana" },
                                        { clave: "blur_enabled", etiqueta: "Desenfoque (blur)", detalle: "Cristal en ventanas y barras" },
                                        { clave: "shadow_enabled", etiqueta: "Sombras", detalle: "Sombra de las ventanas" },
                                        { clave: "animations_enabled", etiqueta: "Animaciones", detalle: "Transiciones de Hyprland" },
                                        { clave: "resize_on_border", etiqueta: "Redimensionar desde el borde", detalle: "Arrastrar bordes y huecos con el ratón" },
                                        { clave: "preserve_split", etiqueta: "Conservar división (dwindle)", detalle: "Mantener la orientación del split" }
                                    ]
                                    delegate: Rectangle {
                                        id: tileToggle
                                        property bool activo: raiz.ajustesValores[modelData.clave] === true
                                        width: (flujoAjustesToggles.width - flujoAjustesToggles.spacing) / 2
                                        height: 56
                                        radius: 11
                                        color: areaToggle.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 8

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 0

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: modelData.etiqueta
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: modelData.detalle
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 36
                                                Layout.preferredHeight: 20
                                                radius: 10
                                                color: tileToggle.activo ? Paleta.primary : Paleta.panel
                                                border.width: 1
                                                border.color: tileToggle.activo ? Paleta.primary : Paleta.outlineVariant

                                                Rectangle {
                                                    width: 14
                                                    height: 14
                                                    radius: 7
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    x: tileToggle.activo ? parent.width - width - 3 : 3
                                                    color: tileToggle.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: areaToggle
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.alternarAjuste(modelData.clave)
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "TIPOGRAFÍA"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Fuente de la interfaz (panel, Waybar, wofi, mako y bloqueo)"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                                wrapMode: Text.WordWrap
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.fuente
                                    delegate: Rectangle {
                                        id: chipFuente
                                        property bool sel: String(raiz.ajustesValores.fuente) === String(modelData[0])
                                        width: textoChipFuente.implicitWidth + 16
                                        height: 25
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipFuente.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipFuente.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipFuente
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipFuente.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipFuente
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("fuente", modelData[0])
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "ENTRADA Y PUNTERO"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Repeater {
                                model: [
                                    { clave: "sensitivity", etiqueta: "Sensibilidad del puntero", min: -1.0, max: 1.0, paso: 0.05 },
                                    { clave: "touchpad_scroll_factor", etiqueta: "Velocidad de scroll (touchpad)", min: 0.2, max: 2.0, paso: 0.1, sufijo: "×" }
                                ]
                                delegate: RowLayout {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    spacing: 10

                                    Text {
                                        Layout.preferredWidth: 190
                                        text: modelData.etiqueta
                                        color: Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        elide: Text.ElideRight
                                    }

                                    Deslizador {
                                        id: sliderAjusteEntrada
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        from: modelData.min
                                        to: modelData.max
                                        stepSize: modelData.paso
                                        value: {
                                            var v = raiz.ajustesValores[modelData.clave]
                                            return v === undefined ? modelData.min : Number(v)
                                        }
                                        onPressedChanged: {
                                            if (pressed) {
                                                raiz.arrastrando = true
                                            } else {
                                                raiz.arrastrando = false
                                                var actual = raiz.ajustesValores[modelData.clave]
                                                if (Math.abs(Number(value) - Number(actual)) > 0.0001)
                                                    raiz.fijarAjuste(modelData.clave, Number(value))
                                            }
                                        }
                                    }

                                    Text {
                                        Layout.preferredWidth: 54
                                        horizontalAlignment: Text.AlignRight
                                        text: raiz.formatearAjuste(modelData, sliderAjusteEntrada.value)
                                        color: Paleta.primary
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }
                                }
                            }

                            Text {
                                text: "Foco al mover el puntero"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.follow_mouse || []
                                    delegate: Rectangle {
                                        id: chipFollowMouse
                                        property bool sel: Number(raiz.ajustesValores.follow_mouse) === Number(modelData[0])
                                        width: textoChipFollowMouse.implicitWidth + 18
                                        height: 26
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipFollowMouse.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipFollowMouse.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipFollowMouse
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipFollowMouse.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipFollowMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("follow_mouse", Number(modelData[0]))
                                        }
                                    }
                                }
                            }

                            Text {
                                text: "Arrastrar con el touchpad (drag lock)"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.touchpad_drag_lock || []
                                    delegate: Rectangle {
                                        id: chipDragLock
                                        property bool sel: Number(raiz.ajustesValores.touchpad_drag_lock) === Number(modelData[0])
                                        width: textoChipDragLock.implicitWidth + 18
                                        height: 26
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipDragLock.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipDragLock.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipDragLock
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipDragLock.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipDragLock
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("touchpad_drag_lock", Number(modelData[0]))
                                        }
                                    }
                                }
                            }

                            Flow {
                                id: flujoAjustesEntrada
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 8

                                Repeater {
                                    model: [
                                        { clave: "touchpad_natural_scroll", etiqueta: "Scroll natural (touchpad)", detalle: "Desplazamiento tipo macOS" },
                                        { clave: "touchpad_tap_to_click", etiqueta: "Tocar para hacer clic", detalle: "Toque con 1, 2 o 3 dedos" },
                                        { clave: "touchpad_disable_while_typing", etiqueta: "Ignorar al escribir", detalle: "Evita toques accidentales con el teclado" },
                                        { clave: "touchpad_clickfinger_behavior", etiqueta: "Clic por dedos", detalle: "1 = izquierdo · 2 = derecho · 3 = central" },
                                        { clave: "mouse_natural_scroll", etiqueta: "Scroll natural (ratón)", detalle: "Invierte la rueda del ratón" },
                                        { clave: "kb_numlock", etiqueta: "Bloq Num al iniciar", detalle: "Activa el teclado numérico al entrar" }
                                    ]
                                    delegate: Rectangle {
                                        id: tileEntrada
                                        property bool activo: raiz.ajustesValores[modelData.clave] === true
                                        width: (flujoAjustesEntrada.width - flujoAjustesEntrada.spacing) / 2
                                        height: 56
                                        radius: 11
                                        color: areaEntrada.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                        border.width: 1
                                        border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 10
                                            spacing: 8

                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                spacing: 0

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: modelData.etiqueta
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: modelData.detalle
                                                    color: Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(8)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 36
                                                Layout.preferredHeight: 20
                                                radius: 10
                                                color: tileEntrada.activo ? Paleta.primary : Paleta.panel
                                                border.width: 1
                                                border.color: tileEntrada.activo ? Paleta.primary : Paleta.outlineVariant

                                                Rectangle {
                                                    width: 14
                                                    height: 14
                                                    radius: 7
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    x: tileEntrada.activo ? parent.width - width - 3 : 3
                                                    color: tileEntrada.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: areaEntrada
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.alternarAjuste(modelData.clave)
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "PANTALLA"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Rectangle {
                                id: tilePantalla
                                property bool activo: raiz.pantallaApagada
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: 56
                                radius: 11
                                color: areaPantalla.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer
                                border.width: 1
                                border.color: activo ? Paleta.primary : Paleta.outlineVariant

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 8

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        spacing: 0

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: "Apagar la pantalla"
                                            color: Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                            elide: Text.ElideRight
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            text: tilePantalla.activo ? "Monitor apagado: se enciende al mover el ratón" : "Apaga el monitor (con Steam abierto no se puede)"
                                            color: Paleta.onSurfaceVariant
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(8)
                                            elide: Text.ElideRight
                                        }
                                    }

                                    Rectangle {
                                        Layout.preferredWidth: 36
                                        Layout.preferredHeight: 20
                                        radius: 10
                                        color: tilePantalla.activo ? Paleta.primary : Paleta.panel
                                        border.width: 1
                                        border.color: tilePantalla.activo ? Paleta.primary : Paleta.outlineVariant

                                        Rectangle {
                                            width: 14
                                            height: 14
                                            radius: 7
                                            anchors.verticalCenter: parent.verticalCenter
                                            x: tilePantalla.activo ? parent.width - width - 3 : 3
                                            color: tilePantalla.activo ? Paleta.onPrimary : Paleta.onSurfaceVariant
                                        }
                                    }
                                }

                                MouseArea {
                                    id: areaPantalla
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: raiz.alternarPantalla()
                                }
                            }

                            Item { Layout.fillHeight: true }
                        }

                        // ----- Columna derecha: distribución y teclado -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            Layout.preferredWidth: 450
                            spacing: 8

                            Text {
                                text: "DISTRIBUCIÓN DE VENTANAS"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Text {
                                text: "Diseño de los espacios"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.layout
                                    delegate: Rectangle {
                                        id: chipLayout
                                        property bool sel: String(raiz.ajustesValores.layout) === String(modelData[0])
                                        width: textoChipLayout.implicitWidth + 20
                                        height: 28
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipLayout.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipLayout.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipLayout
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipLayout.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipLayout
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("layout", modelData[0])
                                        }
                                    }
                                }
                            }

                            Text {
                                text: "Dónde colocar ventanas nuevas (solo dwindle)"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.force_split
                                    delegate: Rectangle {
                                        id: chipSplit
                                        property bool sel: Number(raiz.ajustesValores.force_split) === Number(modelData[0])
                                        width: textoChipSplit.implicitWidth + 18
                                        height: 26
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipSplit.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipSplit.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipSplit
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipSplit.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipSplit
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("force_split", Number(modelData[0]))
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "TECLADO"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(12)
                                font.bold: true
                                font.letterSpacing: 1.4
                            }

                            Text {
                                text: "Idioma de la distribución"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.kb_layout
                                    delegate: Rectangle {
                                        id: chipKbLayout
                                        property bool sel: String(raiz.ajustesValores.kb_layout) === String(modelData[0])
                                        width: textoChipKbLayout.implicitWidth + 16
                                        height: 25
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipKbLayout.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipKbLayout.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipKbLayout
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipKbLayout.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipKbLayout
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("kb_layout", modelData[0])
                                        }
                                    }
                                }
                            }

                            Text {
                                Layout.topMargin: 4
                                text: "Teclas especiales / cambio de idioma"
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                Layout.preferredHeight: implicitHeight
                                spacing: 6

                                Repeater {
                                    model: raiz.ajustesOpciones.kb_options
                                    delegate: Rectangle {
                                        id: chipKbOption
                                        property bool sel: String(raiz.ajustesValores.kb_options) === String(modelData[0])
                                        width: textoChipKbOption.implicitWidth + 16
                                        height: 25
                                        radius: 8
                                        color: sel ? Paleta.acentoSuave : (areaChipKbOption.containsMouse ? Paleta.panelAlto : "transparent")
                                        border.width: 1
                                        border.color: sel ? Paleta.primary : (areaChipKbOption.containsMouse ? Paleta.primary : Paleta.outlineVariant)
                                        Text {
                                            id: textoChipKbOption
                                            anchors.centerIn: parent
                                            text: modelData[1]
                                            color: chipKbOption.sel ? Paleta.primary : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(9)
                                            font.bold: true
                                        }
                                        MouseArea {
                                            id: areaChipKbOption
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            onClicked: raiz.fijarAjuste("kb_options", modelData[0])
                                        }
                                    }
                                }
                            }

                            Item { Layout.fillHeight: true }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Monitor actual: " + (raiz.monData.name || "—") + " · " + (raiz.monData.mode || "—") + ". El modo del monitor y los colores de matugen se gestionan aparte (fondo de pantalla / hyprland.lua)."
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(9)
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                        }
                    }
                }
            }

            // ---------- Vista de atajos de teclado ----------
            Rectangle {
                visible: raiz.vista === "atajos"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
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
                        Layout.minimumWidth: 0
                        spacing: 12

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "Pulsa «Cambiar» para modificar un atajo o «+ Nuevo atajo» para crear uno eligiendo una aplicación de la lista, sin comandos. Esc cancela la captura; desde la lista, Esc vuelve al panel. Los atajos se aplican al instante; los que ya tienen combinación asignada aparecen resaltados en color."
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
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
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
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
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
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
                        Layout.minimumWidth: 0
                        visible: raiz.mensajeAtajos !== ""
                        text: raiz.mensajeAtajos
                        color: raiz.mensajeAtajos.indexOf("Error") === 0 ? Paleta.error : Paleta.primary
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(11)
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Flow {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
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
                        Layout.minimumWidth: 0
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
                            WheelHandler {
                                onWheel: (event) => {
                                    var maxY = flickAtajos.contentHeight - flickAtajos.height
                                    if (maxY > 0)
                                        flickAtajos.contentY = Math.max(0, Math.min(maxY, flickAtajos.contentY - event.angleDelta.y * 0.5))
                                }
                            }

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
                                        property bool asignado: atajo.tecla !== ""
                                        Layout.fillWidth: true
                                        Layout.minimumWidth: 0
                                        Layout.preferredHeight: 48
                                        radius: 11
                                        clip: true
                                        color: capturando ? Paleta.acentoSuave : (asignado ? Paleta.acentoSuave : Paleta.surfaceContainer)
                                        border.width: 1
                                        border.color: capturando
                                                     ? Paleta.primary
                                                     : (asignado
                                                        ? ((atajo.personalizado || atajo.custom) ? Paleta.tertiary : Paleta.borde)
                                                        : Paleta.outlineVariant)

                                        Rectangle {
                                            visible: filaAtajo.asignado
                                            anchors.left: parent.left
                                            anchors.top: parent.top
                                            anchors.bottom: parent.bottom
                                            width: 3
                                            color: (filaAtajo.atajo.personalizado || filaAtajo.atajo.custom)
                                                   ? Paleta.tertiary : Paleta.primary
                                        }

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
                                                        text: filaAtajo.atajo.simbolo || "＋"
                                                        color: Paleta.primary
                                                        font.family: raiz.fuenteUI
                                                        font.pixelSize: raiz.fs(12)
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
                                                Layout.minimumWidth: 0
                                                spacing: 0

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: filaAtajo.atajo.etiqueta
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(11)
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                }

                                                Text {
                                                    Layout.fillWidth: true
                                                    Layout.minimumWidth: 0
                                                    text: filaAtajo.atajo.grupo + (filaAtajo.atajo.custom
                                                          ? (filaAtajo.atajo.accion !== "" ? " · acción extra" : " · aplicación")
                                                          : (filaAtajo.atajo.personalizado
                                                             ? " · personalizado"
                                                             : (filaAtajo.atajo.sin_asignar ? " · sin asignar" : "")))
                                                    color: (filaAtajo.atajo.personalizado || filaAtajo.atajo.custom) ? Paleta.primary : Paleta.onSurfaceVariant
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(9)
                                                    elide: Text.ElideRight
                                                }
                                            }

                                            Rectangle {
                                                Layout.preferredWidth: 172
                                                Layout.preferredHeight: 28
                                                radius: 8
                                                color: filaAtajo.capturando
                                                       ? Paleta.acentoSuave
                                                       : (filaAtajo.asignado ? Paleta.primary : Paleta.panel)
                                                border.width: 1
                                                border.color: filaAtajo.capturando
                                                              ? Paleta.primary
                                                              : (filaAtajo.asignado ? Paleta.primary : Paleta.outlineVariant)

                                                Text {
                                                    anchors.centerIn: parent
                                                    width: parent.width - 10
                                                    horizontalAlignment: Text.AlignHCenter
                                                    elide: Text.ElideRight
                                                    text: filaAtajo.capturando
                                                          ? "Pulsa teclas…"
                                                          : (filaAtajo.asignado ? filaAtajo.atajo.tecla : "Sin asignar")
                                                    color: filaAtajo.capturando
                                                           ? Paleta.primary
                                                           : (filaAtajo.asignado ? Paleta.onPrimary : Paleta.onSurfaceVariant)
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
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
                                                    text: filaAtajo.atajo.tecla === "" ? "Asignar" : "Cambiar"
                                                    color: Paleta.onSurface
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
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
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.fs(10)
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
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(12)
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

            // ---------- Vista de rendimiento (CPU y gráfica) ----------
            Rectangle {
                visible: raiz.vista === "rendimiento"
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                radius: 16
                color: Paleta.panel
                border.width: 1
                border.color: Paleta.outlineVariant

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 10

                        Rectangle {
                            width: 92
                            height: 32
                            radius: 9
                            color: areaVolverRend.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaVolverRend.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "← Volver"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaVolverRend
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.volverPrincipal()
                            }
                        }

                        Rectangle {
                            width: 118
                            height: 32
                            radius: 9
                            color: (raiz.rendimientoFoco === "cpu" || areaFocoCPU.containsMouse)
                                   ? Paleta.acentoSuave : Paleta.panel
                            border.width: 1
                            border.color: raiz.rendimientoFoco === "cpu" ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "󰻠  CPU y memoria"
                                color: raiz.rendimientoFoco === "cpu" ? Paleta.primary : Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaFocoCPU
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cambiarFocoRendimiento("cpu")
                            }
                        }

                        Rectangle {
                            width: 104
                            height: 32
                            radius: 9
                            color: (raiz.rendimientoFoco === "gpu" || areaFocoGPU.containsMouse)
                                   ? Paleta.acentoSuave : Paleta.panel
                            border.width: 1
                            border.color: raiz.rendimientoFoco === "gpu" ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "󰢮  Gráfica"
                                color: raiz.rendimientoFoco === "gpu" ? Paleta.primary : Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaFocoGPU
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cambiarFocoRendimiento("gpu")
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            elide: Text.ElideRight
                            text: raiz.rendimientoFoco === "gpu"
                                  ? "Seguimiento en vivo · se actualiza cada segundo mientras esta vista está abierta"
                                  : "Consumo, temperatura y memoria · se actualiza cada segundo mientras esta vista está abierta"
                            color: Paleta.onSurfaceVariant
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(11)
                        }

                        Rectangle {
                            width: 102
                            height: 32
                            radius: 9
                            color: areaRefrescarRend.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaRefrescarRend.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Actualizar"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaRefrescarRend
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    if (!procRendimiento.running) {
                                        procRendimiento.running = false
                                        procRendimiento.running = true
                                    }
                                }
                            }
                        }
                    }

                    // ----- Resumen CPU -----
                    RowLayout {
                        visible: raiz.rendimientoFoco !== "gpu"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 10

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "USO ACTUAL"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: (raiz.rendCPU.usage !== undefined ? raiz.rendCPU.usage : 0) + " %"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(20)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "TEMPERATURA"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendCPU.temp !== undefined ? raiz.rendCPU.temp + " °C" : "—"
                                    color: Paleta.tertiary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(20)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "CARGA (1 / 5 / 15 min)"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendCPU.load && raiz.rendCPU.load.length
                                          ? raiz.rendCPU.load.join("  ·  ") : "—"
                                    color: Paleta.onSurface
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(16)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "MEMORIA RAM"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendMem.used !== undefined
                                          ? raiz.rendMem.used + " / " + raiz.rendMem.total + " GB"
                                          : "—"
                                    color: Paleta.secondary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(20)
                                    font.bold: true
                                }
                            }
                        }
                    }

                    // ----- Resumen GPU -----
                    RowLayout {
                        visible: raiz.rendimientoFoco === "gpu"
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 10

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "USO ACTUAL"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendGPU.name
                                          ? (raiz.rendGPU.util !== undefined ? raiz.rendGPU.util : 0) + " %"
                                          : "Sin GPU"
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(20)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "TEMPERATURA"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendGPU.temp !== undefined ? raiz.rendGPU.temp + " °C" : "—"
                                    color: Paleta.tertiary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(20)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "VRAM"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendGPU.mem_used !== undefined
                                          ? raiz.rendGPU.mem_used + " / " + raiz.rendGPU.mem_total + " MiB"
                                          : "—"
                                    color: Paleta.secondary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(18)
                                    font.bold: true
                                }
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.preferredHeight: 62
                            radius: 11
                            color: Paleta.surfaceContainer
                            border.width: 1
                            border.color: Paleta.outlineVariant
                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 1
                                Text {
                                    text: "POTENCIA / RELOJ"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    font.bold: true
                                    font.letterSpacing: 1
                                }
                                Text {
                                    text: raiz.rendGPU.name
                                          ? (raiz.rendGPU.power !== undefined ? raiz.rendGPU.power + " W" : "—")
                                            + "  ·  " + (raiz.rendGPU.clock_sm !== undefined ? raiz.rendGPU.clock_sm + " MHz" : "—")
                                          : "—"
                                    color: Paleta.onSurface
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(15)
                                    font.bold: true
                                }
                            }
                        }
                    }

                    // ----- Gráficas -----
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        spacing: 12

                        Item {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true

                            GraficaLinea {
                                id: canvasCPU
                                visible: raiz.rendimientoFoco !== "gpu"
                                anchors.fill: parent
                                titulo: "USO DE CPU · ÚLTIMOS 60 S"
                                valor: (raiz.rendCPU.usage !== undefined ? raiz.rendCPU.usage : 0) + " %"
                                detalle: raiz.rendCPU.load && raiz.rendCPU.load.length
                                         ? "Carga " + raiz.rendCPU.load.join(" / ") + "  ·  GPU " + (raiz.rendGPU.name || "—")
                                         : "Carga —"
                                unidad: "%"
                                minimo: 0
                                maximo: 100
                                colorLinea: Paleta.primary
                                valores: raiz.histCPU
                            }

                            GraficaLinea {
                                id: canvasGPU
                                visible: raiz.rendimientoFoco === "gpu"
                                anchors.fill: parent
                                titulo: "USO DE GPU · ÚLTIMOS 60 S"
                                valor: raiz.rendGPU.name
                                       ? (raiz.rendGPU.util !== undefined ? raiz.rendGPU.util : 0) + " %"
                                       : "—"
                                detalle: raiz.rendGPU.name
                                         ? (raiz.rendGPU.name + "  ·  " + (raiz.rendGPU.pstate || "") + "  ·  "
                                            + (raiz.rendGPU.power !== undefined ? raiz.rendGPU.power + " / " + raiz.rendGPU.power_limit + " W" : ""))
                                         : "nvidia-smi no disponible o sin GPU NVIDIA"
                                unidad: "%"
                                minimo: 0
                                maximo: 100
                                colorLinea: Paleta.primary
                                valores: raiz.histGPU
                            }
                        }

                        ColumnLayout {
                            Layout.preferredWidth: 330
                            Layout.minimumWidth: 260
                            Layout.fillHeight: true
                            spacing: 12

                            GraficaLinea {
                                visible: raiz.rendimientoFoco !== "gpu"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: 90
                                titulo: "TEMPERATURA CPU"
                                valor: raiz.rendCPU.temp !== undefined ? raiz.rendCPU.temp + " °C" : "—"
                                detalle: "Paquete del procesador · límite ~100 °C"
                                unidad: "°"
                                minimo: 0
                                maximo: 110
                                colorLinea: Paleta.tertiary
                                valores: raiz.histTempCPU
                            }

                            GraficaLinea {
                                visible: raiz.rendimientoFoco !== "gpu"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: 90
                                titulo: "MEMORIA RAM"
                                valor: (raiz.rendMem.pct !== undefined ? raiz.rendMem.pct : 0) + " %"
                                detalle: raiz.rendMem.used !== undefined
                                         ? raiz.rendMem.used + " / " + raiz.rendMem.total + " GB  ·  swap " + raiz.rendMem.swap_used + " / " + raiz.rendMem.swap_total + " GB"
                                         : ""
                                unidad: "%"
                                minimo: 0
                                maximo: 100
                                colorLinea: Paleta.secondary
                                valores: raiz.histRAM
                            }

                            GraficaLinea {
                                visible: raiz.rendimientoFoco === "gpu"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: 90
                                titulo: "TEMPERATURA GPU"
                                valor: raiz.rendGPU.temp !== undefined ? raiz.rendGPU.temp + " °C" : "—"
                                detalle: raiz.rendGPU.name
                                         ? (raiz.rendGPU.name + "  ·  " + (raiz.rendGPU.pstate || ""))
                                         : "Sin GPU NVIDIA"
                                unidad: "°"
                                minimo: 0
                                maximo: 110
                                colorLinea: Paleta.tertiary
                                valores: raiz.histTempGPU
                            }

                            GraficaLinea {
                                visible: raiz.rendimientoFoco === "gpu"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: 90
                                titulo: "MEMORIA VRAM"
                                valor: raiz.rendGPU.mem_total && Number(raiz.rendGPU.mem_total) > 0
                                       ? Math.round(100 * Number(raiz.rendGPU.mem_used || 0) / Number(raiz.rendGPU.mem_total)) + " %"
                                       : "—"
                                detalle: raiz.rendGPU.mem_used !== undefined
                                         ? raiz.rendGPU.mem_used + " / " + raiz.rendGPU.mem_total + " MiB"
                                         : "Sin GPU NVIDIA"
                                unidad: "%"
                                minimo: 0
                                maximo: 100
                                colorLinea: Paleta.secondary
                                valores: raiz.histVRAM
                            }
                        }
                    }
                }
            }

            // ---------- Pie ----------
            RowLayout {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                spacing: 12
                Text {
                    Layout.fillWidth: true
                    Layout.minimumWidth: 0
                    elide: Text.ElideRight
                    text: raiz.vista === "atajos"
                          ? "Atajos en ~/.config/hypr/atajos_usuario.lua y atajos_custom.lua · Esc vuelve al inicio · clic fuera cierra"
                          : (raiz.vista === "ajustes"
                             ? "Ajustes guardados en ~/.config/hypr/ · Esc vuelve al inicio · clic fuera cierra"
                             : (raiz.vista === "temas"
                                ? "Tema en ~/.config/hypr/tema_usuario.json · Esc vuelve al inicio · clic fuera cierra"
                                : (raiz.vista === "colores"
                                   ? "Paleta en ~/.config/hypr/paleta_personalizada.json · Esc vuelve al inicio"
                                   : (raiz.vista === "red"
                                   ? "Red: NetworkManager · Bluetooth: BlueZ · Esc vuelve al inicio · clic fuera cierra"
                                   : (raiz.vista === "notificaciones"
                                      ? "Notificaciones de mako · clic en Copiar copia el texto · Esc vuelve al inicio"
                                      : (raiz.vista === "rendimiento"
                                         ? "Muestreo de 1 s mientras la vista está abierta · clic en CPU o Gráfica en Waybar para abrir"
                                         : "Clic en el fondo o Esc para cerrar  ·  SUPER+ALT+D abre/cierra el panel"))))))
                    color: Paleta.onSurfaceVariant
                    font.family: raiz.fuenteUI
                    font.pixelSize: raiz.fs(11)
                }
                Text {
                    text: "matugen  ·  Quickshell"
                    color: Paleta.onSurfaceVariant
                    opacity: 0.7
                    font.family: raiz.fuenteUI
                    font.pixelSize: raiz.fs(10)
                }
            }
        }

        // ---------- Diálogo: contraseña Wi-Fi ----------
        Rectangle {
            id: dialogoWifiOverlay
            visible: raiz.dialogoWifi
            anchors.fill: parent
            radius: 22
            color: "#c0000000"
            z: 60

            MouseArea {
                anchors.fill: parent
                onClicked: {}
            }

            Rectangle {
                anchors.centerIn: parent
                width: Math.min(480, parent.width - 80)
                height: 285
                radius: 18
                color: Paleta.surfaceContainer
                border.width: 1
                border.color: Paleta.borde

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 12

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 10

                        Text {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            text: "CONECTAR A WI-FI"
                            color: Paleta.primary
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(16)
                            font.bold: true
                            font.letterSpacing: 1.5
                        }

                        Rectangle {
                            width: 78
                            height: 28
                            radius: 8
                            color: areaCerrarWifi.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaCerrarWifi.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Cancelar"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaCerrarWifi
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cerrarDialogoWifi()
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: "Red: " + raiz.wifiSsid
                        color: Paleta.onSurface
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(13)
                        font.bold: true
                        elide: Text.ElideRight
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        text: "Introduce la contraseña de la red Wi-Fi para conectarte."
                        color: Paleta.onSurfaceVariant
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        wrapMode: Text.WordWrap
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        Layout.preferredHeight: 40
                        radius: 9
                        color: Paleta.panel
                        border.width: 1
                        border.color: wifiPasswordInput.activeFocus ? Paleta.primary : Paleta.outlineVariant

                        TextInput {
                            id: wifiPasswordInput
                            anchors.fill: parent
                            anchors.margins: 10
                            verticalAlignment: TextInput.AlignVCenter
                            color: Paleta.onSurface
                            selectionColor: Paleta.primary
                            selectedTextColor: Paleta.surface
                            echoMode: TextInput.Password
                            font.family: raiz.fuenteUI
                            font.pixelSize: raiz.fs(12)
                            text: raiz.wifiPassword
                            onTextChanged: if (raiz.wifiPassword !== text) raiz.wifiPassword = text
                            Keys.onReturnPressed: raiz.conectarWifiConPassword()
                            Keys.onEscapePressed: raiz.cerrarDialogoWifi()
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        visible: raiz.wifiError !== ""
                        text: raiz.wifiError
                        color: Paleta.error
                        font.family: raiz.fuenteUI
                        font.pixelSize: raiz.fs(10)
                        font.bold: true
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.minimumWidth: 0
                        spacing: 10

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            width: 96
                            height: 34
                            radius: 9
                            color: areaCancelarWifi.containsMouse ? Paleta.panelAlto : "transparent"
                            border.width: 1
                            border.color: areaCancelarWifi.containsMouse ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: "Cancelar"
                                color: Paleta.onSurface
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaCancelarWifi
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: raiz.cerrarDialogoWifi()
                            }
                        }

                        Rectangle {
                            width: 118
                            height: 34
                            radius: 9
                            opacity: raiz.wifiConectando ? 0.65 : 1.0
                            color: areaGuardarWifi.containsMouse ? Paleta.acentoSuave : Paleta.panelAlto
                            border.width: 1
                            border.color: (areaGuardarWifi.containsMouse || !raiz.wifiConectando) ? Paleta.primary : Paleta.outlineVariant
                            Text {
                                anchors.centerIn: parent
                                text: raiz.wifiConectando ? "Conectando…" : "Conectar"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
                                font.bold: true
                            }
                            MouseArea {
                                id: areaGuardarWifi
                                anchors.fill: parent
                                hoverEnabled: true
                                enabled: !raiz.wifiConectando
                                onClicked: raiz.conectarWifiConPassword()
                            }
                        }
                    }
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
                        Layout.minimumWidth: 0
                        spacing: 10

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            spacing: 2

                            Text {
                                text: "NUEVO ATAJO"
                                color: Paleta.primary
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(16)
                                font.bold: true
                                font.letterSpacing: 1.5
                            }

                            Text {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                text: "Elige una aplicación o una acción (ventanas, espacios, sistema…) de la lista, asígnale una combinación de teclas y pulsa «Crear atajo». No hace falta saber comandos."
                                color: Paleta.onSurfaceVariant
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(11)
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
                                font.family: raiz.fuenteUI
                                font.pixelSize: raiz.fs(10)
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
                        Layout.minimumWidth: 0
                        Layout.fillHeight: true
                        spacing: 14

                        // ----- Columna izquierda: buscador y catálogo (apps / acciones) -----
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.fillHeight: true
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Rectangle {
                                    property bool activo: raiz.pestanaNuevo === "aplicaciones"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 34
                                    radius: 9
                                    color: activo ? Paleta.acentoSuave : (areaPestanaApps.containsMouse ? Paleta.panelAlto : Paleta.panel)
                                    border.width: 1
                                    border.color: activo ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰀻  Aplicaciones"
                                        color: parent.activo ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaPestanaApps
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.cambiarPestana("aplicaciones")
                                    }
                                }

                                Rectangle {
                                    property bool activo: raiz.pestanaNuevo === "acciones"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 34
                                    radius: 9
                                    color: activo ? Paleta.acentoSuave : (areaPestanaAcciones.containsMouse ? Paleta.panelAlto : Paleta.panel)
                                    border.width: 1
                                    border.color: activo ? Paleta.primary : Paleta.outlineVariant
                                    Text {
                                        anchors.centerIn: parent
                                        text: "󰖯  Acciones (ventanas, espacios…)"
                                        color: parent.activo ? Paleta.primary : Paleta.onSurface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                        font.bold: true
                                    }
                                    MouseArea {
                                        id: areaPestanaAcciones
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: raiz.cambiarPestana("acciones")
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(15)
                                }

                                Text {
                                    anchors.left: iconoBusqueda.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    visible: busquedaInput.text.length === 0
                                    text: raiz.pestanaNuevo === "acciones"
                                          ? "Buscar acción (cerrar, maximizar, espacio, captura…)"
                                          : "Buscar aplicación…"
                                    color: Paleta.onSurfaceVariant
                                    opacity: 0.7
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(11)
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(12)
                                    text: raiz.busquedaApp
                                    onTextChanged: {
                                        if (raiz.busquedaApp !== text)
                                            raiz.busquedaApp = text
                                        raiz.aplicarFiltroNuevo()
                                    }
                                    Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.minimumWidth: 0
                                spacing: 8

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    text: raiz.pestanaNuevo === "acciones"
                                          ? (raiz.busquedaApp.trim() !== ""
                                             ? raiz.elementosFiltrados.length + " coincidencias"
                                             : raiz.elementosFiltrados.length + " acciones del escritorio")
                                          : (raiz.cargandoApps
                                             ? "Cargando aplicaciones instaladas…"
                                             : raiz.busquedaApp.trim() !== ""
                                               ? raiz.elementosFiltrados.length + " coincidencias"
                                               : raiz.appsInstaladas.length + " aplicaciones instaladas")
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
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
                                Layout.minimumWidth: 0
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
                                    WheelHandler {
                                        onWheel: (event) => {
                                            var maxY = flickApps.contentHeight - flickApps.height
                                            if (maxY > 0)
                                                flickApps.contentY = Math.max(0, Math.min(maxY, flickApps.contentY - event.angleDelta.y * 0.5))
                                        }
                                    }

                                    Flow {
                                        id: columnaApps
                                        width: flickApps.width
                                        spacing: 8

                                        Repeater {
                                            model: raiz.elementosFiltrados
                                            delegate: Rectangle {
                                                id: tarjetaApp
                                                property var app: modelData
                                                property bool esAccion: raiz.pestanaNuevo === "acciones"
                                                property bool conTecla: esAccion && app.tecla !== ""
                                                property bool seleccionada: esAccion
                                                                           ? raiz.accionSeleccionadaId === app.id
                                                                           : (raiz.nuevoAppId === app.id && !raiz.modoComandoAvanzado)
                                                property string nombreItem: esAccion ? (app.etiqueta || "") : (app.nombre || "")
                                                property string subItem: esAccion
                                                                         ? ((app.grupo || "") + (app.personalizado ? " · personalizado" : "") + " · " + (app.tecla !== "" ? app.tecla : "Sin asignar"))
                                                                         : (app.comentario || "")
                                                width: Math.max(200, (columnaApps.width - columnaApps.spacing) / 2)
                                                height: 56
                                                radius: 10
                                                color: seleccionada
                                                       ? Paleta.acentoSuave
                                                       : (areaApp.containsMouse ? Paleta.panelAlto : Paleta.surfaceContainer)
                                                border.width: 1
                                                border.color: seleccionada
                                                             ? Paleta.primary
                                                             : (tarjetaApp.conTecla
                                                                ? Paleta.borde
                                                                : (areaApp.containsMouse ? Paleta.primary : Paleta.outlineVariant))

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
                                                            visible: tarjetaApp.esAccion || imgApp.status !== Image.Ready
                                                            Text {
                                                                anchors.centerIn: parent
                                                                text: tarjetaApp.esAccion
                                                                      ? (tarjetaApp.app.simbolo || "＋")
                                                                      : (tarjetaApp.app.nombre || "?").charAt(0).toUpperCase()
                                                                color: Paleta.primary
                                                                font.family: raiz.fuenteUI
                                                                font.pixelSize: tarjetaApp.esAccion ? 15 : 14
                                                                font.bold: true
                                                            }
                                                        }

                                                        Image {
                                                            id: imgApp
                                                            anchors.fill: parent
                                                            anchors.margins: 3
                                                            source: tarjetaApp.esAccion ? "" : raiz.iconoApp(tarjetaApp.app.iconoRuta || tarjetaApp.app.icono)
                                                            sourceSize.width: 32
                                                            sourceSize.height: 32
                                                            fillMode: Image.PreserveAspectFit
                                                            asynchronous: true
                                                            smooth: true
                                                            visible: !tarjetaApp.esAccion && status === Image.Ready
                                                        }
                                                    }

                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        Layout.minimumWidth: 0
                                                        spacing: 0

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            text: tarjetaApp.nombreItem
                                                            color: Paleta.onSurface
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(11)
                                                            font.bold: true
                                                            elide: Text.ElideRight
                                                        }

                                                        Text {
                                                            Layout.fillWidth: true
                                                            Layout.minimumWidth: 0
                                                            visible: tarjetaApp.subItem !== ""
                                                            text: tarjetaApp.subItem
                                                            color: tarjetaApp.esAccion && tarjetaApp.app.personalizado
                                                                   ? Paleta.primary
                                                                   : (tarjetaApp.conTecla ? Paleta.primary : Paleta.onSurfaceVariant)
                                                            font.family: raiz.fuenteUI
                                                            font.pixelSize: raiz.fs(9)
                                                            font.bold: tarjetaApp.conTecla
                                                            elide: Text.ElideRight
                                                        }
                                                    }
                                                }

                                                MouseArea {
                                                    id: areaApp
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: {
                                                        if (tarjetaApp.esAccion)
                                                            raiz.seleccionarAccion(tarjetaApp.app)
                                                        else
                                                            raiz.seleccionarApp(tarjetaApp.app)
                                                    }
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
                                    visible: (raiz.pestanaNuevo === "aplicaciones" && raiz.cargandoApps)
                                             || raiz.elementosFiltrados.length === 0
                                    text: raiz.pestanaNuevo === "aplicaciones" && raiz.cargandoApps
                                          ? "Cargando aplicaciones…"
                                          : raiz.pestanaNuevo === "acciones"
                                            ? "No hay acciones que coincidan con «" + raiz.busquedaApp.trim() + "»"
                                            : "No hay aplicaciones que coincidan con «" + raiz.busquedaApp.trim() + "»"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(11)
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
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(11)
                                    font.bold: true
                                    font.letterSpacing: 1.5
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    Layout.preferredHeight: 74
                                    radius: 11
                                    color: Paleta.surfaceContainer
                                    border.width: 1
                                    border.color: (raiz.haySeleccionNueva() && !raiz.modoComandoAvanzado)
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
                                                visible: raiz.pestanaNuevo === "acciones" || imgSeleccion.status !== Image.Ready
                                                Text {
                                                    anchors.centerIn: parent
                                                    text: raiz.pestanaNuevo === "acciones"
                                                          ? (raiz.accionSeleccionadaId !== "" ? raiz.simboloSeleccionado : "＋")
                                                          : (raiz.nuevoAppId !== "" || raiz.modoComandoAvanzado ? "✓" : "＋")
                                                    color: Paleta.primary
                                                    font.family: raiz.fuenteUI
                                                    font.pixelSize: raiz.pestanaNuevo === "acciones" && raiz.accionSeleccionadaId !== "" ? 21 : 18
                                                    font.bold: true
                                                }
                                            }

                                            Image {
                                                id: imgSeleccion
                                                anchors.fill: parent
                                                anchors.margins: 4
                                                source: raiz.pestanaNuevo === "acciones" ? "" : raiz.iconoApp(raiz.nuevoIcono)
                                                sourceSize.width: 42
                                                sourceSize.height: 42
                                                fillMode: Image.PreserveAspectFit
                                                asynchronous: true
                                                smooth: true
                                                visible: raiz.pestanaNuevo !== "acciones" && status === Image.Ready
                                            }
                                        }

                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            Layout.minimumWidth: 0
                                            spacing: 1

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: raiz.modoComandoAvanzado
                                                      ? (raiz.nuevaEtiqueta || "Comando manual")
                                                      : raiz.pestanaNuevo === "acciones"
                                                        ? (raiz.accionSeleccionadaId !== "" ? (raiz.nuevaEtiqueta || "Acción") : "Ninguna acción")
                                                        : (raiz.nuevoAppId !== "" ? (raiz.nuevaEtiqueta || "Aplicación") : "Ninguna aplicación")
                                                color: raiz.haySeleccionNueva()
                                                       ? Paleta.onSurface
                                                       : Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(12)
                                                font.bold: true
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 0
                                                text: raiz.modoComandoAvanzado
                                                      ? "Modo avanzado"
                                                      : raiz.pestanaNuevo === "acciones"
                                                        ? (raiz.accionSeleccionadaId !== ""
                                                           ? (raiz.teclaAccionSeleccionada !== "" ? "Acción seleccionada · extra" : "Acción seleccionada")
                                                           : "Elige una acción de la lista")
                                                        : (raiz.nuevoAppId !== "" ? "Aplicación seleccionada" : "Elige una aplicación de la lista")
                                                color: raiz.haySeleccionNueva()
                                                       ? Paleta.primary
                                                       : Paleta.onSurfaceVariant
                                                font.family: raiz.fuenteUI
                                                font.pixelSize: raiz.fs(9)
                                                elide: Text.ElideRight
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: "Nombre del atajo"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        text: raiz.nuevaEtiqueta
                                        onTextChanged: if (raiz.nuevaEtiqueta !== text) raiz.nuevaEtiqueta = text
                                        Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                    }
                                }

                                Text {
                                    visible: raiz.modoComandoAvanzado
                                    text: "Comando manual"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                }

                                Rectangle {
                                    visible: raiz.modoComandoAvanzado
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(10)
                                    }
                                    TextInput {
                                        id: comandoInput
                                        anchors.fill: parent
                                        anchors.margins: 9
                                        verticalAlignment: TextInput.AlignVCenter
                                        color: Paleta.onSurface
                                        selectionColor: Paleta.primary
                                        selectedTextColor: Paleta.surface
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
                                        text: raiz.nuevoComando
                                        onTextChanged: if (raiz.nuevoComando !== text) raiz.nuevoComando = text
                                        Keys.onEscapePressed: raiz.cerrarDialogoNuevo()
                                    }
                                }

                                Text {
                                    text: "Combinación de teclas"
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: (raiz.nuevaTecla !== "" && raiz.capturandoId !== "__nuevo__") ? 13 : 11
                                        font.bold: true
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(11)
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
                                    Layout.minimumWidth: 0
                                    text: "Mantén pulsado SUPER, CTRL, ALT o SHIFT mientras eliges la tecla. Esc cancela la captura."
                                    color: Paleta.onSurfaceVariant
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    wrapMode: Text.WordWrap
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    visible: raiz.pestanaNuevo === "acciones"
                                    text: raiz.teclaAccionSeleccionada !== ""
                                          ? "Se añade una combinación extra; la combinación actual de la acción se conserva."
                                          : "Se asignará una combinación a esta acción, que aún no tiene atajo."
                                    color: Paleta.primary
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(9)
                                    wrapMode: Text.WordWrap
                                }

                                Text {
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
                                    visible: raiz.errorNuevo !== ""
                                    text: raiz.errorNuevo
                                    color: Paleta.error
                                    font.family: raiz.fuenteUI
                                    font.pixelSize: raiz.fs(10)
                                    font.bold: true
                                    wrapMode: Text.WordWrap
                                }

                                Item { Layout.fillHeight: true }

                                Rectangle {
                                    visible: raiz.pestanaNuevo === "aplicaciones"
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 0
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
                                        font.family: raiz.fuenteUI
                                        font.pixelSize: raiz.fs(9)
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
                                    Layout.minimumWidth: 0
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
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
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
                                        border.color: (areaGuardarNuevo.containsMouse || raiz.puedeGuardarNuevo())
                                                      ? Paleta.primary
                                                      : Paleta.outlineVariant
                                        Text {
                                            anchors.centerIn: parent
                                            text: "Crear atajo"
                                            color: raiz.puedeGuardarNuevo()
                                                   ? Paleta.primary
                                                   : Paleta.onSurface
                                            font.family: raiz.fuenteUI
                                            font.pixelSize: raiz.fs(10)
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
