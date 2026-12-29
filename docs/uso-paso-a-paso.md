# Uso paso a paso de hypr-aurora

Guía práctica para el día a día. Si acabas de instalar el escritorio, empieza por [`instalacion.md`](instalacion.md). La referencia técnica completa está en [`guia-uso.md`](guia-uso.md).

> En esta guía usamos `~/Imágenes/fondos` como ejemplo; la carpeta real es la que devuelve `xdg-user-dir PICTURES` + `/fondos` (en un sistema en inglés suele ser `~/Pictures/fondos`). El instalador y el panel usan siempre la ruta real.

## 0. Verificar la instalación y ver la demo

Desde la carpeta del repositorio, dentro de Hyprland:

```bash
./verificar-instalacion.sh
```

Revisa que Hyprland, los servicios, Quickshell, atajos, archivos, fondos y herramientas estén correctos. Si hay algún `FAIL`, indica qué falta y suele bastar con cerrar sesión y volver a entrar.

Para ver un recorrido guiado por el escritorio (no cambia tu configuración):

```bash
./demo-aurora.sh                  # pulsa Enter para pasar de paso
./demo-aurora.sh --auto --delay 3 # se avanza solo cada 3 s
```

### Ventana de bienvenida

La primera vez que entras en Hyprland se abre automáticamente **Bienvenido a hypr-aurora**. Su contenido es dinámico: saludo y fecha, versión de Hyprland y monitor, tema/fondo/rotación, salida de audio, red, layout, CPU/RAM/uptime, primeros pasos y los atajos que tengas asignados ahora mismo.

- Ciérrala con `Esc`, clic fuera, «Entendido» o el botón ✕.
- «Abrir panel» y «Ver ayuda» la cierran y abren esas vistas.
- Se muestra una sola vez tras instalar; para volver a abrirla cuando quieras: `hypr-bienvenida`.
- Para que vuelva a aparecer automáticamente en la próxima sesión: `hypr-bienvenida --reset`.
- También está en el lanzador (`SUPER+ALT+R`) → **Configuración** → **Bienvenida y guía de inicio**.

## 1. Primer contacto: qué tienes en pantalla

Al entrar en Hyprland verás:

- **Waybar** arriba: logo/menú, espacios, ventana activa, reproductor, y a la derecha bandeja, Bluetooth, CPU, RAM, temperatura, brillo, GPU, red, volumen, micrófono, inhibidor de inactividad, grabación, notificaciones, No molestar, reloj y apagado.
- **Fondo de pantalla** gestionado por `hyprpaper` y colores generados con **matugen** a partir del fondo.
- **Tres paneles Quickshell bajo demanda**:
  - `overview` (`SUPER + Tab`): vista general de espacios y ventanas.
  - `panel` (`SUPER + ALT + D`): panel de control completo.
  - `ayuda` (`F1` o `SUPER + F1`): chuleta y consejos dentro del escritorio.

  Solo existe el proceso Quickshell de la ventana que tengas abierta; al cerrarla se libera su memoria. En reposo no hay ninguno.

Si algo no aparece, prueba a reiniciar los servicios:

```bash
hypr-panel open          # o hypr-panel rendimiento cpu
hypr-overview open
hypr-ayuda open
systemctl --user restart waybar mako hypridle hyprpaper
```

## 2. Abrir aplicaciones

1. Pulsa **`SUPER + ALT + R`** (o haz clic en el logo Arch de Waybar).
2. Se abre wofi con las categorías: Recientes, **Configuración**, Desarrollo, Juegos, Gráficos, Multimedia, Oficina, Internet, Sistema, Utilidades, Otros y Todas las aplicaciones.
3. Escribe para filtrar o usa la rueda del ratón para mover la selección.
4. Pulsa `Enter` o haz clic dentro del menú para abrir la selección; `Esc` o clic fuera para cerrar.

El ratón **no se mueve** al abrir el menú ni al entrar en un submenú: el puntero se queda donde está y la fila que tiene debajo sale resaltada desde el primer momento, así que el clic va justo a la fila que señalas. Si mueves la selección con la rueda o con el teclado, el clic respeta esa elección aunque el cursor siga encima de otra fila.

La ventana del menú **crece con el contenido**: calcula cuántas filas caben en tu monitor (16 por defecto, sin tapar la barra de Waybar) en vez de mostrar siempre un número fijo, así que las listas largas (portapapeles, fondos, muchas aplicaciones) se ven casi enteras y el resto se alcanza con la rueda o las flechas del teclado. Si prefieres más o menos filas: `hyprlauncher-menu --filas 20` (de 8 a 40).

Atajos directos útiles:

- `SUPER + Q`: abrir `kitty`.
- `SUPER + E`: abrir Dolphin.
- `SUPER + R`: lanzador rápido `hyprlauncher`.
- `ALT + Tab`: selector de ventanas abiertas con iconos.

### Atajos desde el menú de aplicaciones

Dentro de la categoría **Configuración** tienes accesos directos a:

- **Panel de control de Hyprland** (`SUPER + ALT + D`)
- **Atajos de teclado**
- **Ajustes del escritorio**
- **Temas y fondos**
- **Colores del tema**
- **Red y Bluetooth**
- **Notificaciones**
- **Portapapeles** (historial de `cliphist`)
- **Bienvenida y guía de inicio**

## 3. El panel de control (`SUPER + ALT + D`)

Se abre a pantalla completa con una tarjeta central. **Solo se cierra al pulsar `Esc`, al hacer clic fuera de la tarjeta o al pulsar de nuevo `SUPER + ALT + D`**; los clics en zonas vacías dentro de la tarjeta no lo cierran.

### Vista principal

- **Audio:**
  - **Salidas de audio:** chips horizontales con todas las salidas detectadas (`pactl list sinks`). La salida actual aparece marcada con `●`. Pulsa otra para cambiar la salida por defecto y mover las reproducciones activas a ella.
  - **Salida maestra:** icono para silenciar/activar y deslizador de volumen (0–150 %).
  - **Micrófono:** aparece si hay un micrófono real; deslizador y mute.
  - **Aplicaciones:** lista de apps reproduciendo sonido, con volumen independiente y mute por aplicación.
- **Pantalla:** deslizador de brillo DDC/CI (5–100 %) y datos del monitor.
- **Acciones:** No molestar, inhibir inactividad, grabar pantalla/región, bloquear, overview, fondo de pantalla, sesión, recargar Hyprland, reiniciar Waybar y «Ver historial de notificaciones».
- **Sistema:** tarjetas de CPU, RAM, GPU, red, monitor y sesión.

### Vista de rendimiento (CPU y gráfica)

1. Haz clic en **CPU**, **RAM** o **temperatura** de Waybar para abrir la vista **RENDIMIENTO** en **CPU y memoria** (`hypr-panel rendimiento cpu`), o en **GPU** para abrirla en **Gráfica** (`hypr-panel rendimiento gpu`). También puedes usar `hypr-panel rendimiento cpu|gpu` en consola.
2. Dentro de la vista cambia entre las pestañas **CPU y memoria** y **Gráfica**; pulsa **Actualizar** o espera: el muestreo es de 1 s mientras la vista está abierta.
3. Verás gráficas de los últimos 60 s de uso de CPU, temperatura del paquete y RAM, además de la carga 1/5/15 min y swap; en GPU, uso, temperatura, VRAM, potencia, reloj y P-state. Al salir con `Esc` o **Volver**, el panel se cierra y su proceso Quickshell se detiene.
4. El escritorio es ligero en reposo: Quickshell no consume memoria oculta, y Waybar está optimizado con NVML para la GPU, caché de brillo y refresco por señales (ver `docs/guia-uso.md`).

### Atajos de teclado

1. En la cabecera pulsa **Atajos**.
2. Verás las 138 acciones agrupadas por categoría. Filtra con los chips de grupo o entra en **Personalizados**.
3. Los atajos que **ya tienen combinación asignada** aparecen resaltados con fondo/borde de acento, una franja lateral y la tecla en color primario; los que no tienen asignación se ven oscuros con «Sin asignar».
4. Para cambiar una combinación pulsa **Cambiar** (o **Asignar** si no tiene), pulsa la nueva combinación de teclas y listo. `Esc` cancela la captura.
5. Para crear un atajo nuevo pulsa **+ Nuevo atajo**:
   - pestaña **Aplicaciones**: elige una app instalada con su icono;
   - pestaña **Acciones**: elige una acción del escritorio (ventanas, espacios, sistema…); si ya tenía atajo añade una combinación extra y si no, se la asigna.
6. Los cambios se aplican al instante y se guardan en `~/.config/hypr/atajos_usuario.lua` y `~/.config/hypr/atajos_custom.lua`. Puedes borrar un atajo personalizado con **Borrar** o restablecer los predefinidos con **Reset** / **Restablecer predefinidos**.

### Ajustes del escritorio

En el panel (`SUPER+ALT+D`), elige **Ajustes** en la **barra lateral izquierda**. La vista tiene dos pestañas: **Escritorio y barra** (perfiles, combinaciones, automáticos, barra Waybar y overview) e **Interfaz, ventanas y teclado** (apariencia, efectos, tipografía, distribución de ventanas, entrada y teclado). El panel permanece abierto al cambiar cualquier ajuste; solo se cierra al pulsar fuera de la tarjeta o con Esc desde Inicio. Empieza por **perfiles modulares** de un clic:

- **Modo de escritorio:** **Rendimiento** (sin blur, sombras ni animaciones), **Equilibrado** (por defecto) y **Bonito** (cristal, sombras, animaciones y esquinas redondeadas).
- **Perfil de entrada:** **Touchpad** (scroll natural, toque, clic por dedos, drag lock y gestos), **Ratón** (puntero clásico) y **Teclado puro** (el foco no sigue al ratón).
- **Combinaciones rápidas:** **Clásico** (Equilibrado + Ratón), **Portátil** (Bonito + Touchpad), **Sobremesa** (Bonito + Ratón) y **Foco** (Rendimiento + Teclado puro); aplican ambos ámbitos de una vez.
- **Perfiles automáticos:** activa **Escritorio automático** (batería → Rendimiento, corriente → Bonito) y/o **Entrada automática** (touchpad detectado → Touchpad, si no → Ratón). Vienen desactivados por defecto; al activarlos se aplica el perfil y queda un daemon ligero que reacciona cuando cambia la energía o se conecta/desconecta un touchpad.
- Si cambias un ajuste a mano, el perfil de ese ámbito pasa a **Personalizado**; los perfiles no tocan fuente, layout, teclado ni atajos.
- **Barra (Waybar):** elige **Arriba**, **Abajo**, **Izquierda** o **Derecha**, ajusta el **grosor** y la **opacidad del fondo** (20–100 %); Hyprland reserva el hueco y adapta ventanas/mitades, en lateral los espacios se apilan y cada módulo queda en una cajita centrada que se adapta al grosor, y mako cambia su anclaje para no solaparse.
- **Overview (SUPER+Tab):** activa o desactiva **Vista previa de los espacios de trabajo**; activada muestra un mini-mapa en vivo de las ventanas de cada espacio (con respaldo de la clase si no hay captura) y desactivada la lista de títulos.
- **Waybar:** activa o desactiva **Vista previa al pasar por los espacios de Waybar**; activada, al pasar el puntero por un icono de espacio de la barra aparece su miniatura en vivo junto a la barra; desactivada no se muestra y se detiene el proceso de vista previa.
- Debajo puedes ajustar márgenes, borde, redondeo, opacidades, blur, sombras, animaciones, smart gaps, redimensionar desde el borde, conservar división, sensibilidad y scroll del touchpad, foco del puntero, layout, `force_split`, distribución del teclado, opciones XKB, fuente y escala de fuente.
- Al final de la columna izquierda está la tarjeta **PANTALLA**, con el interruptor **«Apagar la pantalla»**: apaga el monitor al instante aunque la inactividad esté inhibida (por ejemplo, con el ojo de «Inhibir inactividad» activado). La pantalla se vuelve a encender sola en cuanto mueves el ratón; para que también la despierte el teclado, añade tu usuario al grupo `input` (`sudo usermod -aG input $USER` y cierra sesión). **Con Steam abierto no apaga**: su interfaz es X11 y se rompe al apagar y encender el monitor, así que avisa y no hace nada.
- También por consola: `hypr-ajustes --perfil rendimiento`, `--perfil bonito`, `--perfil touchpad`, `--perfil portatil`, `--perfil foco`, `--perfil rendimiento touchpad`, etc. Para los automáticos: `hypr-perfil-auto --escritorio on|off`, `--entrada on|off` y `--status`. Para la barra: `hypr-barra --list`, `--set-posicion left`, `--set-grosor 72`.

Cada cambio se guarda en `~/.config/hypr/ajustes_usuario.lua` y se aplica con `hyprctl reload`, revirtiendo si Hyprland devuelve errores.

### Colores del tema (paleta personalizada)

Botón **Colores** en la cabecera del panel (o `hypr-panel colores`):

1. Selecciona uno de los **15 roles** (Primario, Secundario, Terciario, Error, fondos, textos, contornos…) en la lista de la izquierda.
2. Ajusta su color con los **deslizadores R, G y B** o escribe un valor **#RRGGBB** en el campo Hex (se actualiza en vivo al completar un hex válido y con Enter). La vista previa grande, la tira de colores y la **vista previa en vivo (sin aplicar)** —mini barra, mini panel, botones, textos, error y notificación— se actualizan al instante sin cambiar el tema real.
3. **Capturar tema actual** copia los colores que tienes aplicados ahora mismo como punto de partida; **Descartar cambios** vuelve a la última paleta guardada.
4. **Guardar un tema:** escribe un nombre en **Nombre del tema** y pulsa **Guardar tema** (o Enter). Se guarda en `~/.config/hypr/temas_personalizados.json`; si repites nombre se actualiza. En **Mis temas guardados** puedes pulsar **Usar** para cargar sus colores en el editor y la vista previa sin aplicar aún, o **Borrar** para eliminarlo. Puedes guardar tantos temas como quieras.
5. Pulsa **Aplicar paleta personalizada**: se guarda el borrador en `~/.config/hypr/paleta_personalizada.json`, el tema pasa a **Personalizada** y matugen regenera Waybar, wofi, mako, bordes de Hyprland, hyprlock y Quickshell. El panel se reinicia para cargar los colores.
6. En **Temas → Tipo de paleta → Personalizada** puedes volver a aplicar tu paleta personalizada con cualquier fondo o abrir de nuevo el editor. Por consola: `hypr-wallpaper --guardar-tema "Mi tema"`, `--aplicar-tema-guardado "Mi tema"` y `--borrar-tema "Mi tema"`.

### Temas y fondos

Botón **Temas** en la cabecera. La vista **TEMAS Y COLORES** tiene:

1. **Miniaturas de fondos** de `~/Imágenes/fondos`: pulsa uno para seleccionarlo.
2. **Importar fondos:** pulsa el botón, el panel se oculta y se abre el selector de archivos de zenity; elige una o varias imágenes (PNG, JPG, JPEG, WEBP o BMP). Se copian a la carpeta de fondos sin sobrescribir (si repites nombre añade `-2`, `-3`…) y el panel vuelve a la vista Temas con el primer fondo importado seleccionado.
3. **Rotación automática:**
   - botón **Activada / Desactivada** para pausar o reanudar;
   - chips de intervalo `5m`, `15m`, `30m`, `1h`, `2h`, `6h`, `24h` o escribe un número de minutos (1–43200) en el campo «Cada [] min»;
   - si la rotación está desactivada, elegir un intervalo o editar los minutos la activa automáticamente;
   - cada ciclo pasa al siguiente fondo en orden alfabético.
4. **Tipo de paleta:**
   - **Automática (fondo)** + esquema de matugen, modo oscuro/claro/automático y contraste: los colores del escritorio cambian al cambiar de fondo (o de tema).
   - **Temas famosos** (Catppuccin, Tokyo Night, Gruvbox, Nord, Rosé Pine, Dracula, Everforest, Kanagawa, One Dark, Solarized Dark, Monokai): paleta fija; el fondo cambia, pero los colores se mantienen.
5. Pulsa **Aplicar tema**. Se actualiza hyprpaper, hyprlock, Waybar, wofi, mako, bordes de Hyprland y los paneles Quickshell; el panel se reinicia para cargar la paleta nueva.

Consejo: si quieres que la rotación automática también cambie los colores cada vez, usa paleta **Automática**; con un tema famoso solo rotará el fondo.

### Red y Bluetooth

Botón **Red/BT** (o `hypr-panel red`):

- activa/desactiva Wi-Fi, busca redes, conéctate a una red escribiendo la contraseña en el diálogo integrado o desconéctate;
- activa/desactiva Bluetooth, busca dispositivos, empareja/conecta/desconecta, o abre «Añadir dispositivo» (`bluedevil-wizard`);
- revisa conexiones (Ethernet/VPN) y actívalas/desactívalas, o abre «Conexiones de red…» (`nm-connection-editor`).

Sin adaptador Wi-Fi o Bluetooth la vista lo indica y desactiva los botones que no se pueden usar; las conexiones por cable siguen disponibles.

### Notificaciones

- Las notificaciones aparecen con **mako** debajo de la barra, caducan solas y se guardan en un historial de hasta 100.
- En Waybar, el icono `󰋚` junto a la campana muestra el contador total:
  - clic izquierdo: abre la vista **Notificaciones** del panel;
  - clic derecho: descarta las visibles.
- En la vista Notificaciones puedes copiar una notificación, actualizar la lista o descartar las visibles.
- `SUPER + ALT + N` o la campana de Waybar activan/desactivan **No molestar**.

## 4. Mover y organizar ventanas

| Quiero… | Atajo |
|---|---|
| Mover el foco a otra ventana | `ALT + ←/→/↑/↓` |
| Mover la ventana activa en esa dirección (intercambia o agrupa en mosaico) | `SUPER + ←/→/↑/↓` |
| Mover/intercambiar en mosaico; si está sola, colocarla en una mitad flotante | `SUPER + SHIFT + ←/→/↑/↓` |
| Cerrar la ventana activa | `SUPER + C` |
| Alternar flotante/mosaico | `SUPER + V` |
| Maximizar/restaurar (respeta barra y huecos) | `SUPER + F` |
| Pantalla completa real | `SUPER + CTRL + F` |
| Agrandar / encoger ventana | `SUPER + +` / `SUPER + -` |
| Mover/redimensionar con el ratón | `SUPER` + arrastrar botón izquierdo/derecho |
| Ir a los espacios 1–10 | `SUPER + 1…0` |
| Mover la ventana a los espacios 1–10 | `SUPER + SHIFT + 1…0` |
| Espacio anterior/siguiente | `SUPER + CTRL + ←/→/↑/↓` o `SUPER` + rueda |
| Ir al espacio 11 (master) / 12 (scrolling) | `SUPER + ALT + 1` / `SUPER + ALT + 2` |
| Mostrar/ocultar workspace especial `magic` | `SUPER + S` |
| Alternar el layout del espacio activo entre scrolling y dwindle | `SUPER + ALT + S` |

Además:

- **Overview:** `SUPER + Tab` muestra tarjetas por espacio con ventanas clicables.
- **Scrolling:** `SUPER + ALT + ←/→` navega columnas; `SUPER + ALT + F` ajusta la columna activa a todo el ancho; `SUPER + ALT + M` promueve la ventana a columna propia.
- **Master:** `SUPER + ALT + M` intercambia con la maestra; `SUPER + ALT + C` centra la orientación; `+/-` ajusta la proporción maestra/esclavas.

## 5. Capturas, grabación y portapapeles

- `Impr Pant`: captura de región con `slurp` → se abre **swappy** para anotar/guardar.
- `SUPER + Impr Pant`: captura de la ventana activa → swappy.
- `SUPER + SHIFT + Impr Pant`: captura de la pantalla completa → swappy.
- `SUPER + SHIFT + R`: empezar/detener grabación del monitor completo (`wf-recorder`).
- `SUPER + ALT + SHIFT + R`: grabar/detener una región.
- Durante la grabación aparece un indicador rojo en Waybar; clic para detener.
- `SUPER + SHIFT + V`: historial del portapapeles (`cliphist`) estilizado. También desde el menú (`SUPER + ALT + R`) → **Configuración** → **Portapapeles**.
- `SUPER + SHIFT + E`: selector de emojis; al elegir copia al portapapeles.
- `SUPER + SHIFT + C`: cuentagotas (`hyprpicker`); copia el color hex y avisa.

Las capturas se guardan en `~/Imágenes/Capturas` y las grabaciones en `~/Vídeos/Grabaciones`.

## 6. Pantalla de bloqueo, inactividad y sesión

- `SUPER + L` bloquea la pantalla con **hyprlock** (fondo desenfocado, reloj, fecha y cuadro de contraseña con los colores del tema).
- `hypridle` atenúa la pantalla a los 4 min, baja más a los 4,5 min, bloquea a los 5 min y apaga la pantalla a los 6 min.
- El ojo de Waybar o «Inhibir inactividad» en el panel evitan el bloqueo mientras lo necesites (también se activa solo mientras grabas).
- Mientras el cliente de **Steam** está abierto, un vigilante (`hypr-steam-guard`) mantiene la pantalla encendida: la interfaz de Steam usa X11 y se rompe si el monitor se apaga y se vuelve a encender. Con Steam cerrado, la pantalla vuelve a atenuarse y apagarse como siempre.
- Si necesitas apagar la pantalla a mano, usa el interruptor **«Apagar la pantalla»** de Ajustes → *Interfaz, ventanas y teclado* → **PANTALLA**. Se enciende de nuevo al mover el ratón. Con Steam abierto no se apaga, porque su interfaz se rompería: en ese caso conviene dejar que el cliente se cierre solo o apagar el equipo.
- `SUPER + M`: menú de apagado/sesión (`hyprshutdown`); el botón ⏻ de Waybar hace lo mismo y su clic derecho abre `hypr-session-menu`.

## 7. Waybar: clics rápidos

- **Logo Arch:** clic izquierdo → menú por categorías; clic derecho → `hyprlauncher`.
- **Espacios:** clic para ir.
- **Reproductor:** clic play/pausa; rueda siguiente/anterior.
- **CPU, RAM y temperatura:** clic → vista **Rendimiento** (CPU y memoria) con gráficas de los últimos 60 s.
- **GPU:** clic → vista **Rendimiento** en la pestaña **Gráfica** (uso, temperatura y VRAM).
- **Red:** clic → panel Red/BT; clic derecho → menú de red; clic central → `nm-connection-editor`.
- **Bluetooth:** clic → encender/apagar; clic derecho → asistente Bluetooth; clic central → panel Red/BT.
- **Volumen:** rueda ±5 %, clic silenciar, clic derecho → mezclador de audio (`hypr-mixer`).
- **Micrófono:** clic silenciar/activar, clic derecho → mezclador.
- **Brillo:** rueda o clic ±5 %, clic derecho → 100 %.
- **Notificaciones (`󰋚`):** clic → vista Notificaciones; clic derecho → descartar visibles.
- **No molestar (campana):** clic → activar/desactivar.
- **Inhibidor:** clic → activar/desactivar.
- **Grabación:** clic → detener.
- **Reloj:** tooltip con calendario; clic → notificación con la fecha.
- **Apagado (⏻):** clic → `hyprshutdown`; clic derecho → menú de sesión.

## 8. Comandos útiles por consola

```bash
# Fondos y temas
hypr-wallpaper --list
hypr-wallpaper --set ~/Imágenes/fondos/fondo-aurora.png --paleta auto --modo dark
hypr-wallpaper --import foto1.png foto2.jpg
hypr-wallpaper --rotacion on 30      # activar cada 30 min
hypr-wallpaper --rotacion minutos 60
hypr-wallpaper --rotacion off
hypr-wallpaper --rotacion estado
hypr-wallpaper --siguiente           # aplicar el siguiente fondo ahora

# Audio
hypr-mixer --list
hypr-mixer --set-sink NOMBRE_DE_SALIDA

# Atajos y ajustes
hypr-atajos --list
hypr-atajos --set ID "SUPER + ALT + K"
hypr-ajustes --list
hypr-ajustes --set gaps_in 8
hypr-ajustes --perfil rendimiento
hypr-ajustes --perfil bonito
hypr-ajustes --perfil touchpad
hypr-ajustes --perfil teclado
hypr-ajustes --perfil portatil
hypr-ajustes --perfil foco
hypr-ajustes --perfil rendimiento touchpad
hypr-perfil-auto --status
hypr-perfil-auto --escritorio on
hypr-perfil-auto --entrada on

# Barra (Waybar)
hypr-barra --list
hypr-barra --set-posicion left
hypr-barra --set-grosor 72
hypr-barra --set-posicion top

# Panel y vistas
hypr-panel open
hypr-panel atajos
hypr-panel ajustes
hypr-panel temas
hypr-panel red
hypr-panel notificaciones
hypr-panel rendimiento cpu
hypr-panel rendimiento gpu
hypr-panel status

# Rendimiento (JSON para pruebas)
hypr-rendimiento --datos
```

## 9. Dónde están tus cosas

- Configuración de Hyprland: `~/.config/hypr/hyprland.lua`
- Atajos personalizados: `~/.config/hypr/atajos_usuario.lua` y `atajos_custom.lua`
- Ajustes visuales: `~/.config/hypr/ajustes_usuario.lua`
- Tema y rotación: `~/.config/hypr/tema_usuario.json` y `rotacion_fondo.json`
- Colores de hyprlock: `~/.config/hypr/hyprlock-colores.conf` (generado por matugen)
- Fondos: `~/Imágenes/fondos/`
- Capturas: `~/Imágenes/Capturas/`
- Grabaciones: `~/Vídeos/Grabaciones/`
- Logs de Quickshell: `/run/user/1000/quickshell/by-id/*/log.log`
- Logs de servicios: `journalctl --user -u waybar -n 30` (o `mako`, `hyprpaper`…)

## 10. Si algo no responde

- **La ayuda no sale:** `hypr-ayuda --restart`; comprueba que `F1` está en `hyprctl binds -j`.
- **El panel no sale:** `hypr-panel open` (o `hypr-panel rendimiento cpu`); `qs list --all` debe mostrar solo `panel` mientras está abierto y quedarse vacío al cerrarlo. `hypr-panel --restart` solo actúa si está abierto.
- **Un menú wofi no sale:** `rm -f /run/user/1000/hyprlauncher-menu.lock; pkill -x wofi`.
- **El fondo no cambia:** `systemctl --user restart hyprpaper` y revisa `~/.config/hypr/hyprpaper.conf`.
- **No cambian los colores al cambiar de fondo:** estás en un tema famoso (paleta fija); elige **Automática (fondo)** en Temas y pulsa «Aplicar tema».
- **La rotación no cambia el fondo:** `hypr-wallpaper --rotacion estado` y `systemctl --user status hypr-wallpaper-rotate.service`; recuerda que debe haber al menos dos fondos en `~/Imágenes/fondos/`.
- **El brillo no cambia:** `ddcutil detect --brief` y `hypr-brightness --status`.
- **Sin sonido en apps:** `systemctl --user is-active pipewire pipewire-pulse wireplumber` y prueba a elegir otra salida en el panel.
- **Más ayuda:** pulsa `F1` dentro del escritorio, abre `hypr-bienvenida` o revisa [`guia-uso.md`](guia-uso.md).
