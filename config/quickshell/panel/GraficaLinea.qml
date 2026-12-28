import QtQuick
import QtQuick.Layouts
import "Colores.js" as Paleta

/// Gráfica de línea con relleno para el seguimiento de rendimiento del panel.
Rectangle {
    id: grafica

    property var valores: []
    property real minimo: 0
    property real maximo: 100
    property int maxPuntos: 60
    property color colorLinea: Paleta.primary
    property string titulo: ""
    property string valor: ""
    property string detalle: ""
    property string unidad: ""
    property bool mostrarEscala: true

    radius: 12
    color: Paleta.surfaceContainer
    border.width: 1
    border.color: Paleta.outlineVariant
    clip: true

    onValoresChanged: canvas.requestPaint()
    onVisibleChanged: if (visible) canvas.requestPaint()
    onWidthChanged: canvas.requestPaint()
    onHeightChanged: canvas.requestPaint()
    onColorLineaChanged: canvas.requestPaint()
    onMinimoChanged: canvas.requestPaint()
    onMaximoChanged: canvas.requestPaint()
    onMostrarEscalaChanged: canvas.requestPaint()

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 6

        RowLayout {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            spacing: 8

            Text {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
                text: grafica.titulo
                color: Paleta.onSurfaceVariant
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.1
            }

            Text {
                text: grafica.valor
                color: grafica.colorLinea
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 16
                font.bold: true
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 40

            Canvas {
                id: canvas
                anchors.fill: parent
                antialiasing: true

                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    var w = width
                    var h = height
                    if (w <= 4 || h <= 4)
                        return

                    var izq = grafica.mostrarEscala ? 34 : 8
                    var der = 8
                    var arr = 6
                    var abj = 18
                    var ancho = Math.max(1, w - izq - der)
                    var alto = Math.max(1, h - arr - abj)
                    var rango = Math.max(0.001, grafica.maximo - grafica.minimo)

                    ctx.font = "10px monospace"
                    ctx.textBaseline = "middle"

                    // Rejilla horizontal y etiquetas de escala
                    for (var g = 0; g <= 4; g++) {
                        var yg = arr + alto - (alto * g / 4)
                        ctx.strokeStyle = String(Paleta.outlineVariant)
                        ctx.globalAlpha = g === 0 ? 0.55 : 0.22
                        ctx.lineWidth = 1
                        ctx.beginPath()
                        ctx.moveTo(izq, yg)
                        ctx.lineTo(izq + ancho, yg)
                        ctx.stroke()
                        if (grafica.mostrarEscala) {
                            ctx.globalAlpha = 0.75
                            ctx.fillStyle = String(Paleta.onSurfaceVariant)
                            ctx.textAlign = "right"
                            var etiqueta = Math.round(grafica.minimo + rango * g / 4)
                            ctx.fillText(etiqueta + grafica.unidad, izq - 6, yg)
                        }
                    }
                    ctx.globalAlpha = 1

                    var datos = grafica.valores || []
                    var n = datos.length
                    if (n === 0) {
                        ctx.fillStyle = String(Paleta.onSurfaceVariant)
                        ctx.globalAlpha = 0.65
                        ctx.textAlign = "center"
                        ctx.fillText("Recopilando datos…", izq + ancho / 2, arr + alto / 2)
                        ctx.globalAlpha = 1
                        return
                    }

                    var paso = ancho / Math.max(1, grafica.maxPuntos - 1)
                    var inicio = grafica.maxPuntos - n
                    var puntos = []
                    for (var i = 0; i < n; i++) {
                        var v = Number(datos[i])
                        if (isNaN(v))
                            v = grafica.minimo
                        var norm = Math.max(0, Math.min(1, (v - grafica.minimo) / rango))
                        puntos.push({
                            x: izq + (inicio + i) * paso,
                            y: arr + alto - norm * alto
                        })
                    }

                    // Relleno degradado bajo la curva
                    ctx.beginPath()
                    ctx.moveTo(puntos[0].x, arr + alto)
                    for (var a = 0; a < puntos.length; a++)
                        ctx.lineTo(puntos[a].x, puntos[a].y)
                    ctx.lineTo(puntos[puntos.length - 1].x, arr + alto)
                    ctx.closePath()
                    ctx.globalAlpha = 0.14
                    ctx.fillStyle = String(grafica.colorLinea)
                    ctx.fill()
                    ctx.globalAlpha = 1

                    // Línea principal
                    ctx.beginPath()
                    ctx.moveTo(puntos[0].x, puntos[0].y)
                    for (var b = 1; b < puntos.length; b++)
                        ctx.lineTo(puntos[b].x, puntos[b].y)
                    ctx.strokeStyle = String(grafica.colorLinea)
                    ctx.lineWidth = 2
                    ctx.lineJoin = "round"
                    ctx.lineCap = "round"
                    ctx.stroke()

                    // Punto actual
                    var ultimo = puntos[puntos.length - 1]
                    ctx.beginPath()
                    ctx.arc(ultimo.x, ultimo.y, 3, 0, Math.PI * 2)
                    ctx.fillStyle = String(grafica.colorLinea)
                    ctx.fill()
                    ctx.strokeStyle = String(Paleta.surfaceContainer)
                    ctx.lineWidth = 1.5
                    ctx.stroke()

                    // Pie de tiempo
                    ctx.fillStyle = String(Paleta.onSurfaceVariant)
                    ctx.globalAlpha = 0.65
                    ctx.font = "9px monospace"
                    ctx.textAlign = "left"
                    ctx.fillText("hace 60 s", izq, h - 7)
                    ctx.textAlign = "right"
                    ctx.fillText("ahora", izq + ancho, h - 7)
                    ctx.globalAlpha = 1
                }
            }
        }

        Text {
            Layout.fillWidth: true
            Layout.minimumWidth: 0
            visible: grafica.detalle !== ""
            elide: Text.ElideRight
            text: grafica.detalle
            color: Paleta.onSurfaceVariant
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 10
        }
    }
}
