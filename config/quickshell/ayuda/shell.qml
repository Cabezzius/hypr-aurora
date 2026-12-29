import QtQuick
import QtQuick.Layouts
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
    WlrLayershell.namespace: "hypr-ayuda"
    WlrLayershell.keyboardFocus: raiz.abierto ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property bool abierto: false

    property var atajosVentanas: [
        { k: "SUPER + Q", d: "Abrir terminal (kitty)" },
        { k: "SUPER + E", d: "Abrir el explorador de archivos (Dolphin)" },
        { k: "SUPER + R", d: "Lanzador rápido de aplicaciones (hyprlauncher)" },
        { k: "SUPER + ALT + R", d: "Menú de aplicaciones por categorías con iconos" },
        { k: "SUPER + C", d: "Cerrar la ventana activa" },
        { k: "SUPER + V", d: "Convertir la ventana en flotante o volver a mosaico" },
        { k: "SUPER + F", d: "Maximizar o restaurar (respeta la barra y los huecos)" },
        { k: "SUPER + CTRL + F", d: "Pantalla completa real (oculta barra y huecos)" },
        { k: "SUPER + flechas", d: "Mover la ventana activa a izquierda/derecha/arriba/abajo (intercambia o agrupa sin mover el resto)" },
        { k: "ALT + flechas", d: "Mover el foco entre ventanas" },
        { k: "SUPER + 1…0", d: "Cambiar al espacio de trabajo 1–10" },
        { k: "SUPER + SHIFT + 1…0", d: "Mover la ventana activa al espacio 1–10" },
        { k: "SUPER + CTRL + flechas", d: "Cambiar al espacio anterior / siguiente existente" },
        { k: "SUPER + ALT + 1 / 2", d: "Ir al espacio 11 (layout master) / 12 (scrolling)" },
        { k: "SUPER + ALT + SHIFT + 1 / 2", d: "Mover la ventana al espacio 11 / 12" },
        { k: "SUPER + ALT + flechas/C/M/F", d: "Orientación, centro, maestra y ajuste según el layout activo" },
        { k: "SUPER + ALT + S", d: "Alternar el layout del espacio activo entre scrolling y dwindle" },
        { k: "SUPER + SHIFT + flechas", d: "Mover ventana en esa dirección (intercambia/agrupa en mosaico; mitad si está sola)" },
        { k: "SUPER + SHIFT + F", d: "Mover la ventana a un espacio nuevo a pantalla completa" },
        { k: "SUPER + + / -", d: "Crecer o encoger la ventana (en master cambia la proporción)" },
        { k: "SUPER + S / SHIFT + S", d: "Mostrar el scratchpad / mover la ventana al scratchpad" },
        { k: "SUPER + Tab", d: "Overview de espacios y ventanas (Quickshell)" },
        { k: "Alt + Tab", d: "Selector de ventanas abiertas con iconos (wofi)" }
    ]

    property var atajosRaton: [
        { k: "SUPER + clic izq.", d: "Arrastrar la ventana para moverla" },
        { k: "SUPER + clic der.", d: "Arrastrar para redimensionar la ventana" },
        { k: "SUPER + rueda", d: "Cambiar de espacio de trabajo con la rueda" },
        { k: "3 dedos ↔", d: "Gesto táctil horizontal para cambiar de espacio" },
        { k: "Rueda en Waybar", d: "Subir/bajar volumen o brillo; clic derecho en brillo = 100 %" },
        { k: "Clic der. red", d: "Menú de red: estado, activar/desactivar conexiones, editor" },
        { k: "Clic der. volumen", d: "Abrir el mezclador de audio por aplicaciones (wofi)" },
        { k: "Clic der. apagado", d: "Menú de sesión: bloquear, suspender, reiniciar, apagar…" },
        { k: "Clic en Waybar", d: "Micrófono: silenciar · No molestar: alternar · Ojo: inhibir inactividad · Punto rojo: parar grabación" }
    ]

    property var atajosSistema: [
        { k: "F1 / SUPER + F1", d: "Mostrar o cerrar esta ventana de ayuda" },
        { k: "SUPER + ALT + D", d: "Panel de control gráfico (audio, brillo, acciones, sistema)" },
        { k: "SUPER + ALT + W", d: "Selector de fondo de pantalla con vista previa (matugen)" },
        { k: "SUPER + ALT + V", d: "Mezclador de audio por aplicaciones (wofi + zenity)" },
        { k: "SUPER + L", d: "Bloquear la pantalla (hyprlock)" },
        { k: "SUPER + M", d: "Apagar o cerrar sesión (hyprshutdown)" },
        { k: "SUPER + ALT + N", d: "Activar/desactivar el modo No molestar (mako)" },
        { k: "SUPER + SHIFT + C", d: "Cuentagotas: elige un píxel y copia su color hex" },
        { k: "SUPER + SHIFT + E", d: "Selector de emojis con búsqueda; copia al portapapeles" },
        { k: "SUPER + SHIFT + V", d: "Historial del portapapeles (cliphist)" },
        { k: "Impr Pant", d: "Captura de región y abrir el editor swappy" },
        { k: "SUPER + Impr Pant", d: "Captura de la ventana activa" },
        { k: "SUPER + SHIFT + Impr Pant", d: "Captura del monitor completo" },
        { k: "SUPER + SHIFT + R", d: "Grabar o detener la grabación de pantalla completa" },
        { k: "SUPER + ALT + SHIFT + R", d: "Grabar o detener una región seleccionada con slurp" },
        { k: "Teclas multimedia", d: "Volumen, silencio, micrófono y control de reproducción" },
        { k: "Teclas de brillo", d: "Ajustar el brillo del monitor ±5 % (DDC/CI)" }
    ]

    property var usoRapido: [
        "Atajos personalizables: en el panel de control pulsa «Atajos», filtra por grupo, pulsa «Cambiar» (o «Asignar» en las acciones sin atajo) y pulsa la nueva combinación. Se guardan en ~/.config/hypr/atajos_usuario.lua y se aplican al momento. Los atajos con combinación asignada aparecen resaltados en color en la lista.",
        "Atajos nuevos: pulsa «+ Nuevo atajo» y elige la pestaña «Aplicaciones» (busca y elige una app con su icono) o «Acciones» (138 acciones: ventanas, espacios, layout, grupos/pestañas, paneles, escritorio, sistema y capturas). Selecciona, pulsa «Capturar tecla» y «Crear atajo»; si la acción aún no tenía atajo se le asigna y si ya lo tenía se añade una combinación extra. Se guardan en ~/.config/hypr/atajos_custom.lua y se borran con «Borrar».",
        "Ajustes y perfiles: botón «Ajustes» en el panel → perfiles de escritorio (Rendimiento, Equilibrado, Bonito), de entrada (Touchpad, Ratón, Teclado puro), combinaciones rápidas (Clásico, Portátil, Sobremesa, Foco), perfiles automáticos (batería → Rendimiento, corriente → Bonito; touchpad detectado → Touchpad, si no → Ratón) y **Barra (Waybar)** movible a arriba, abajo, izquierda o derecha con grosor configurable, adaptando Hyprland y mako automáticamente. Incluye márgenes entre ventanas y exterior, borde, redondeo, opacidades, blur, sombras, animaciones, smart gaps, redimensionar desde el borde, layout (dwindle/master/scrolling), ancho de columna en scrolling, escala de fuente, fuente de la interfaz (panel, Waybar, wofi, mako y bloqueo), force split, sensibilidad del puntero, scroll natural, toque y drag lock del touchpad, foco del puntero, Bloq Num, idioma del teclado y opciones XKB. En la pestaña «Interfaz, ventanas y teclado» hay además la tarjeta **PANTALLA** con el interruptor «Apagar la pantalla», que apaga el monitor aunque la inactividad esté inhibida y lo vuelve a encender al detectar actividad (con Steam abierto no apaga, porque su interfaz se rompería). Se aplican y guardan solos en ~/.config/hypr/ajustes_usuario.lua; botón «Restablecer ajustes». Por consola: hypr-ajustes --perfil portatil|foco|rendimiento|touchpad... y hypr-perfil-auto --escritorio on|off / --entrada on|off / --status.",
        "Temas: botón «Temas» en el panel → miniaturas de los 8 fondos libres incluidos (y los que añadas) con botón «Importar fondos» para copiar imágenes propias, paleta Automática (10 esquemas de matugen: Tonal Spot, Vibrante, Expresivo, Fiel, Contenido, Neutro, Monocromo, Arcoíris, Ensalada de frutas, Inteligente; modo Oscuro/Claro/Automático y contraste) o Temas famosos (Catppuccin Mocha/Latte, Tokyo Night, Gruvbox Dark, Nord, Rosé Pine, Dracula, Everforest, Kanagawa Wave, One Dark, Solarized Dark, Monokai). Pulsa «Aplicar tema» y se guarda en ~/.config/hypr/tema_usuario.json; Waybar, wofi, mako, bordes y paneles se regeneran. La tarjeta «Rotación automática» de la vista Temas permite cambiar de fondo cada cierto tiempo (presets 5m/15m/30m/1h/2h/6h/24h o minutos personalizados); con paleta Automática también cambian los colores y con tema famoso se mantiene la paleta fija.",
        "Red y Bluetooth: botón «Red/BT» en el panel → escanea y conecta Wi-Fi (con diálogo de contraseña), activa/desactiva Wi-Fi, Ethernet/VPN y Bluetooth, empareja/conecta dispositivos y abre «Conexiones de red» o el asistente Bluetooth. En Waybar: clic en red abre el panel Red/BT; clic derecho menú de red; clic central Conexiones de red. En Bluetooth: clic enciende/apaga, clic derecho añadir dispositivo, clic central panel Red/BT.",
        "Aplicaciones: SUPER+ALT+R abre el menú por categorías: el ratón no se mueve al abrirlo ni al entrar en un submenú, la fila que tiene debajo sale resaltada y el clic la activa; la rueda del ratón mueve la selección y, si la has movido con rueda o teclado, el clic la respeta. La categoría Configuración abre el panel de control y sus vistas (atajos, ajustes, temas, red y notificaciones). SUPER+R el lanzador rápido y el icono Arch de Waybar el menú visual.",
        "Espacios y layouts: 1–5 son persistentes; 11 es master y 12 scrolling (SUPER+ALT+1/2). Con una sola ventana no hay huecos ni borde (smart gaps) y las nuevas van a la derecha/abajo.",
        "Notificaciones: caducan solas a los 5 s (también las que piden no caducar) y quedan en el historial (hasta 100). El icono 󰋚 de Waybar junto a la campana muestra el total: clic abre la vista Notificaciones del panel y clic derecho descarta las visibles. También se abre desde «Ver historial de notificaciones» en el panel principal.",
        "Panel de control (SUPER+ALT+D): volumen maestro, selección de salida de audio, mezcla por aplicación, brillo, botones de acciones rápidas, estado de CPU, RAM, GPU, red y monitor, e historial de notificaciones.",
        "Overview (SUPER+Tab): vista general por espacios; clic en una ventana o espacio para ir; botones rápidos Bloquear, Fondo y Sesión.",
        "Fondos y tema (SUPER+ALT+W): aplica hyprpaper y actualiza el fondo de hyprlock; matugen regenera Waybar, wofi, mako, los colores de la pantalla de bloqueo (hyprlock), bordes de Hyprland y los paneles Quickshell.",
        "Capturas (Impr Pant): swappy permite anotar y recortar; Ctrl+S guarda en ~/Imágenes/Capturas y Ctrl+C copia al portapapeles.",
        "Grabación (SUPER+SHIFT+R / SUPER+ALT+SHIFT+R): se guarda en ~/Vídeos/Grabaciones; mientras graba no se bloquea la pantalla; clic en el punto rojo de Waybar para detener.",
        "Inactividad: a los 4 min el brillo baja al 60 %, a los 4,5 min al 35 %, a los 5 min se bloquea y a los 6 min se apaga la pantalla. Usa el ojo de Waybar o «Inhibir inactividad» en el panel para evitarlo.",
        "Sonido y brillo: rueda del ratón en Waybar para volumen/brillo; clic para silenciar o ±5 %; clic derecho en volumen abre el mezclador; la salida de audio se elige desde el panel; teclas multimedia y de brillo del teclado.",
        "Waybar: clic en red abre el panel Red/BT, clic derecho menú de red y clic central Conexiones de red; clic en Bluetooth enciende/apaga, clic derecho asistente Bluetooth y clic central panel Red/BT; clic derecho en volumen (mezclador) y apagado (sesión); el resto de módulos muestran tooltips detallados al pasar el ratón."
    ]

    function abrir() {
        timerMatar.stop()
        raiz.abierto = true
        raiz.visible = true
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

    Process { id: procMatar; running: false }

    Timer {
        id: timerMatar
        interval: 220
        repeat: false
        onTriggered: {
            procMatar.command = ["pkill", "-f", "(^|/)(qs|quickshell) -n -c ayuda -d$"]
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
            }
        }
    }

    IpcHandler {
        target: "ayuda"

        function toggle(): void { raiz.alternar() }
        function open(): void { raiz.abrir() }
        function close(): void { raiz.cerrar() }
        function isOpen(): bool { return raiz.abierto }
        function irAlInicio(): void { flick.contentY = 0 }
        function irAlFinal(): void {
            flick.contentY = Math.max(0, flick.contentHeight - flick.height)
        }
        function desplazar(y: real): void {
            flick.contentY = Math.max(0, Math.min(Math.max(0, flick.contentHeight - flick.height), y))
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
        width: Math.min(1520, parent.width - 80)
        height: Math.min(940, parent.height - 60)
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
            spacing: 12

            // ---------- Cabecera ----------
            RowLayout {
                Layout.fillWidth: true
                spacing: 18

                ColumnLayout {
                    spacing: 2
                    Text {
                        text: "AYUDA · ATAJOS Y USO"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 28
                        font.bold: true
                        font.letterSpacing: 2
                    }
                    Text {
                        text: "Escritorio Hyprland · guía rápida de teclado, ratón y uso diario"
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
                    width: 168
                    height: 34
                    radius: 10
                    color: Paleta.acentoSuave
                    border.width: 1
                    border.color: Paleta.borde
                    Text {
                        anchors.centerIn: parent
                        text: "F1 / SUPER+F1 / Esc"
                        color: Paleta.primary
                        font.family: "JetBrainsMono Nerd Font"
                        font.pixelSize: 12
                        font.bold: true
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: Paleta.borde
            }

            // ---------- Zona desplazable ----------
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true

                Flickable {
                    id: flick
                    anchors.fill: parent
                    anchors.rightMargin: 16
                    contentWidth: width
                    contentHeight: contenido.height + 12
                    clip: true
                    interactive: true
                    flickableDirection: Flickable.VerticalFlick
                    boundsBehavior: Flickable.StopAtBounds
                    WheelHandler {
                        onWheel: (event) => {
                            var maxY = flick.contentHeight - flick.height
                            if (maxY > 0)
                                flick.contentY = Math.max(0, Math.min(maxY, flick.contentY - event.angleDelta.y * 0.5))
                        }
                    }

                    RowLayout {
                        id: contenido
                        width: flick.width
                        height: implicitHeight
                        spacing: 30

                        // ===== Columna izquierda =====
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            spacing: 16

                            Text {
                                text: "VENTANAS Y ESPACIOS"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                font.bold: true
                                font.letterSpacing: 1.5
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: raiz.atajosVentanas
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 12

                                        Rectangle {
                                            Layout.preferredWidth: 248
                                            Layout.preferredHeight: 28
                                            radius: 8
                                            color: Paleta.acentoSuave
                                            border.width: 1
                                            border.color: Paleta.borde
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.k
                                                color: Paleta.primary
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.d
                                            color: Paleta.onSurface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 12
                                            lineHeight: 1.2
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }
                            }

                            Text {
                                text: "RATÓN, WAYBAR Y GESTOS"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                font.bold: true
                                font.letterSpacing: 1.5
                                Layout.topMargin: 6
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: raiz.atajosRaton
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 12

                                        Rectangle {
                                            Layout.preferredWidth: 248
                                            Layout.preferredHeight: 28
                                            radius: 8
                                            color: Paleta.acentoSuave
                                            border.width: 1
                                            border.color: Paleta.borde
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.k
                                                color: Paleta.primary
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.d
                                            color: Paleta.onSurface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 12
                                            lineHeight: 1.2
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }
                            }
                        }

                        // ===== Columna derecha =====
                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            spacing: 16

                            Text {
                                text: "ESCRITORIO Y SISTEMA"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                font.bold: true
                                font.letterSpacing: 1.5
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: raiz.atajosSistema
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 12

                                        Rectangle {
                                            Layout.preferredWidth: 248
                                            Layout.preferredHeight: 28
                                            radius: 8
                                            color: Paleta.acentoSuave
                                            border.width: 1
                                            border.color: Paleta.borde
                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.k
                                                color: Paleta.primary
                                                font.family: "JetBrainsMono Nerd Font"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData.d
                                            color: Paleta.onSurface
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 12
                                            lineHeight: 1.2
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                                height: 1
                                color: Paleta.borde
                            }

                            Text {
                                text: "CÓMO USAR EL ESCRITORIO"
                                color: Paleta.primary
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 13
                                font.bold: true
                                font.letterSpacing: 1.5
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 9

                                Repeater {
                                    model: raiz.usoRapido
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 10

                                        Text {
                                            Layout.alignment: Qt.AlignTop
                                            text: "•"
                                            color: Paleta.primary
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 14
                                            font.bold: true
                                        }

                                        Text {
                                            Layout.fillWidth: true
                                            text: modelData
                                            color: Paleta.onSurfaceVariant
                                            font.family: "JetBrainsMono Nerd Font"
                                            font.pixelSize: 12
                                            lineHeight: 1.3
                                            wrapMode: Text.WordWrap
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // Barra de desplazamiento
                Rectangle {
                    id: barraScroll
                    visible: flick.contentHeight > flick.height + 2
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
                        height: Math.max(40, parent.height * flick.visibleArea.heightRatio)
                        y: Math.max(0, Math.min(parent.height - height, flick.visibleArea.yPosition * flick.height))
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: (mouse) => {
                            var alturaScroll = flick.contentHeight - flick.height
                            if (alturaScroll > 0)
                                flick.contentY = Math.max(0, Math.min(alturaScroll, (mouse.y / barraScroll.height) * alturaScroll))
                        }
                    }
                }
            }

            // ---------- Pie ----------
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: "Rueda del ratón / touchpad o barra lateral para desplazar  ·  Esc, F1 o SUPER+F1 para cerrar"
                    color: Paleta.onSurfaceVariant
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 11
                }
                Item { Layout.fillWidth: true }
                Text {
                    text: "Guía completa: docs/guia-uso.md (repo hypr-aurora)"
                    color: Paleta.onSurfaceVariant
                    opacity: 0.8
                    font.family: "JetBrainsMono Nerd Font"
                    font.pixelSize: 10
                }
            }
        }
    }
}
