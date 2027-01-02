# Guía del escritorio Hyprland

Fecha: 27-dic-2026 · Hyprland 0.57.2 (config en Lua) · Arch Linux · guía del equipo de prueba (ajusta nombres de monitor/dispositivo a tu hardware)

Esta guía documenta todo lo que se ha configurado en el escritorio, dónde está cada archivo, cómo se ha hecho y cómo mantenerlo o cambiarlo.

> Si es tu primera vez, empieza por [`instalacion.md`](instalacion.md) y [`uso-paso-a-paso.md`](uso-paso-a-paso.md); esta guía es la referencia completa.

---

## 1. Mapa rápido de archivos

### Configuración principal
| Archivo | Qué contiene |
|---|---|
| `~/.config/hypr/hyprland.lua` | Config completa de Hyprland: atajos, autostart, reglas de workspace, regla de capa de wofi, etc. |
| `~/.config/hypr/hyprpaper.conf` | Fondo de pantalla (`fondo-aurora.png`, monitor HDMI-A-1). |
| `~/.config/hypr/hypridle.conf` | Bloqueo a los 5 min y apagado de pantalla a los 6 min. |
| `~/.config/hypr/hyprlock.conf` | Pantalla de bloqueo (reloj, fecha, campo de contraseña); carga los colores del tema con `source = ~/.config/hypr/hyprlock-colores.conf`. |
| `~/.config/hypr/hyprlock-colores.conf` | Variables de color de hyprlock generadas por matugen a partir del fondo/tema (no editar a mano). |
| `~/.config/hypr/hyprlauncher.conf` | Lanzador hyprlauncher: muestra todas las apps al abrir. |
| `~/.config/waybar/config.jsonc` y `style.css` | Barra Waybar (arriba/abajo/izquierda/derecha, grosor configurable): módulos, acciones y estilo «aurora». |
| `~/.config/wofi/hypr-menu.conf` y `hypr-menu.css` | Estilo y comportamiento del menú wofi (apps y selector de ventanas). |
| `~/.config/mako/config` | Notificaciones (debajo de la barra). |
| `~/.config/swappy/config` | Editor de capturas: guarda en `~/Imágenes/Capturas`. |

### Scripts propios (`~/.local/bin/`)
| Script | Función |
|---|---|
| `hyprlauncher-menu` | Menú de aplicaciones por categorías (`SUPER+ALT+R` y logo de Waybar), con categoría **Configuración** para abrir el panel, sus vistas y el portapapeles; modos `--windows` (`ALT+Tab`), `--emoji` (`SUPER+SHIFT+E`), `--clipboard` (`SUPER+SHIFT+V` o menú → Configuración → Portapapeles); `--filas N` fija cuántas filas caben (8-40, 16 por defecto, en `~/.config/hypr/menu_usuario.json`) y `--listar-filas` muestra el valor; modo interno `--click-outside` y `--dump`. Precarga `hypr-wofi-scroll.so` en wofi y le pasa la posición del cursor al abrirse, para que la fila del puntero quede resaltada desde el primer instante. |
| `hypr-wofi-scroll.so` | Extensión (`LD_PRELOAD`, fuente en `src/wofi-scroll.c`) que hace que el ratón mande en las listas de wofi: resalta la fila que hay bajo el puntero, la rueda mueve la selección y el clic activa la fila del puntero (o la selección movida con rueda o teclado si el puntero no se ha movido). |
| `hypr-window-manager` | Mover ventana en el layout (intercambia/agrupa; a mitad si está sola), pantalla nueva y redimensionar según layout (`izquierda`, `derecha`, `arriba`, `abajo`, `pantalla-nueva`, `crecer`, `encoger`). |
| `hypr-screenshot` | Capturas con swappy: `region`, `ventana`, `pantalla`. |
| `hypr-dnd` | Modo No molestar de mako e integración con Waybar (`--toggle`, `--status`). |
| `hypr-notificaciones` | Historial de notificaciones de mako: `--status` (Waybar), `--list` (panel), `--copy ID` y `--dismiss-all`. |
| `hypr-record` | Grabación con wf-recorder: `pantalla`, `region`, `--stop`, `--status` (indicador en Waybar). |
| `hypr-rendimiento` | Métricas ligeras de CPU, memoria y GPU en JSON (`--datos`) para los gráficos de la vista Rendimiento del panel. |
| `hypr-perfil-auto` | Perfiles automáticos según batería/corriente y detección de touchpad (`--escritorio on/off`, `--entrada on/off`, `--status`, `--once`, `--start`, `--stop`). |
| `hypr-apagar-pantalla` | Apaga o enciende el monitor a mano (DPMS) y consulta su estado (`--estado`, `--apagar`, `--encender`, `--alternar`). Lo usa el interruptor «Apagar la pantalla» de Ajustes → Interfaz → PANTALLA. |
| `hypr-barra` | Posición de Waybar (`top|bottom|left|right`), grosor y opacidad configurables (`--set-posicion`, `--set-grosor`, `--set-opacidad`, `--list`, `--sync`); guarda `barra_usuario.json` y adapta Waybar/mako. |
| `hypr-espacios` | Datos de espacios y ventanas de Hyprland para el módulo CFFI de Waybar (`--waybar-stream`), geometría para la vista previa (`--posicion`), cambio de espacio (`--activar ID`) y depuración (`--datos`). |
| `hypr-vista-previa` | Controla la vista previa de espacios en Waybar con Quickshell (`mostrar ID`, `ocultar [ID]`, `asegurar`, `aplicar`, `detener`, `recargar`, `status`). |
| `hypr_nvml.py` | Módulo compartido para leer la GPU NVIDIA por NVML con `ctypes` (<1 ms) y reserva a `nvidia-smi`; lo usan `hypr-gpu-info`, `hypr-rendimiento` y `hypr-panel-data`. |
| `hypr-bienvenida` | Ventana de bienvenida dinámica con saludo, monitor, tema, fondos, audio, red, layout, sistema, primeros pasos y atajos actuales (`toggle|open|close|status|--datos|--auto|--reset`). `--auto` la muestra una sola vez al entrar. |

Otros archivos de `~/.local/bin/`: `godot` (enlace a `Godot_v4.8-stable_linux.x86_64`), `godot-ai`.

### Datos y caché de los scripts
| Ruta | Contenido |
|---|---|
| `~/.local/share/hyprlauncher-menu/icons/` | Iconos de categoría propios (`cat-*.png`), 64×64 con glifo Nerd Font centrado y dibujados automáticamente con la paleta de matugen (se regeneran al cambiar de tema). |
| `~/.cache/hyprlauncher-menu/icons/` | Iconos de apps convertidos de SVG a PNG (se regeneran solos). |
| `$XDG_RUNTIME_DIR/hyprlauncher-menu.lock` | Lock para no abrir dos menús/selectores a la vez. |

### Fondo, capturas y Godot
| Ruta | Contenido |
|---|---|
| `~/Imágenes/fondos/fondo-aurora.png` | Fondo generado (1920×1080, degradado azul→verde). |
| `~/Imágenes/Capturas/` | Capturas guardadas desde swappy o desde el script. |
| `~/.local/share/applications/godot.desktop` | Lanzador de Godot 4.8 en el menú de apps. |
| `~/.local/share/icons/hicolor/scalable/apps/godot.svg` | Icono propio de Godot. |
| `~/.config/fish/config.fish` | Añade `~/.local/bin` al PATH (`fish_add_path $HOME/.local/bin`). |
| `~/.bashrc` | Añade `~/.local/bin` al PATH para bash. |

### Servicios de usuario (systemd)
Habilitados **solo para Hyprland** mediante enlaces en `~/.config/systemd/user/hyprland-session.target.wants/`:
`waybar.service`, `hyprpaper.service`, `hypridle.service`, `hyprpolkitagent.service`, `mako.service`.

Se eligió `hyprland-session.target` (y no `graphical-session.target`) para que no se arranquen si algún día se entra a Plasma.

---

## 2. Cómo se han hecho los cambios

1. **Punto de partida:** `~/.config/hypr/hyprland.lua` era la config autogenerada de Hyprland 0.57.2. Se hizo copia de seguridad antes de editar.
2. **Configuración de Hyprland:** se editaron las secciones de autostart, capas, layouts y keybinds del `.lua`; se añadieron reglas de workspace (11 master, 12 scrolling) y una regla de capa para desenfocar wofi.
3. **Recarga y verificación:** tras cada cambio:
   ```bash
   luac -p ~/.config/hypr/hyprland.lua
   hyprctl reload
   hyprctl configerrors      # debe quedar vacío
   hyprctl binds -j          # comprobar atajos registrados
   ```
4. **Barra y servicios:** Waybar se configuró con `~/.config/waybar/`; waybar, hyprpaper, hypridle, hyprpolkitagent y mako se habilitaron como servicios de usuario:
   ```bash
   systemctl --user enable --now waybar.service hyprpaper.service hypridle.service hyprpolkitagent.service mako.service
   ```
   y se movieron sus enlaces de `graphical-session.target.wants` a `hyprland-session.target.wants`.
5. **Menú de apps:** se comprobó que `hyprlauncher -m` (modo dmenu) no muestra iconos, así que se pasó el menú a **wofi en modo dmenu** con CSS propio. Wofi va en modo ventana normal (`normal_window=true`) para que un clic fuera le quite el foco; un bind temporal de ratón no consumible detecta el clic fuera y cierra el menú. El **ratón manda en la lista**: al abrirse el menú se resalta la fila que hay bajo el puntero, la **rueda mueve la selección** (un elemento por muesca, y la desplaza para mantenerla visible) y el **clic activa la fila del puntero**; si la selección se movió con rueda o teclado y el puntero no se ha movido, el clic respeta esa selección. En zona vacía el clic activa la selección actual y el buscador conserva su foco y su botón de limpiar. Esto lo aporta `hypr-wofi-scroll.so` (LD_PRELOAD, fuente `src/wofi-scroll.c`, se compila al instalar); sin la librería wofi usa su comportamiento normal. El menú **no mueve el cursor**: antes se enfocaba la ventana con `hl.dsp.focus`, que centraba el ratón en el menú y lo dejaba «despegado»; ahora se enfoca con `cursor:no_warps` temporal y, al mapearse la ventana, se le pasa a la extensión la posición del cursor (fichero `HYPRLAUNCHER_PUNTERO`) para que el resalte inicial coincida con el puntero. Los SVG de iconos se convierten a PNG con `rsvg-convert` porque el gdk-pixbuf del sistema no trae cargador SVG.
6. **Scripts:** están en Python 3 con docstrings; se probaron con `--dump` (menú), espacios de trabajo temporales con ventanas `kitty --class wm-test` (gestor de ventanas), y capturas reales con `grim` (swappy).
7. **Iconos de categoría:** `hyprlauncher-menu` los dibuja automáticamente con cairo + PangoCairo a 64×64 usando la paleta actual de matugen (`~/.config/quickshell/panel/Colores.js`): fondo redondeado `surfaceContainer`, borde y glifo `primary`, y glifo Nerd Font centrado por su caja de tinta real. Un sello `.tema-iconos` detecta cambios de tema y los regenera al abrir el menú.

---

## 3. Atajos de teclado

### Gestión de ventanas y espacios
| Atajo | Acción |
|---|---|
| `SUPER + Q` | Abrir kitty |
| `SUPER + E` | Abrir Dolphin |
| `SUPER + R` | hyprlauncher normal (todas las apps) |
| `SUPER + ALT + R` | Menú de aplicaciones por categorías con iconos |
| `SUPER + C` | Cerrar ventana activa |
| `SUPER + M` | Apagar / cerrar sesión (hyprshutdown) |
| `SUPER + V` | Alternar flotante / mosaico |
| `SUPER + P` | Pseudotiling |
| `SUPER + J` | Alternar división (solo dwindle) |
| `SUPER + L` | Bloquear pantalla (hyprlock) |
| `SUPER + F` | Maximizar / restaurar (respeta barra y gaps) |
| `SUPER + SHIFT + F` | Mover ventana activa a un espacio nuevo y pantalla completa |
| `SUPER + SHIFT + ←/→/↑/↓` | Mover ventana en esa dirección (intercambia/agrupa en mosaico; si está sola, la coloca en la mitad) |
| `SUPER + +` / `SUPER + -` (y `+`/`-` del numérico) | Agrandar / encoger ventana |
| `SUPER + ←/→/↑/↓` | Mover la ventana activa en esa dirección (intercambia con la vecina o se agrupa; el resto conserva su sitio) |
| `ALT + ←/→/↑/↓` | Mover el foco entre ventanas |
| `SUPER + 1…0` | Ir al espacio 1…10 |
| `SUPER + SHIFT + 1…0` | Mover ventana activa al espacio 1…10 |
| `SUPER + CTRL + ←/→/↑/↓` | Espacio anterior / siguiente (recorre los existentes) |
| `SUPER + rueda del ratón` | Espacio siguiente / anterior |
| `SUPER + S` | Mostrar/ocultar workspace especial `magic` |
| `SUPER + SHIFT + S` | Mover ventana al workspace especial `magic` |
| `SUPER + ALT + 1` / `SUPER + ALT + 2` | Ir al espacio 11 (master) / 12 (scrolling) |
| `SUPER + ALT + SHIFT + 1` / `+ 2` | Mover ventana al espacio 11 / 12 |
| `SUPER + ALT + ←/→/↑/↓` | Según layout: master = orientar maestra; scrolling = columna/ventana anterior-siguiente |
| `SUPER + ALT + C` | Master: orientación centrada · Scrolling: centrar columna |
| `SUPER + ALT + M` | Master: intercambiar con la maestra · Scrolling: `promote` (ventana a columna propia) |
| `SUPER + ALT + F` | Scrolling: ajustar columna activa a todo el ancho (`fit active`) |
| `SUPER + ALT + S` | Alternar el layout del espacio activo entre scrolling y dwindle |
| `SUPER + arrastrar LMB/RMB` | Mover / redimensionar ventana |

### Capturas, portapapeles, ventanas
| Atajo | Acción |
|---|---|
| `Impr Pant` | Captura de región (slurp) → swappy |
| `SUPER + Impr Pant` | Captura de la ventana activa → swappy |
| `SUPER + SHIFT + Impr Pant` | Captura de la pantalla completa → swappy |
| `ALT + Tab` | Selector de ventanas abiertas (wofi con iconos) |
| `SUPER + SHIFT + V` | Historial del portapapeles estilizado (cliphist + wofi) |
| `SUPER + SHIFT + C` | Cuentagotas: copia el color (hex) al portapapeles y avisa |
| `SUPER + SHIFT + E` | Selector de emojis (búsqueda por palabras; copia al portapapeles) |
| `SUPER + ALT + N` | Activar/desactivar modo No molestar (también clic en la campana de Waybar) |
| `SUPER + SHIFT + R` | Grabar / detener grabación del monitor completo (wf-recorder) |
| `SUPER + ALT + SHIFT + R` | Grabar / detener grabación de una región (slurp) |

### Multimedia
`XF86AudioRaiseVolume`, `XF86AudioLowerVolume`, `XF86AudioMute`, `XF86AudioMicMute`, `XF86AudioNext/Pause/Play/Prev`, `XF86MonBrightnessUp/Down` (volumen con `wpctl`, reproductor con `playerctl`).

### Waybar (ratón)
- **Logo Arch (izquierda):** clic izquierdo → menú por categorías; clic derecho → hyprlauncher normal.
- **Espacios:** clic para cambiar.
- **MPRIS:** clic play/pausa, rueda siguiente/anterior.
- **CPU, RAM y temperatura:** clic → vista **Rendimiento** del panel con CPU y memoria (`hypr-panel rendimiento cpu`); **GPU:** clic → vista **Rendimiento** con GPU y VRAM (`hypr-panel rendimiento gpu`).
- **Red:** clic → panel Red y Bluetooth; clic derecho → menú de red; clic central → `nm-connection-editor`.
- **Bluetooth:** clic → encender/apagar; clic derecho → `bluedevil-wizard`; clic central → panel Red y Bluetooth.
- **Volumen:** rueda ±5 %, clic silenciar, clic derecho → `kitty -e alsamixer`.
- **Reloj:** tooltip con calendario; clic → notificación con la fecha.
- **Apagar (⏻):** clic → `hyprshutdown`.

---

## 4. Guía de uso por componente

### Menú de aplicaciones por categorías (`SUPER+ALT+R` / logo Waybar)
- Categorías: Recientes (según el uso real), **Configuración**, Desarrollo, Juegos, Gráficos, Multimedia, Oficina, Internet, Sistema, Utilidades, Otros y Todas las aplicaciones.
- **El orden lo marca el uso, no la taxonomía**: las categorías que más se abren van primero (Internet, Sistema, Desarrollo…) y las que nunca se usan se quedan al final. «Configuración» (el acceso al panel) se mantiene la primera porque sus atajos no son aplicaciones del sistema y la caché de uso no los ve.
- **Dentro de cada categoría** también van primero las más usadas (Dolphin y kitty encabezan «Sistema» en vez de quedar enterradas alfabéticamente).
- **Recientes** sale de la caché de uso real: el propio menú anota cada lanzamiento que haces desde él (además del lanzador `SUPER+R`), así que la lista refleja lo que de verdad abres. Se descartan los lanzadores duplicados (p. ej. Steam instalado como Flatpak y como paquete del sistema aparece una sola vez).
- La categoría **Configuración** ofrece accesos directos al panel de control de Hyprland: **Panel de control de Hyprland** (`hypr-panel open`), **Atajos de teclado** (`hypr-panel atajos`), **Ajustes del escritorio** (`hypr-panel ajustes`), **Temas y fondos** (`hypr-panel temas`), **Colores del tema** (`hypr-panel colores`), **Red y Bluetooth** (`hypr-panel red`), **Notificaciones** (`hypr-panel notificaciones`), **Portapapeles** (`hyprlauncher-menu --clipboard`) y **Bienvenida y guía de inicio** (`hypr-bienvenida open`).
- Listas ordenadas alfabéticamente; «Volver» para regresar; si hay más de 45 apps se dividen en rangos (Todas → A–N / O–Z).
- **La ventana crece con la lista**: el número de filas visibles se calcula según el monitor (hasta 16 filas por defecto, mínimo 8, descontando la barra de Waybar), de modo que las listas largas (portapapeles, fondos, categorías con muchas apps) no quedan recortadas a un número fijo de elementos. Si aun así hay más elementos de los que caben, se llega con la rueda del ratón o con las flechas del teclado y `Esc`/clic fuera cierra.
  - Para cambiar cuántas filas caben: `hyprlauncher-menu --filas 20` (entre 8 y 40). Se guarda en `~/.config/hypr/menu_usuario.json` y `hyprlauncher-menu --listar-filas` muestra el valor actual.
- Se escribe para filtrar, `Enter`/clic para lanzar, `Esc` o **clic fuera** para cerrar. El clic fuera da el foco a la ventana pulsada.
- Mientras el menú está abierto se pone `follow_mouse=0` temporalmente y se instala un bind no consumible de clic izquierdo; al cerrar se restaura todo.
- **El ratón no se mueve al abrir el menú**: la ventana se enfoca sin recentrar el puntero, de modo que el ratón sigue donde estaba. Cada submenú (categoría, «Volver») se abre en el mismo sitio y con el mismo puntero, sin saltos. Al abrirse, la fila que hay bajo el cursor queda resaltada y el primer clic la activa.
- Si un archivo `.desktop` no tiene icono propio, se usa la ficha genérica (`cat-generica.png`).
- Para depurar sin abrir la interfaz:
  ```bash
  ~/.local/bin/hyprlauncher-menu --dump | less
  ```
- Para cambiar categorías u orden de prioridad: editar la lista `CATEGORIAS` al principio de `~/.local/bin/hyprlauncher-menu`.

### Selector de ventanas (`ALT+Tab`)
- Abre wofi con la lista de ventanas abiertas, ordenadas por foco reciente (`focusHistoryID`).
- Muestra icono, título recortado, workspace `(ws N)` y marca `●` en la activa; se filtra escribiendo.
- Al elegir, enfoca la ventana con `hl.dsp.focus({ window = "address:0x…" })` (cambia de workspace si hace falta).
- Reutiliza el cierre por `Esc`/clic fuera y el lock para evitar abrir dos selectores.

### Gestor de ventanas (`~/.local/bin/hypr-window-manager`)
- **Mover con flechas en mosaico (dwindle):** tanto `SUPER + flechas` como `SUPER + SHIFT + flechas` usan el movimiento nativo de Hyprland (`hl.dsp.window.move`) cuando hay más ventanas en mosaico:
  - Mover una de las dos pequeñas arriba/abajo la intercambia solo con su vecina, dejando intacta la ventana grande.
  - Mover una de las agrupadas hacia el lado de la ventana grande la agrupa con ella y la que queda se expande para ocupar el espacio libre.
- **Ventana sola:** `SUPER + SHIFT + flechas` la coloca flotante en la mitad; repetir la misma mitad la devuelve a modo ventana (tiling completo). `SUPER + flechas` mueve/intercambia en el layout; el foco se mueve con `ALT + flechas`.
- **Master (espacio 11):** con una sola ventana sigue orientando la maestra al lado pedido y convirtiendo la activa en maestra si era esclava; con varias ventanas usa el mismo movimiento nativo direccional.
- **Pantalla nueva:** mueve la activa al siguiente número de workspace tras el mayor existente, la sigue y la pone a pantalla completa.
- **`crecer` / `encoger`:**
  - Flotante: ±60 px alrededor del centro, limitado al área útil (barra de 44 px y gaps de 20 px descontados; nunca sale de `[20..1900] × [64..1060]`, mínimo 120 px).
  - Dwindle: ajusta la proporción de la división (±60 px, elige el signo según la posición).
  - Master: ajusta `mfact` (maestra/esclavas) ±0.03.
  - Scrolling: `colresize ±0.03` de la columna activa.
  - En scrolling, las mitades no aplican; en master las mitades sí funcionan.
- Constantes ajustables al principio del script: `PASO = 60`, `GAP_DEFECTO = 20`, `MIN_TAM = 120`.
- Espera a que terminen las animaciones antes de medir geometría (evita errores si se pulsa rápido).

### Selector de emojis (`SUPER+SHIFT+E`)
- `~/.local/bin/hyprlauncher-menu --emoji` muestra una lista de emojis con palabras clave en español (sonrisa, fuego, corazón, ok…).
- Se filtra escribiendo, `Enter`/clic copia el emoji al portapapeles con `wl-copy`, `Esc`/clic fuera cierra.
- Lista editable en la constante `EMOJIS` de `~/.local/bin/hyprlauncher-menu` (pares `("😀", "palabras clave")`).

### Historial del portapapeles (`SUPER+SHIFT+V` o menú → Configuración → Portapapeles)
- `~/.local/bin/hyprlauncher-menu --clipboard` lista `cliphist list` en el mismo wofi estilizado, con icono de Oficina para texto y de Gráficos para imágenes/binarios. Se abre con `SUPER+SHIFT+V` o desde el menú de aplicaciones (`SUPER+ALT+R`) → **Configuración** → **Portapapeles**.
- La ventana se abre con tantas filas como quepan en el monitor, así que se ve todo el historial (o casi todo) sin desplazamiento.
- Se filtra escribiendo; `Enter`/clic decodifica la entrada (`cliphist decode <id>`) y la copia con `wl-copy`; `Esc`/clic fuera cierra.
- Los vigilantes `wl-paste --type text|image --watch cliphist store` se lanzan en el autostart de Hyprland.

### Modo No molestar (`SUPER+ALT+N` / campana de Waybar)
- En `~/.config/mako/config` se define `[mode=do-not-disturb]` con `invisible=1`.
- `~/.local/bin/hypr-dnd --toggle` ejecuta `makoctl mode -t do-not-disturb` y manda la señal 8 a Waybar para refrescar el módulo al instante; `--status` devuelve JSON (`text`, `tooltip`, `class`) para `custom/dnd`.
- En Waybar aparece una campana: `󰂚` gris cuando está desactivado y `󰂛` ámbar cuando está activo; clic para alternar. La variable `MODO = "do-not-disturb"` está en el script.

### Historial de notificaciones
- En `~/.config/mako/config` (y su plantilla `mako.conf`): `default-timeout=5000`, `ignore-timeout=1` y `max-history=100`. `ignore-timeout=1` hace que incluso las notificaciones que piden no caducar (timeout 0, acciones, etc.) desaparezcan a los 5 s y pasen al historial.
- Waybar muestra junto a la campana el módulo `custom/notif`: icono de historial `󰋚` con el número total (visible + historial), actualizado cada 2 s y con la señal `SIGRTMIN+13`. Clic izquierdo → vista **Notificaciones** del panel (`hypr-panel notificaciones`); clic derecho → descartar las visibles.
- En el panel principal está el botón **«Ver historial de notificaciones»** y la vista **NOTIFICACIONES** (`openNotificaciones|closeNotificaciones|reloadNotifications`): lista visibles e historial de la más reciente a la más antigua, marca visibles/críticas/bajas, permite **Copiar** el texto al portapapeles, **Actualizar** y **Descartar visibles**. `hypr-notificaciones --list` devuelve el JSON; `--copy ID` copia; `--dismiss-all` descarta visibles; `--status` alimenta Waybar.

### Grabación de pantalla (`SUPER+SHIFT+R` / `SUPER+ALT+SHIFT+R`)
- Requiere `wf-recorder` (instalado) + `slurp`; los vídeos van a `~/Vídeos/Grabaciones/grabacion-AAAAMMDD-HHMMSS.mp4`.
- `~/.local/bin/hypr-record pantalla` graba el monitor enfocado; `region` pide selección con `slurp`; cualquier atajo detiene si ya hay una grabación en curso. `--stop` detiene (clic en el indicador de Waybar) y `--status` devuelve JSON para `custom/rec`.
- Codificación: `libx264`, `crf=23`, `preset=veryfast`; al detener se envía SIGINT a wf-recorder para que cierre el MP4 y se avisa con notificación de la ruta guardada.
- En Waybar hay un punto `` rojo parpadeante solo mientras se graba (módulo `custom/rec`, señal 9); clic para detener.
- Para grabar también audio: añadir `-a` (o `-a<dispositivo>`) a la orden de `wf-recorder` en el script (el `wpctl status` muestra los dispositivos; por defecto usa la salida de audio).

### Workspaces en Waybar (módulo `cffi/espacios`)
- Los iconos de espacio usan el módulo CFFI propio `waybar-espacios.so` (fuente en `src/waybar-espacios.c`, se compila en `install.sh` a `~/.config/waybar/cffi/waybar-espacios.so`), en lugar de `hyprland/workspaces`. Mantiene el mismo estilo `#workspaces` y muestra siempre los espacios 1–5 más los existentes (11/12, etc.) con sus iconos por aplicación; los datos los envía `hypr-espacios --waybar-stream` escuchando el socket de eventos de Hyprland.
- Al pasar el puntero por un icono de espacio, la vista previa se muestra en una tarjeta flotante cerca de la barra; clic en el icono cambia a ese espacio. Ajuste: **Vista previa al pasar por los espacios de Waybar** (`waybar_vistas_previas`, activado por defecto).

### Cuentagotas de color (`SUPER+SHIFT+C`)
- Ejecuta `hyprpicker -a -n -l`: congela pantalla, lupa para elegir píxel, copia el hex en minúsculas al portapapeles y manda notificación con el color.

### Reglas de ventanas por aplicación (`hyprland.lua`)
- **`dialogos-flotantes`**: `float = true` y `center = true` para clases `nm-connection-editor`, `system-config-printer`, `xdg-desktop-portal-gtk`, `xdg-desktop-portal-kde` y `swappy`.
- **`picture-in-picture`**: ventanas cuyo título contiene `Picture-in-Picture` / `Picture in Picture` se abren flotantes, centradas y con `keep_aspect_ratio = true`.
- **`render-studio-sin-foco`**: la ventana de Godot del pipeline de vídeos (clase `Studio Godot Runtime` y las de los experimentos antiguos) se abre flotante, **sin robar el foco** (`no_focus`, `focus_on_activate = false`) y **en el scratchpad** (`workspace = "special:scratch"`), de modo que mientras se renderiza no se ve ninguna ventana ni se pierde el teclado. `no_focus` es imprescindible: sin él la ventana se lleva el foco al crearse y el teclado se queda en una ventana invisible (pasaba con los previews, que duran un frame). Cuesta un 10 % de velocidad (525 frames/15 s frente a 583); en un espacio inactivo el render se cae a 17 frames/15 s, así que el scratchpad es la única opción viable.
- Para añadir más: crear otro `hl.window_rule({ name = "...", match = { class = "^regex$" }, float = true, center = true })` en `hyprland.lua` y recargar.
- Waybar también tiene desenfoque tipo cristal con la regla de capa `waybar-blur` (`namespace = "^waybar$"`, `blur = true`, `ignore_alpha = 0.5`).

### Capturas con swappy
- `Impr Pant` (región, con `slurp -d`), `SUPER+Impr Pant` (ventana activa, geometría de `hyprctl activewindow`) y `SUPER+Shift+Impr Pant` (monitor enfocado).
- La imagen se pasa por tubería a `swappy -f -`; en swappy: `Ctrl+S` guarda, `Ctrl+C` copia, hay herramientas de anotación.
- Guardado en `~/Imágenes/Capturas/captura-AAAAMMDD-HHMMSS.png` según `~/.config/swappy/config`.
- Si falta swappy, el script guarda directamente el PNG y manda aviso.

### Barra Waybar
- **Izquierda:** logo Arch, workspaces 1–5 (+11/12) con **iconos por aplicación** (`window-rewrite`: kitty 󰆍, Godot 󰊗, Brave/Chromium 󰈹, Dolphin 󰉋, Steam/ClusterTruck 󰓓, Discover 󰏖, OpenCode 󰚩), título de la ventana activa e indicador de teclado (`hyprland/language`: 󰌌 ES).
- **Centro:** reproductor MPRIS.
- **Derecha:** bandeja, Bluetooth, CPU, RAM, temperatura, **brillo**, **GPU**, red, volumen (`wireplumber`), **micrófono** (`custom/mic`), **inhibidor de inactividad**, grabación, **historial de notificaciones** (`custom/notif`), No molestar, reloj y apagado.
- **Tooltips ricos** en CPU (carga/frecuencia), RAM (usado/disponible/swap), red (IP, puerta de enlace, enlace y tráfico), audio (salida y dB), Bluetooth (controlador y dispositivos), GPU (VRAM, potencia, relojes, estado P) y reloj (calendario).
- **Clic derecho:**
  - red → `~/.local/bin/hypr-network-menu` (estado, activar/desactivar conexiones `nmcli`, panel Red y Bluetooth, editor);
  - volumen → `~/.local/bin/hypr-mixer` (mezclador por aplicaciones);
  - apagado → `~/.local/bin/hypr-session-menu` (bloquear, suspender, reiniciar, apagar, cerrar sesión);
  - lanzador → `hyprlauncher`; Bluetooth → `bluedevil-wizard`.
- **Brillo:** rueda del ratón o clic (±5 %), clic derecho → 100 %. **GPU:** clic → gráfica de rendimiento de GPU/VRAM; tooltip con VRAM, potencia, relojes y estado P.
- **Inhibidor de inactividad (`custom/idle`):** usa `~/.local/bin/hypr-idle status|toggle` (inhibición D-Bus `org.freedesktop.ScreenSaver` de hypridle con proceso auxiliar Gio; estado compartido con el panel de control). Ojo tachado `󰈉` = normal; ojo `󰈈` = pantalla siempre encendida. Señal `SIGRTMIN+10` a Waybar para refrescarlo.
- **Micrófono:** si no hay micrófono real, el módulo queda oculto; si se conecta uno, muestra 󰍬 volumen o 󰍭 si está silenciado, con clic para silenciar/activar.
- **Bluetooth:** sin adaptador (`/sys/class/bluetooth` no existe) muestra 󰂲 y el tooltip «Sin adaptador Bluetooth»; si se añade un dongle y `bluetooth.service` está activo, el módulo y la vista Red y Bluetooth del panel lo detectan automáticamente.
- Colores en `~/.config/waybar/style.css`: **generado por matugen** desde `~/.config/matugen/templates/waybar.css` (paleta Material You oscura; fondo `surface_lowest` translúcido, acentos `primary`/`tertiary`, radio 14 px, `JetBrainsMono Nerd Font`). No editar `style.css` a mano: editar la plantilla y ejecutar matugen (o cambiar el fondo con `hypr-wallpaper`).
- Recargar tras editar la plantilla:
  ```bash
  hypr-wallpaper --set ~/Imágenes/fondos/fondo-aurora.png --esquema scheme-vibrant --modo dark --contraste 0
  # o directamente a mano:
  matugen image ~/Imágenes/fondos/fondo-aurora.png --prefer saturation --type scheme-tonal-spot --mode dark --contrast 0 --config ~/.config/matugen/config.toml
  systemctl --user restart waybar.service
  ```
- Señales de refresco: grabación `SIGRTMIN+9`, No molestar `+8`, inhibidor `+10`, brillo `+11`, micrófono `+12`, notificaciones `+13`.
- Logs: `journalctl --user -u waybar -n 30`.

### Animaciones (transiciones de espacio, ventanas, capas)
- En `~/.config/hypr/hyprland.lua`, bloque `hl.animation(...)`:
  - Transiciones de espacio: **`slidefade`** con curva `easeOutQuint` y `speed = 4` (antes eran `fade`, casi imperceptibles). Hojas: `workspaces`, `workspacesIn`, `workspacesOut`.
  - Estilos válidos para espacios: `slide`, `slidevert`, `slidefade`, `slidefadevert`, `fade` (se puede añadir dirección/porcentaje, p. ej. `"slidefade 70%"`, o `"slidevert left"`).
  - Ventanas: `windows`/`windowsIn` con muelle `easy` y `popin 87 %`; capas (Waybar, menús): `layers`/`layersIn` con `fade`; `global` y `border` con sus curvas.
- Tras editar: `hyprctl reload && hyprctl configerrors`.

### Fondo, idle, bloqueo y notificaciones
- **hyprpaper 0.8.5** usa bloque `wallpaper { monitor = ...; path = ... }`; su IPC por `hyprctl` solo admite `hyprpaper wallpaper <monitor>,<ruta>` y `hyprpaper listactive` (ya no existen `preload`/`unload`/`listloaded`). El selector `hypr-wallpaper` lo usa así.
- **hypridle (atenuado progresivo):** 240 s → brillo al 60 %; 270 s → brillo al 35 %; 300 s → `loginctl lock-session`; 360 s → DPMS off; al volver, `hypr-brightness --restore-dim` y DPMS on. El brillo base se guarda en `/run/user/1000/hypr-brightness-dim`.
- **hypr-record** inhibe la inactividad mientras graba usando `org.freedesktop.ScreenSaver.Inhibit` de hypridle; el proceso auxiliar `hypr-record --inhibit-hold` (PyGObject/Gio) mantiene viva la conexión D-Bus hasta detener la grabación. Así una grabación larga no acaba grabando la pantalla de bloqueo.
- **hyprlock:** fondo `fondo-aurora.png` con blur, reloj `$TIME`, fecha y campo de contraseña. El selector de fondo actualiza también la ruta de `hyprlock.conf`. Los colores del campo de contraseña, placeholder, reloj y fecha salen de `~/.config/hypr/hyprlock-colores.conf` (generado por matugen con la plantilla `hyprlock-colores.conf` y cargado con `source = ...`), así que siguen el tema; la fuente se sigue aplicando en `$font` desde `hypr-ajustes`. Tras un cierre anómalo de hyprlock, Hyprland muestra la pantalla de error; se recupera con:
  ```bash
  hyprctl eval 'hl.clear_crashed_lockscreen()'
  ```
- **mako:** notificaciones debajo de la barra (`margin=54,12,12`), con `default-timeout=5000`, `ignore-timeout=1` (caducan aunque la app pida timeout 0) y `max-history=100`; colores generados por matugen desde `~/.config/matugen/templates/mako.conf`; recargar con `makoctl reload` o `systemctl --user restart mako`.

### Lanzador hyprlauncher (`SUPER+R`)
- `~/.config/hypr/hyprlauncher.conf` tiene `show_apps_on_open = 1`, `default_finder = desktop`, `desktop_icons = 1`.
- Se lanza como demonio en el autostart (`hyprlauncher -d`).
- Su modo dmenu no muestra iconos (por eso el menú por categorías usa wofi). Tampoco cierra con clic fuera; se cierra con `Esc` o selección.

### Layouts de prueba
- **Espacio 11 = master** y **espacio 12 = scrolling**, definidos con:
  ```lua
  hl.workspace_rule({ workspace = "11", layout = "master" })
  hl.workspace_rule({ workspace = "12", layout = "scrolling" })
  hl.workspace_rule({ workspace = "special:magic", layout = "scrolling" })
  ```
- En scrolling cada columna ocupa por defecto el **ancho completo** (`scrolling.column_width = ajuste("scrolling_column_width", 1.0)`), de modo que las ventanas se desplazan horizontalmente en lugar de quedar a la mitad; el espacio mágico (`special:magic`) usa también scrolling con ancho completo. El ancho se puede cambiar en **Panel → Ajustes → Ancho columna en scrolling** o con `hypr-ajustes --set scrolling_column_width 0.5` (0.1–1.0).
- El resto de espacios usa `dwindle`.
- **`SUPER + ALT + S`** alterna el layout del espacio activo entre **scrolling y dwindle** mediante una regla dinámica (también aparece en el panel de Atajos como «Alternar layout del espacio: scrolling ↔ dwindle» y se puede personalizar). El cambio se guarda en `~/.local/state/hypr-aurora/layouts_espacios.lua` (fuera de `~/.config/hypr` para no disparar la recarga automática de Hyprland) y se reaplica al cargar `hyprland.lua`, por lo que sobrevive a cambios de fondo/colores, `hyprctl reload` y reinicios de sesión.
- Se pueden añadir más reglas o quitar estas en `~/.config/hypr/hyprland.lua`.

### Godot
- Binario: `~/.local/bin/Godot_v4.8-stable_linux.x86_64`, enlace `~/.local/bin/godot`; versión 4.8 stable.
- Plantillas de exportación en `~/.local/share/godot/export_templates/4.8.stable/`.
- Lanzador `~/.local/share/applications/godot.desktop`; icono `~/.local/share/icons/hicolor/scalable/apps/godot.svg`.

### ClusterTruck (Steam Flatpak, juego de 32 bits)
- ClusterTruck es un ejecutable Windows de 32 bits (`Clustertruck.exe`, PE32 i386) y se ejecuta con Proton 11.0 dentro del Steam Flatpak.
- **Requisito**: tener instaladas las extensiones NVIDIA de 64 y 32 bits que coincidan con el driver del host:
  ```bash
  flatpak list --runtime | grep -i nvidia
  # deben aparecer, con la misma versión:
  # org.freedesktop.Platform.GL.nvidia-620-85-02   (64 bits)
  # org.freedesktop.Platform.GL32.nvidia-620-85-02 (32 bits)
  ```
  Si falta la de 32 bits:
  ```bash
  sudo flatpak install flathub org.freedesktop.Platform.GL32.nvidia-620-85-02
  ```
  Sin ella, el sandbox de 32 bits usa el rasterizador software de Mesa (llvmpipe/lavapipe): el juego iba fatal y consumía 13–40× CPU. Tras actualizar el driver NVIDIA con `pacman`, ejecutar `flatpak update` para actualizar ambas extensiones.
- **Topología de CPU**: ClusterTruck (Unity 5.3) crea decenas de hilos `Worker Thread` que se quedan al 100 % en CPUs con muchos hilos. En Steam: ClusterTruck → Propiedades → Opciones de lanzamiento:
  ```
  PROTON_CPU_TOPOLOGY=8 %command%
  ```). Con esto el juego ve 8 CPUs (afinidad 0–7), reduce mucho el número de hilos y el consumo de CPU, y mantiene la fluidez.
- Modo del monitor: `install.sh` detecta al instalar el modo activo de `hyprctl monitors` (o usa `--mode`; si no hay sesión, `preferred`) y lo escribe en `hl.monitor({ mode = "...", ... })` de `~/.config/hypr/hyprland.lua`. Se puede cambiar con `--mode` o editando el archivo.

### Ajustes de Hyprland añadidos
- **Smart gaps:** reglas `w[tv1]` y `f[1]` con `gaps_in = 0`, `gaps_out = 0` y reglas de ventana `no-gaps-wtv1`/`no-gaps-f1` (`border_size = 0`, `rounding = 0`): con una sola ventana en el espacio no hay huecos ni borde.
- **Dwindle:** `force_split = 2` además de `preserve_split = true` (las ventanas nuevas van a la derecha/abajo).
- **Pantalla completa real:** `SUPER+CTRL+F` → `hl.dsp.window.fullscreen({ action = "toggle" })` (oculta barra y huecos). `SUPER+F` sigue siendo maximizar/restaurar.
- **Atajos nuevos:** `SUPER+Tab` overview; `SUPER+ALT+W` selector de fondo; `SUPER+ALT+V` mezclador de audio; teclas `XF86MonBrightnessUp/Down` → `hypr-brightness ±5`.
- **Cursor:** `hl.env("XCURSOR_THEME", "breeze_cursors")` y `hyprctl setcursor breeze_cursors 24` en `hyprland.start` (coherente con Dolphin/Discover/KDE).
- **Colores de borde:** `hyprland.lua` hace `local colores = require("colores")`; `~/.config/hypr/colores.lua` lo genera matugen con `primary` y `tertiary`.

### Matugen (tema dinámico desde el fondo)
- Configuración: `~/.config/matugen/config.toml` (sección `[config] reload_apps = false` y plantillas). Las preferencias de esquema/modo/contraste/paleta viven en `~/.config/hypr/tema_usuario.json` y las usa `hypr-wallpaper`; el panel «Temas» las edita gráficamente (los temas famosos se renderizan con `matugen json` usando la misma config y hooks).
- Plantillas en `~/.config/matugen/templates/`:
  - `waybar.css` → `~/.config/waybar/style.css` (hook: `pkill -SIGUSR2 -x waybar`)
  - `wofi.css` → `~/.config/wofi/hypr-menu.css`
  - `mako.conf` → `~/.config/mako/config` (hook: `makoctl reload`)
  - `hypr-colores.lua` → `~/.config/hypr/colores.lua` (hook: `hypr-ajustes --aplicar-colores`: recarga `colores.lua` y aplica `active_border`/`inactive_border` con `hyprctl eval` + `hl.config`, sin `hyprctl reload`; Hyprland recarga la config al detectar el cambio de `colores.lua`, pero los layouts guardados en `layouts_espacios.lua` se restauran solos)
  - `hyprlock-colores.conf` → `~/.config/hypr/hyprlock-colores.conf` (variables de color de la pantalla de bloqueo; `hyprlock.conf` las carga con `source = ...`)
  - `quickshell-colores.js` → `~/.config/quickshell/{overview,panel,ayuda,bienvenida,vista-previa}/Colores.js` (hooks: `hypr-overview|hypr-panel|hypr-ayuda|hypr-bienvenida --restart`, `hypr-vista-previa recargar`)
- Regenerar a mano:
  ```bash
  hypr-wallpaper --set ~/Imágenes/fondos/fondo-aurora.png --esquema scheme-vibrant --modo dark --contraste 0
  # o directamente a mano:
  matugen image ~/Imágenes/fondos/fondo-aurora.png --prefer saturation --type scheme-tonal-spot --mode dark --contrast 0 --config ~/.config/matugen/config.toml
  ```
- Sintaxis de plantilla: `{{colors.primary.default.hex}}`, `{{colors.primary.default.hex_stripped}}`, `{{colors.surface_container_lowest.default.rgb}}`, etc. En CSS/Wofi se usan `@define-color` y `alpha(@color, 0.85)` (GTK3 CSS); en QML los colores con alfa van como `#AARRGGBB`.
- No editar los archivos generados (`style.css`, `hypr-menu.css`, `config` de mako, `colores.lua`, `Colores.js`) si se quiere conservar el cambio: editar la plantilla correspondiente.

### Brillo de pantalla (`hypr-brightness`)
- Controla el brillo por **DDC/CI** con `ddcutil` (autodetecta el primer display o usa `HYPR_BRIGHTNESS_DISPLAY=N`; sin `sudo` si el usuario tiene ACL `rw-` en `/dev/i2c-*`); si no hay DDC intenta `brightnessctl`.
- Uso: `hypr-brightness +5`, `-5`, `set 50`, `50`; `--dim PCT` y `--restore-dim` (los usa hypridle); `--status` (JSON para Waybar). Brillo mínimo 5 %, máximo 100 %; aviso OSD con barra en mako (reemplaza el anterior) y señal `+11` a Waybar.
- `--status` usa un caché de 120 s en `$XDG_RUNTIME_DIR/hypr-brightness.cache` (se actualiza al leer o cambiar el brillo) para no lanzar `ddcutil` en cada refresco de Waybar; Waybar consulta cada 60 s y la señal `+11` refresca al instante tras cada cambio.
- El módulo `custom/brightness` de Waybar muestra `󰃟 NN%`; rueda o clic ±5 %, clic derecho → 100 %.
- Si en el futuro se pierden los permisos de `/dev/i2c-*`: añadir `tu_usuario` al grupo `i2c` (`sudo usermod -aG i2c tu_usuario`, cerrar sesión) o crear regla udev; comprobar con `ddcutil detect --brief`.

### Mezclador de audio por aplicaciones (`hypr-mixer`)
- `SUPER+ALT+V` o clic derecho en el volumen de Waybar (también clic derecho del icono de micrófono).
- Lee `pactl -f json list sink-inputs`, `list sinks` y `list sources` (PipeWire/PulseAudio). Lista:
  - salida maestra (`@DEFAULT_SINK@`);
  - cada aplicación con audio (`application.name` + `media.name` si existe) con volumen y mute;
  - micrófonos reales (se excluyen los `.monitor`; si no hay micrófono, no aparece ninguno).
- Acciones por elemento: deslizador zenity (0–150 % salida/apps, 0–100 % micro), ±5 %, silenciar/activar, volver. `--list` imprime el estado en JSON (útil para depurar), incluidas todas las salidas en `sinks`.
- `hypr-mixer --set-sink NOMBRE` cambia la salida por defecto (`pactl set-default-sink`) y mueve las reproducciones activas a ella (`pactl move-sink-input`).
- El panel de control muestra todas las salidas de audio para elegir la que se quiera (ver más abajo); el módulo `wireplumber` de Waybar controla la salida actual (rueda ±5 %, clic silenciar); `custom/mic` muestra el micrófono real (señal `+12`).

### Otros scripts de escritorio
- `~/.local/bin/hypr-gpu-info`: JSON para `custom/gpu` (uso, temperatura, VRAM, potencia, relojes, estado P); usa `hypr_nvml.py` (NVML por `ctypes`, <1 ms) con reserva a `nvidia-smi`; clase `hot` si ≥80 °C/95 %.
- `~/.local/bin/hypr-mic-status`: JSON para `custom/mic` (texto vacío y clase `no-source` si no hay micrófono real). El clic silencia/activa y envía la señal `+12` a Waybar para refresco inmediato; el sondeo automático es cada 10 s.
- `~/.local/bin/hypr-rendimiento`: JSON de CPU (uso, temperatura de paquete, carga), memoria (porcentaje, usada/total, swap) y GPU (NVML/`nvidia-smi`) para la vista Rendimiento; se ejecuta cada segundo solo mientras esa vista está abierta.
- `~/.local/bin/hypr-network-menu`: menú de red con `nmcli` (estado de dispositivos, IP, activar/desactivar conexiones, abrir `nm-connection-editor`); `--list` para depurar.
- `~/.local/bin/hypr-session-menu`: menú de sesión (bloquear, suspender, reiniciar, apagar, cerrar sesión; confirmación zenity en las destructivas).
- `~/.local/bin/hypr-ui.py`: utilidades compartidas (reutiliza `hyprlauncher-menu.elegir` para wofi estilizado, `notificar`, `confirmar`, `escalar`, `barra`). Los scripts nuevos la importan.

### Temas y selector de fondo de pantalla (`hypr-wallpaper`)
- **Fondos libres incluidos:** 8 fondos originales 1920×1080 en `~/Imágenes/fondos/` (copia de `assets/wallpapers/`), todos **CC0 / dominio público** generados por código para este proyecto: `fondo-aurora`, `fondo-bosque`, `fondo-atardecer`, `fondo-oceano`, `fondo-estrellas`, `fondo-desierto`, `fondo-neon` y `fondo-pastel`. Se pueden añadir más imágenes a esa carpeta.
- `SUPER+ALT+W` abre wofi con los fondos (vista previa, marca `●` en el actual). El botón **Temas** del panel ofrece la misma selección integrada con miniaturas, además de tipo de paleta, esquema/modo/contraste, tema famoso y el botón **Importar fondos**.
- `hypr-wallpaper --list` devuelve JSON con `actual`, `fondos`, `tema`, `esquemas` (10 variantes de matugen), `modos` (`dark`, `light`, `smart`), `paletas` (12 temas famosos con colores de muestra), `roles_paleta` (15 roles con etiqueta), `paleta_personalizada`, `colores_actuales` (captura de la paleta aplicada desde `style.css`) y `temas_personalizados` (biblioteca de paletas guardadas).
- `hypr-wallpaper --import [ARCHIVO...] [--json]` copia imágenes (PNG, JPG, JPEG, WEBP o BMP) a `~/Imágenes/fondos` sin sobrescribir: si ya existe el nombre añade `-2`, `-3`…; sin argumentos abre el selector zenity. En el panel, el botón **Importar fondos** de la vista Temas cierra el panel, abre el selector, copia los archivos elegidos y vuelve a la vista Temas con el primer fondo importado seleccionado.
- `hypr-wallpaper --set RUTA [--paleta auto|ID_TEMA|personalizada] [--esquema TIPO] [--modo dark|light|smart] [--contraste -1..1] [--json]` aplica el fondo con `hyprctl hyprpaper wallpaper <monitor>,<ruta>` (hyprpaper 0.8.5), actualiza `~/.config/hypr/hyprpaper.conf` y la ruta de `~/.config/hypr/hyprlock.conf`, guarda las preferencias en `~/.config/hypr/tema_usuario.json` y regenera los estilos:
  - `--paleta auto` (por defecto): `matugen image` con `--prefer saturation --type <esquema> --mode <modo> --contrast <contraste>`.
  - `--paleta ID_TEMA`: `matugen json` con la paleta fija del tema (los temas famosos mandan sobre esquema/modo/contraste; el fondo se aplica igualmente).
  - `--paleta personalizada`: `matugen json` con los colores de `~/.config/hypr/paleta_personalizada.json`.
- `hypr-wallpaper --aplicar-paleta-personalizada [JSON] [--json]` guarda (si se pasa un objeto JSON parcial o completo de roles) y aplica la paleta personalizada sin cambiar el fondo; marca `"paleta": "personalizada"` en `tema_usuario.json`. Si no existe el archivo de paleta personalizada, se inicializa capturando los 15 colores de `~/.config/waybar/style.css` (o Catppuccin Mocha como reserva).
- `hypr-wallpaper --regenerar-colores [RUTA] [--json]` regenera los estilos con el tema guardado (auto, famoso o personalizada) sin tocar hyprpaper; `install.sh` lo usa al reinstalar para conservar el tema y la paleta personalizada en lugar de forzar matugen en modo oscuro por defecto.
- **Temas personalizados guardados:** `hypr-wallpaper --guardar-tema NOMBRE [JSON] [--json]` guarda la paleta del borrador (si se pasa JSON parcial o completo) o la paleta personalizada actual en `~/.config/hypr/temas_personalizados.json` (lista `{"temas":[{"nombre":..., "colores":{...}}]}`); si el nombre ya existe (sin distinguir mayúsculas) lo actualiza. `--borrar-tema NOMBRE [--json]` lo elimina y `--aplicar-tema-guardado NOMBRE [--json]` copia sus colores a `paleta_personalizada.json`, marca el tema personalizado y regenera los estilos. La biblioteca se conserva al reinstalar.
- **Módulo Colores del tema (paleta personalizada):** botón **󰏘 Colores** en la cabecera del panel o `hypr-panel colores` (IPC `openColores`, `closeColores`). Muestra los 15 roles (`primary`, `on_primary`, `primary_container`, `secondary`, `tertiary`, `error`, `on_error`, `surface`, `on_surface`, `on_surface_variant`, `surface_container_lowest`, `surface_container`, `surface_container_high`, `outline`, `outline_variant`) en dos columnas; al seleccionar uno se edita con deslizadores R/G/B (0–255) o campo hex `#RRGGBB` (se actualiza en vivo al escribir un hex válido), con vista previa grande y tira de colores. Debajo incluye una **vista previa en vivo (sin aplicar)** con una mini barra, un mini panel, botones primario/secundario/error, textos, notificación, campo y contornos pintados con el borrador de la paleta (`coloresDraft`): cambiar sliders/hex la actualiza al instante sin modificar Waybar, Quickshell ni el tema aplicado; nada se aplica hasta pulsar **Aplicar paleta personalizada**. La tarjeta izquierda tiene la sección **Mis temas guardados**: campo **Nombre del tema** + botón **Guardar tema** (guarda el borrador actual en `~/.config/hypr/temas_personalizados.json`; si repites nombre lo sobrescribe), y lista desplazable con muestra de colores, nombre y botones **Usar** (carga sus colores en el editor y la vista previa sin aplicar) y **Borrar**. Botones **Capturar tema actual** (copia los colores aplicados actualmente), **Descartar cambios** y **Aplicar paleta personalizada** (guarda `~/.config/hypr/paleta_personalizada.json`, cambia el tema a personalizada, ejecuta `matugen json` y reinicia los paneles para cargar los colores). IPC de edición: `selectColor <rol>`, `setCustomColor <rol> <#RRGGBB>`, `applyCustomPalette`, `captureCurrentColors`, `resetCustomColors`, `saveCustomTheme <nombre>`, `loadCustomTheme <nombre>`, `deleteCustomTheme <nombre>`. En la vista **Temas** aparece un tercer tipo **Personalizada** con acceso directo a **Editar colores personalizados** y vista previa de sus colores. Prueba en VM: módulo abierto y editor visible en dos columnas; IPC cambia `secondary` a `#3366ff` y al aplicar se actualizan `paleta_personalizada.json`, `tema_usuario.json` (`paleta: personalizada`), `style.css` (`@define-color secondary #3366ff`) y `Colores.js` de Quickshell; la vista previa en vivo pasa de `primary #ff8800` a `#22ccaa` al editar el borrador manteniendo `style.css` y `paleta_personalizada.json` sin cambios hasta aplicar; `--guardar-tema`/`--borrar-tema` y `saveCustomTheme`/`loadCustomTheme` crean, actualizan (sin distinguir mayúsculas), cargan y borran temas en `temas_personalizados.json`, mostrados en «Mis temas guardados».
- **Esquemas automáticos:** `scheme-tonal-spot` (por defecto), `scheme-vibrant`, `scheme-expressive`, `scheme-fidelity`, `scheme-content`, `scheme-neutral`, `scheme-monochrome`, `scheme-rainbow`, `scheme-fruit-salad` y `scheme-smart`. Modos: `dark`, `light` y `smart`. Contraste de -1 a 1 (por defecto 0).
- **Temas famosos (paletas fijas):** `catppuccin-mocha`, `catppuccin-latte`, `tokyo-night`, `gruvbox-dark`, `nord`, `rose-pine`, `dracula`, `everforest`, `kanagawa`, `one-dark`, `solarized-dark` y `monokai`.
- Tema por defecto: `{"esquema":"scheme-tonal-spot","modo":"dark","contraste":0.0,"paleta":"auto"}`. El panel lanza la aplicación desacoplada porque los hooks de matugen reinician los paneles; el archivo de tema se guarda antes de ejecutar matugen para no perderlo.
- **Rotación automática:** activa el cambio periódico de fondo en el panel (vista Temas → tarjeta **Rotación automática**) o por CLI:
  - `hypr-wallpaper --rotacion on [MINUTOS]` activa y crea/arranca el servicio de usuario `hypr-wallpaper-rotate.service` (`WantedBy=hyprland-session.target`).
  - `hypr-wallpaper --rotacion off` lo desactiva y detiene; `--rotacion minutos N` cambia el intervalo (1–43200 min) y reinicia el temporizador si estaba activo; `--rotacion estado` consulta el estado.
  - `hypr-wallpaper --siguiente` aplica el siguiente fondo en el momento. `--list` incluye `rotacion` (`activo`, `minutos`).
  - La configuración vive en `~/.config/hypr/rotacion_fondo.json`. Cada ciclo elige el siguiente fondo en orden alfabético (ciclando) y reaplica el tema guardado: con paleta **Automática** regenera la paleta con matugen (cambian los colores); con un **tema famoso** (paleta fija) solo cambia el fondo, sin regenerar colores ni reiniciar los paneles.
- También se pueden copiar imágenes a mano a `~/Imágenes/fondos/` y volver a abrir el selector o la vista Temas.
### Red y Bluetooth (panel y Waybar)
- `~/.local/bin/hypr-red-bt` (Python) centraliza NetworkManager (`nmcli`) y BlueZ (`bluetoothctl`): `--list` devuelve JSON con `wifi` (disponible, habilitado, dispositivo, conectado, redes y guardadas), `bluetooth` (disponible, encendido, nombre, dispositivos) y `conexiones`; las acciones `--wifi-toggle`, `--wifi-escanear`, `--wifi-conectar SSID [--password-stdin]` (la contraseña se lee por stdin y `nmcli` la recibe con `--ask`, sin aparecer en la línea de órdenes), `--wifi-desconectar`, `--bt-toggle`, `--bt-escanear`, `--bt-emparejar|--bt-conectar|--bt-desconectar MAC`, `--conexion-activar|--conexion-desactivar NOMBRE` devuelven JSON e incluyen el estado actualizado en `datos`. Los errores de `nmcli`/`bluetoothctl` se traducen a mensajes en español.
- En el panel, la vista **Red/BT** se abre con el botón de la cabecera o con `hypr-panel red` (IPC `openRed`). Al abrirla consulta `--list`; si hay Wi-Fi y no hay redes en caché lanza una búsqueda. El diálogo de contraseña usa `TextInput` con `echoMode: Password`; Enter conecta y Esc cancela.
- En Waybar: red → clic izquierdo abre `hypr-panel red`, clic derecho `hypr-network-menu` (que ahora incluye «Buscar redes Wi-Fi y Bluetooth (panel)»), clic central `nm-connection-editor`; Bluetooth → clic izquierdo enciende/apaga (`bluetoothctl power toggle`), clic derecho `bluedevil-wizard`, clic central `hypr-panel red`. Los tooltips indican los clics.
- Si no hay adaptador Wi-Fi/Bluetooth, la vista lo indica, desactiva los botones que lo requieren y muestra las conexiones existentes (Ethernet/VPN) con opción de activarlas/desactivarlas. Para redes ocultas, VPN o configuración avanzada está «Abrir Conexiones de red…» (`nm-connection-editor`).
- También se puede usar la terminal: `nmtui` o `nmcli device wifi list` / `nmcli device wifi connect "SSID" password "..."`; Bluetooth con `bluetoothctl` o `bluedevil-wizard`.

### Overview de espacios con Quickshell (`SUPER+Tab`)
- Configuración QML: `~/.config/quickshell/overview/shell.qml` (+ `Colores.js` generado por matugen). Se carga bajo demanda con `~/.local/bin/hypr-overview` y su proceso Quickshell se cierra al cerrar la vista para no consumir memoria en reposo (no se autostart).
- Ventana `PanelWindow` de capa overlay a pantalla completa (focusable, `Esc` o clic en el fondo cierra; `SUPER+Tab` alterna). Muestra tarjetas por espacio 1–5 y los existentes (11/12, etc.) con las ventanas de cada uno; clic en una ventana la enfoca con `hyprctl eval 'hl.dispatch(hl.dsp.focus({ window = "address:0x..." }))'`, clic en la cabecera de un espacio lo enfoca; refresca cada 0,9 s con `hyprctl -j workspaces/clients`.
- Cabecera con reloj/fecha en español y botones rápidos: **Bloquear**, **Fondo** (`hypr-wallpaper`), **Sesión** (`hypr-session-menu`).
- IPC: `~/.local/bin/hypr-overview [toggle|open|close|status|--start|--restart]` → `qs ipc -c overview call overview ...`; instancia: `qs list --all`.
- Aviso: Quickshell 0.3.2 avisa de que está compilado contra Qt 6.12.0 y el sistema tiene 6.12.1; funciona, pero si diera problemas hay que reconstruir/actualizar el paquete.

### Ventana de bienvenida dinámica (`hypr-bienvenida`)
- QML en `~/.config/quickshell/bienvenida/shell.qml` + `Colores.js` generado por matugen; se lanza con `~/.local/bin/hypr-bienvenida --auto` en el arranque de Hyprland y se muestra una sola vez (marca `~/.config/hypr/.bienvenida_vista`).
- Datos dinámicos vía `hypr-bienvenida --datos`: saludo según la hora y fecha en español, versión de Hyprland y monitor actual, tema/paleta y esquema, número de fondos/actual/rotación, salida de audio y volumen, red/IP/velocidad, layout y espacio activos, CPU/RAM/uptime, primeros pasos y atajos actuales (lee `hypr-atajos --list`, por lo que refleja tus combinaciones personalizadas).
- Se cierra con `Esc`, `Enter`, clic fuera, ✕ o «Entendido»; botones «Abrir panel» y «Ver ayuda». También está en el lanzador → **Configuración** → **Bienvenida y guía de inicio**.
- CLI: `hypr-bienvenida [toggle|open|close|status|--start|--restart|--datos|--auto|--reset]`. `--reset` borra la marca para que vuelva a mostrarse automáticamente en la próxima sesión; `--auto` sin marca la muestra una vez.

### Panel de control gráfico (`SUPER+ALT+D`)
- Todas las listas desplazables del panel (Atajos, Notificaciones, Temas, Red/BT y el selector de aplicaciones del diálogo de atajos) y la ayuda se desplazan con la rueda del ratón.
- QML en `~/.config/quickshell/panel/shell.qml` + `Deslizador.qml` + `GraficaLinea.qml` + `Colores.js` (generado por matugen). Se carga bajo demanda con `~/.local/bin/hypr-panel` y su proceso Quickshell se cierra al cerrar el panel para no consumir memoria en reposo (no se autostart).
- `~/.local/bin/hypr-panel [toggle|open|close|status|atajos|ajustes|temas|red|notificaciones|rendimiento [cpu|gpu]|--start|--restart]` controla la instancia Quickshell `panel` (IPC `qs ipc -c panel call panel ...`); las vistas también se abren desde la categoría **Configuración** del menú de aplicaciones (`SUPER+ALT+R`). Atajo `SUPER+ALT+D`; `Esc`, clic en el fondo o `SUPER+ALT+D` cierran. `--restart` solo actúa si el panel está abierto (no deja procesos ocultos).
- **Rendimiento:** clic en CPU/RAM/temperatura o GPU de Waybar, o `hypr-panel rendimiento cpu|gpu` (IPC `openRendimiento cpu|gpu`). La vista **RENDIMIENTO** tiene pestañas **CPU y memoria** y **Gráfica**: gráficas de línea de los últimos 60 s (muestreo de 1 s con `hypr-rendimiento --datos`), uso actual, temperatura de paquete, carga 1/5/15 min, RAM usada/total/swap; en GPU, uso, temperatura, VRAM, potencia, reloj y P-state. Al salir de la vista se detiene el muestreo y el panel se cierra y libera su proceso. `GraficaLinea.qml` dibuja con `Canvas` (rejilla, relleno, línea y punto actual) usando la paleta de matugen.
- **Cabecera:** título, `Hyprland · GPU · modo del monitor`, muestras de la paleta matugen, botón **󰌌 Atajos** (abre el editor de atajos), botón **󰒓 Ajustes** (abre la vista de apariencia, distribución y teclado), botón **󰏘 Temas** (abre la vista de fondos, esquemas y contraste), botón **󰤨 Red/BT** (abre la vista de Wi-Fi, conexiones y Bluetooth), botón **󰋖 Ayuda** (cierra el panel y abre la ayuda), reloj y fecha.
- **Atajos de teclado:** botón «Atajos» → lista de 138 acciones predefinidas agrupadas (Aplicaciones, Ventanas, Espacios, Layout, Grupos, Paneles, Escritorio, Sistema y Capturas) con su combinación actual; 60 de ellas no tienen combinación por defecto y muestran «Sin asignar» con botón «Asignar». Los atajos que ya tienen combinación asignada se resaltan con fondo y borde de acento, una franja lateral y la tecla en color primario; los no asignados quedan oscuros con «Sin asignar». Chips de filtro por grupo y sección **Personalizados**. «Cambiar»/«Asignar» entra en modo captura (con `ShortcutInhibitor` de Quickshell para que Hyprland no dispare atajos mientras se pulsa la nueva combinación); `Esc` cancela la captura y, sin captura ni diálogo, vuelve al panel. Los cambios de acciones predefinidas se guardan en `~/.config/hypr/atajos_usuario.lua` y los atajos nuevos (aplicaciones instaladas, comandos o combinaciones extra de acciones) en `~/.config/hypr/atajos_custom.lua`; ambos se aplican con `hyprctl reload`. `hyprland.lua` carga los primeros con `require("atajos_usuario")` mediante `atajo(id, por_defecto)`, registra cada despachador con `vincular(id, clave, despachador)` (acepta clave vacía para acciones sin atajo) y `accionDisponible(id, despachador)`; carga `require("atajos_custom")` para despachadores extra o `hl.dsp.exec_cmd(comando)`. Botón «+ Nuevo atajo» con **dos pestañas**: **«Aplicaciones»** (apps instaladas con buscador, iconos, nombre y descripción; lee los `.desktop` del sistema y de Flatpak) y **«Acciones»** (las 138 acciones con buscador, símbolo de grupo y combinación actual; si una acción no tiene atajo, «Crear atajo» se lo asigna, y si ya tiene, añade una combinación extra sin borrar la actual). Se elige, se pulsa «Capturar tecla», se ajusta el nombre si se quiere y se pulsa «Crear atajo», sin escribir comandos; el enlace «Modo avanzado» permite comando manual. «Reset» en predefinidos modificados, «Borrar» en personalizados y «Restablecer predefinidos»; validación de modificador mínimo, duplicados y conflictos con atajos activos. La ayuda `F1` es personalizable, pero `SUPER+F1` queda fijo. Por consola: `hypr-atajos --list`, `--apps`, `--set ID "SUPER + Return"`, `--reset ID`, `--reset-all`, `--add-app ETIQUETA ID_APP TECLA`, `--add-action ETIQUETA ID_ACCION TECLA`, `--add-custom ETIQUETA COMANDO TECLA`, `--del-custom ID`; IPC del panel: `openAtajos|closeAtajos|setShortcut <id> <tecla>|resetShortcut <id>|resetAllShortcuts|openNewShortcutDialog|closeNewShortcutDialog|setNewShortcutTab <pestana>|selectAppById <id_app>|selectActionById <id_accion>|addAppShortcut <etiqueta> <id_app> <tecla>|addActionShortcut <etiqueta> <id_accion> <tecla>|addCustomShortcut <etiqueta> <comando> <tecla>|deleteCustomShortcut <id>`.
- **Temas:** botón «Temas» → vista **TEMAS Y COLORES** con miniaturas de los fondos de `~/Imágenes/fondos`, botón **Importar fondos** (abre zenity, copia las imágenes a la carpeta de fondos y vuelve a la vista con el primer fondo importado seleccionado), tarjeta **Rotación automática** (activar/desactivar con el botón Activada/Desactivada, chips 5m/15m/30m/1h/2h/6h/24h y campo personalizado en minutos de 1 a 43200; elegir un intervalo cuando está desactivada también la activa automáticamente; la segunda línea indica el intervalo efectivo), elección de **Tipo de paleta**: **Automática (fondo)** con 10 esquemas de matugen, modo Oscuro/Claro/Automático y contraste, o **Temas famosos** con 12 paletas fijas (Catppuccin Mocha/Latte, Tokyo Night, Gruvbox Dark, Nord, Rosé Pine, Dracula, Everforest, Kanagawa Wave, One Dark, Solarized Dark y Monokai) con vista previa de colores; «Aplicar tema» guarda en `~/.config/hypr/tema_usuario.json`, actualiza hyprpaper/hyprlock y regenera Waybar/wofi/mako/bordes/paneles. IPC: `openTemas|closeTemas|selectThemeWallpaper <ruta>|selectThemePalette <auto|id>|selectThemeScheme <esquema>|selectThemeMode <modo>|setThemeContrast <n>|applyTheme`.
- **Red y Bluetooth:** botón «Red/BT» → vista **RED Y BLUETOOTH** con estado y conmutador de Wi-Fi, botón «Buscar redes», lista de redes con señal/seguridad/guardada y conectar/desconectar (diálogo de contraseña para redes nuevas protegidas), estado y conmutador de Bluetooth, «Buscar» y «Añadir dispositivo» (abre `bluedevil-wizard`), lista de dispositivos con Emparejar/Conectar/Desconectar y lista de conexiones (Ethernet/VPN) con Activar/Desactivar y botón «Abrir Conexiones de red…» (`nm-connection-editor`). IPC: `openRed|closeRed|reloadRed|wifiToggle|wifiScan|wifiConnect <ssid> <pass>|wifiDisconnect|openWifiDialog <ssid>|closeWifiDialog|bluetoothToggle|bluetoothScan`.
- **Audio:** lista de **salidas de audio** (`audio.sinks` de `pactl -f json list sinks`) en chips horizontales; la actual aparece marcada con `●` y cada chip muestra icono, descripción y volumen. Al pulsar otra salida se ejecuta `hypr-mixer --set-sink NOMBRE` (cambia la salida por defecto y mueve las aplicaciones que estaban sonando). Debajo: deslizador de salida maestra (0–150 %, botón de mute), micrófono real si existe (si no hay: «Sin micrófono conectado») y lista **por aplicaciones** con audio (`pactl -f json list sink-inputs`): nombre, media, deslizador 0–150 % y botón de mute por app. Los cambios se aplican con `pactl set-sink-volume @DEFAULT_SINK@`, `set-sink-input-volume <id>`, `set-source-volume @DEFAULT_SOURCE@` y sus `set-*-mute`; el refresco automático (1,8 s) se pausa mientras se arrastra un deslizador.
- **Pantalla:** deslizador de brillo DDC/CI (5–100 %; lee con `hypr-brightness --status` al abrir y aplica con `hypr-brightness set N`), nombre del monitor, modo actual detectado (p. ej. `1920×1080 @ 100 Hz`) y etiqueta DDC/CI.
- **Acciones:** botones con estado activo para **No molestar**, **Inhibir inactividad**, **Grabar pantalla** (*Detener grabación* mientras graba) y **Grabar región**; **Bloquear**, **Overview**, **Fondo de pantalla**, **Sesión** (cierran el panel y lanzan el script correspondiente), **Ver historial de notificaciones** y mantenimiento **Recargar Hyprland** / **Reiniciar Waybar**. La vista **NOTIFICACIONES** muestra visibles e historial de mako con botones Copiar, Actualizar y Descartar visibles.
- **Sistema:** tarjetas de CPU (uso, temperatura, carga), RAM (usado/total), GPU (uso, temp, VRAM, potencia, P-state), Red (interfaz, IP, velocidad), Monitor y Sesión (uptime y fondo actual).
- **Atajos** de referencia en el panel y pie con ayuda.
- `~/.local/bin/hypr-panel-data` genera el JSON de estado (PipeWire/PulseAudio, DND, grabación, inhibidor, CPU con delta en `/run/user/1000/hypr-panel-cpu`, RAM, GPU vía `hypr_nvml.py`, red con `ip`, `hyprctl -j monitors`, fondo y uptime). No consulta DDC/CI para no meter latencia en el refresco.
- **Rendimiento y consumo (medido en el equipo de desarrollo):**
  - Memoria en reposo: antes había 4 instancias Quickshell permanentes (~441 MB PSS entre overview, panel, ayuda y bienvenida); ahora no queda ninguna en reposo (se liberan ~440 MB) y solo vive el panel (~150 MB) mientras está abierto. Overview y ayuda se crean al abrirse y desaparecen al cerrarse.
  - CPU de Waybar: ~15,9 % de un núcleo antes y ~3,9 % después (medido con `systemctl --user show waybar.service -p CPUUsageNSec`): `hypr-gpu-info` usa NVML en lugar de lanzar `nvidia-smi`, brillo con caché de 120 s, GPU cada 5 s, micrófono cada 10 s, grabación/No molestar/inhibidor cada 30 s, notificaciones cada 5 s y refresco inmediato por señales RTMIN al cambiar cada estado. El resto de servicios están casi a 0 % (mako ~0,02 %, hypridle ~0,06 %, hyprpaper 0 %).
  - `hypr-rendimiento` tarda ~80 ms por muestra (incluido el arranque de Python y la lectura NVML) y solo se ejecuta con la vista Rendimiento abierta; el resto de scripts Python son bajo demanda o tienen intervalos largos. `hyprpaper` (~185 MB PSS) es el servicio fijo más pesado; se mantiene por su soporte de fondos por monitor y recarga por IPC.
  - Compromiso del modo bajo demanda: la primera apertura de un panel tarda ~1–1,5 s (carga de QML en frío); a cambio no consume nada en reposo. Mientras el panel está abierto, cambiar entre vista principal, Atajos, Ajustes, Temas, Red, Notificaciones y Rendimiento es instantáneo.
- `~/.local/bin/hypr-idle [toggle|on|off|status|--hold]`: inhibidor compartido por Waybar (`custom/idle`) y el panel; usa `org.freedesktop.ScreenSaver.Inhibit`/`UnInhibit` de hypridle y guarda cookie/PID en `/run/user/1000/hypr-idle.state`. Además: `--hold-steam` / `--release-steam` (inhibición reservada al vigilante de Steam) y `--listar` (estado de ambas inhibiciones en JSON).
- `~/.local/bin/hypr-steam-guard [--start|--stop|--status]`: mientras el cliente de Steam está abierto mantiene la pantalla encendida. Motivo: la interfaz de Steam es X11 (CEF) y al apagar el monitor y volverlo a encender, XWayland destruye esa ventana y el cliente aborta (`BMainLoop stalled`, `Stalled cross-thread pipe`) y se cierra solo. El vigilante detecta los procesos de Steam, activa la inhibición (`hypr-idle --hold-steam`) y la suelta al salir Steam; también borra `~/.steam/steam.pid` si queda obsoleto (hacía que Steam no arrancara). Arranca solo con la sesión (`hyprland.lua`).
- `~/.local/bin/hypr-apagar-pantalla [--estado|--apagar|--encender|--alternar]`: apaga o enciende el monitor a mano (DPMS) y consulta su estado (`--estado` devuelve JSON con `apagada` y `steam`). Lo usa el interruptor «Apagar la pantalla» de Ajustes → Interfaz → PANTALLA, que sirve para apagar la pantalla aunque la inactividad esté inhibida. Al apagar, el script deja un vigilante en segundo plano que vuelve a encender el monitor en cuanto detecta actividad: el movimiento del puntero siempre; el teclado y los botones del ratón solo si el usuario puede leer `/dev/input` (grupo «input»). Ojo: Hyprland, por su cuenta, **no** enciende los monitores apagados con DPMS; sin este vigilante la pantalla se quedaría apagada hasta que la reponga hypridle.
  - **Con Steam abierto se niega a apagar el monitor**: la interfaz de Steam es X11 y al apagar y encender la pantalla XWayland destruye su ventana y el cliente se queda colgado cargando los datos de usuario. El interruptor muestra el aviso y no hace nada; hay que cerrar Steam antes.
  - Para que también la despierte el teclado: `sudo usermod -aG input $USER` y cerrar sesión.
- IPC extra del panel para automatizar acciones: `qs ipc -c panel call panel ejecutar <id>` con ids `ayuda`, `dnd`, `idle`, `rec`, `region`, `lock`, `overview`, `wallpaper`, `session`, `reload_hypr`, `reload_waybar`.
- Matugen tiene `[templates.quickshell_panel]` (mismo `quickshell-colores.js` → `panel/Colores.js`, hook `hypr-panel --restart`). Tras editar el QML: `hypr-panel --restart` y mirar `qs list --all` / `/run/user/1000/quickshell/by-id/*/log.log`.

### Ventana de ayuda (`SUPER+F1`)
- QML en `~/.config/quickshell/ayuda/shell.qml` + `Colores.js` (generado por matugen). Se carga bajo demanda con `~/.local/bin/hypr-ayuda` y su proceso Quickshell se cierra al cerrar la ventana para no consumir memoria en reposo (no se autostart).
- Atajos **`F1`** y **`SUPER+F1`** (dos binds en `hyprland.lua`: `hl.bind("F1", ...)` y `hl.bind(mainMod .. " + F1", ...)`) → `~/.local/bin/hypr-ayuda toggle`. `Esc`, clic en el fondo, `F1` o `SUPER+F1` la cierran. Desde el panel de control también se abre con el botón **Ayuda** de la cabecera.
- `~/.local/bin/hypr-ayuda [toggle|open|close|status|--start|--restart]` controla la instancia Quickshell `ayuda` (IPC `qs ipc -c ayuda call ayuda ...`).
- La cabecera y el pie quedan fijos; el contenido central es desplazable con la **rueda del ratón / touchpad** o haciendo clic en la barra lateral de desplazamiento (indicador a la derecha). IPC extra: `qs ipc -c ayuda call ayuda irAlInicio|irAlFinal|desplazar <y>`.
- Contenido (todo en una tarjeta oscura a dos columnas con la paleta matugen, con filas y textos más amplios):
  - **Ventanas y espacios:** terminal, Dolphin, lanzadores, cerrar, flotante, maximizar, pantalla completa real, foco, espacios 1–10 y 11/12, mover ventanas, layouts master/scrolling, mitades KDE, scratchpad, overview y Alt+Tab.
  - **Ratón y gestos:** mover/redimensionar con SUPER, rueda con SUPER y gesto de 3 dedos.
  - **Escritorio y sistema:** aviso/ayuda, panel, fondos, mezclador, bloqueo, apagado, No molestar, cuentagotas, emojis, portapapeles, capturas (región/ventana/monitor), grabación (pantalla/región), teclas multimedia y de brillo.
  - **Cómo usar el escritorio:** 8 consejos (lanzar apps, panel, overview, fondos con matugen, swappy, grabación, atenuado/bloqueo automático e inhibidor, y clics de Waybar).
  - Pie con la ruta de esta guía completa.
- Matugen tiene `[templates.quickshell_ayuda]` (mismo `quickshell-colores.js` → `ayuda/Colores.js`, hook `hypr-ayuda --restart`).

### Atajos personalizables (`hypr-atajos`)
- Registro de **138 acciones predefinidas** en `~/.local/bin/hypr-atajos` (60 extra sin combinación por defecto, procedentes de dispatchers de Hyprland: ventanas, espacios, layout, grupos/pestañas y sistema), overrides en `~/.config/hypr/atajos_usuario.lua` (`return { ["id"] = "SUPER + ...", }`) y atajos nuevos en `~/.config/hypr/atajos_custom.lua` (`return { { id = "custom_1", etiqueta = "...", tecla = "SUPER + K", comando = "...", icono = "/ruta/icono.svg" }, { id = "custom_2", etiqueta = "Cerrar ventana", tecla = "SUPER + ALT + Y", comando = "", accion = "close" }, }`). `hyprland.lua` hace `require("atajos_usuario")` con `pcall`, envuelve los binds con `vincular(id, clave, despachador)` guardando cada despachador en `accionesRegistradas` (si la clave está vacía no crea bind, pero deja el despachador disponible), define `accionDisponible(id, despachador)` para las acciones sin atajo por defecto y carga `require("atajos_custom")`: si el atajo tiene `accion` reutiliza su despachador (combinación extra) y si tiene `comando` usa `hl.dsp.exec_cmd(comando)`. También se hicieron configurables `SUPER+J` (togglesplit) y las teclas `SUPER++`/`-`/`KP_Add`/`KP_Subtract` de tamaño de ventana.
- Grupos de acciones: Aplicaciones, Ventanas (42), Espacios (31), Layout (19), Grupos (16), Paneles (3), Escritorio (7), Sistema (10) y Capturas (5). Entre las nuevas: centrar/fijar/matar ventana, enfocar siguiente/anterior/última/urgente, traer al frente/enviar al fondo, intercambiar y mover ventana en el layout, pantalla completa falsa, enfocar monitor siguiente/anterior, cerrar ventanas del espacio, siguiente/anterior espacio usado, último espacio visitado, espacio vacío, preselección de split, mensajes master/scrolling, grupos con pestañas (crear, navegar, bloquear, mover dentro/ordenar, sacar, pestaña 1–5), menú de red, menú de sesión, volumen ±5 %, silenciar salida/micrófono, brillo ±5 % y recargar Hyprland.
- Selector gráfico de aplicaciones: `hypr-atajos --apps` devuelve JSON con las apps `.desktop` instaladas (sistema, usuario, Flatpak, Snap y `XDG_DATA_DIRS`) con `id`, `nombre`, `comentario`, `icono`, `iconoRuta`, `comando`, `categorias` y `busqueda`. `--add-app ETIQUETA ID_APP TECLA` crea el atajo a partir de esa app; `--add-action ETIQUETA ID_ACCION TECLA` asigna una combinación a una acción sin atajo o añade una extra si ya la tenía; `--add-custom ETIQUETA COMANDO TECLA` sigue disponible para el modo avanzado.
- Comandos: `hypr-atajos --list` (JSON, incluye `simbolo`, `busqueda` y `sin_asignar`), `--apps`, `--set ID TECLA`, `--reset ID`, `--reset-all`, `--add-app ETIQUETA ID_APP TECLA`, `--add-action ETIQUETA ID_ACCION TECLA`, `--add-custom ETIQUETA COMANDO TECLA`, `--del-custom ID`, con `--no-reload` opcional. `--set`/`--add-app`/`--add-action`/`--add-custom` normalizan modificadores, comprueban conflictos con otras acciones, atajos nuevos y atajos activos (`hyprctl -j binds`), y revierten si `hyprctl reload`/`configerrors` fallan. `--reset-all` restablece solo los predefinidos y conserva los personalizados.
- En el panel: `SUPER+ALT+D` → botón **Atajos** → «+ Nuevo atajo» abre un diálogo con pestañas **Aplicaciones** y **Acciones (ventanas, espacios…)**; buscador, lista a dos columnas con iconos/símbolos y combinación actual o «Sin asignar», vista previa, campo de nombre, captura de teclas con `Item { Keys.onPressed }` y `ShortcutInhibitor`, y botón «Crear atajo». En personalizados se muestra el icono de la app o el símbolo del grupo y «acción extra». IPC: `openAtajos`, `closeAtajos`, `setShortcut`, `resetShortcut`, `resetAllShortcuts`, `openNewShortcutDialog`, `closeNewShortcutDialog`, `setNewShortcutTab`, `selectAppById`, `selectActionById`, `addAppShortcut`, `addActionShortcut`, `addCustomShortcut`, `deleteCustomShortcut`.

### Ajustes visuales y de teclado (`hypr-ajustes`)
- `~/.local/bin/hypr-ajustes` (Python) gestiona overrides en `~/.config/hypr/ajustes_usuario.lua` (`return { ["gaps_in"] = 5, ["smart_gaps"] = true, ["kb_layout"] = "es", ... }`). `hyprland.lua` lo carga con `pcall(require, "ajustes_usuario")` y aplica `ajuste(clave, defecto)` a márgenes, borde, redondeo, opacidades, blur, sombras, animaciones, smart gaps, resize_on_border, preserve_split, scrolling_column_width, layout, force_split, kb_layout, kb_options, entrada (follow_mouse, sensitivity, natural_scroll, touchpad y gestos) y numlock.
- Valores por defecto actuales: `gaps_in=5`, `gaps_out=20`, `border_size=2`, `rounding=10`, `active_opacity=1.0`, `inactive_opacity=1.0`, `blur_size=3`, `blur_enabled=true`, `shadow_enabled=true`, `animations_enabled=true`, `smart_gaps=true`, `resize_on_border=false`, `preserve_split=true`, `scrolling_column_width=1.0`, `layout="dwindle"`, `force_split=2`, `kb_layout="es"`, `kb_options=""`, `fuente="JetBrainsMono Nerd Font"`, `escala_fuente=1.0`, `follow_mouse=1`, `sensitivity=0.0`, `mouse_natural_scroll=false`, `touchpad_natural_scroll=false`, `touchpad_tap_to_click=true`, `touchpad_drag_lock=0`, `touchpad_scroll_factor=1.0`, `touchpad_disable_while_typing=true`, `touchpad_clickfinger_behavior=false`, `gestures_workspace_swipe_distance=300`, `kb_numlock=false`.
- **Perfiles modulares:** en la parte superior de **Ajustes** hay dos grupos de tarjetas:
  - **Modo de escritorio:** **Rendimiento** (sin blur, sombras ni animaciones; bordes 1 px, redondeo 4, gaps 3/12), **Equilibrado** (valores por defecto) y **Bonito** (blur 6, sombras, animaciones, rounding 16, opacidad 0.97/0.92, gaps 6/24).
  - **Perfil de entrada:** **Touchpad** (scroll natural, tap-to-click, clic por dedos, drag lock con tiempo, scroll ×0.8, gestos 320 px), **Ratón** (valores por defecto, foco al puntero) y **Teclado puro** (`follow_mouse=0`: el foco no sigue al ratón).
  - **Combinaciones rápidas:** **Clásico** (Equilibrado + Ratón), **Portátil** (Bonito + Touchpad), **Sobremesa** (Bonito + Ratón) y **Foco** (Rendimiento + Teclado puro). Aplican ambos ámbitos en una sola recarga y el panel muestra cuál está activo o **Personalizado**.
  - **Perfiles automáticos:** dos interruptores independientes en **Ajustes**:
    - **Escritorio automático:** con batería aplica **Rendimiento**; con corriente aplica **Bonito**.
    - **Entrada automática:** si detecta un touchpad aplica **Touchpad**; si no, **Ratón**.
    La configuración vive en `~/.config/hypr/perfil_auto.json` y el daemon `hypr-perfil-auto` solo se mantiene vivo mientras alguna automatización está activada (consulta cada 5 s; si ambas están apagadas no queda ningún proceso). Se arranca con `hypr-perfil-auto --start` desde el autostart de Hyprland. Un cambio manual de perfil se respeta hasta que cambie la condición de energía o de touchpad. Por consola: `hypr-perfil-auto --escritorio on|off`, `--entrada on|off`, `--status`, `--once`, `--stop`; para pruebas se puede forzar la detección con `HYPR_PERFIL_AUTO_ENERGIA=bateria|corriente` y `HYPR_PERFIL_AUTO_TOUCHPAD=0|1`.
  Cada perfil solo cambia las claves de su ámbito; fuente, layout, teclado y atajos se conservan. Si ajustas manualmente una clave del ámbito, el perfil activo pasa a **Personalizado**. Los perfiles se definen de forma declarativa en `bin/hypr-ajustes` (`PERFILES` y `COMBINADOS`) y el panel los dibuja dinámicamente desde `--list`, así que añadir un modo nuevo no requiere tocar QML: basta añadir su definición y, si usa claves nuevas, `ESQUEMA` y `hyprland.lua`.
- **Smart gaps:** las reglas `workspace_rule`/`window_rule` que ponen gaps y borde a 0 con una sola ventana solo se registran si `smart_gaps` es verdadero; al desactivarlo desde el panel y recargar desaparecen.
- **Estructura del panel (`SUPER+ALT+D`):** tarjeta centrada con **barra lateral de navegación** (Inicio, Ajustes, Temas, Colores, Atajos, Red/BT, Notificaciones y Rendimiento; abajo Ayuda, Cerrar y reloj) y cabecera con título, subtítulo, muestras de paleta y reloj. La antigua fila de botones de cabecera se eliminó para dejar más espacio al contenido. Cada sección se abre en la misma tarjeta sin cerrar el panel; **Esc** vuelve a Inicio y solo cierra si ya estás en Inicio, y el clic fuera de la tarjeta cierra.
- **Ajustes del escritorio:** la vista se divide en dos pestañas para no mezclar todo en un scroll interminable: **«Escritorio y barra»** (perfiles de escritorio/entrada, combinaciones rápidas, perfiles automáticos, barra Waybar con posición/grosor/opacidad y overview/waybar) e **«Interfaz, ventanas y teclado»** (apariencia y márgenes, efectos y conducta, tipografía, distribución de ventanas, entrada/puntero y teclado). Incluye sliders (márgenes, borde, redondeo, opacidades, blur, ancho de columna en scrolling, escala de fuente, sensibilidad y velocidad de scroll del touchpad), interruptores (smart gaps, blur, sombras, animaciones, redimensionar desde borde, conservar división y opciones táctiles/ratón), chips de foco del puntero, drag lock, layout/force split, idioma del teclado (21 distribuciones), opciones XKB y tipografía (9 fuentes; se aplica al panel, Waybar, wofi, mako y hyprlock). El panel es responsivo: títulos/textos largos usan elipsis y los layouts pueden encogerse. Cada cambio se guarda y aplica con `hyprctl reload` (revierte si `configerrors`) sin cerrar el panel; botón «Restablecer ajustes». IPC: `openAjustes|openAjustesSeccion <general|interfaz>|closeAjustes|setSetting <clave> <valor>|applyProfile <id>|toggleAuto escritorio|entrada|setBarPosition <pos>|setBarThickness <n>|setBarOpacity <pct>|resetAllSettings|reloadSettings`. `hypr-panel --restart` consulta `vistaActual`/`seccionAjustes` antes de reiniciar el proceso Quickshell (p. ej. tras matugen al aplicar tema o paleta) y lo reabre en la misma vista y pestaña, de modo que el panel no se queda cerrado al aplicar cambios. IPC extra: `vistaActual`, `seccionAjustes`, `abrirVista <vista> [sub]`.
- CLI: `hypr-ajustes --list` (JSON con `valores`, `defectos`, `sobrescritos`, `opciones`, `perfiles`, `perfil_activo` y `auto`), `--set CLAVE VALOR`, `--reset CLAVE`, `--reset-all`, `--perfil ID [ID2 ...]` (individuales `rendimiento`, `equilibrado`, `bonito`, `touchpad`, `raton`, `teclado`; combinados `clasico`, `portatil`, `sobremesa`, `foco`; admite varios a la vez, p. ej. `--perfil rendimiento touchpad`), `--aplicar-tipografia`, `--no-reload`; valida tipos, rangos y opciones y revierte si falla la recarga. La tipografía se propaga con `--aplicar-tipografia` (también en los post-hooks de matugen para Waybar/wofi/mako). El modo del monitor y los colores de matugen se gestionan aparte (`hyprland.lua` y `hypr-wallpaper`).
- **Perfil automático y consumo:** si ambos interruptores automáticos están apagados (por defecto), `hypr-perfil-auto --start` termina inmediatamente y no queda proceso ni memoria extra. Si se activa alguno, el daemon ligero en Python (~12 MB) duerme la mayor parte del tiempo y solo ejecuta `hypr-ajustes --perfil ...` cuando cambia la firma de energía/touchpad; `--status` devuelve `auto`, `estado` (`energia`, `touchpad`), `daemon` y `perfiles_objetivo`. Log: `/run/user/1000/hypr-perfil-auto.log`.

### Barra configurable (`hypr-barra`)

- En **Panel → Ajustes → BARRA (WAYBAR)** se elige la posición (**Arriba**, **Abajo**, **Izquierda** o **Derecha**), el grosor (28–120 px; en lateral el mínimo es 68 px para que quepan los módulos compactos) y la **opacidad del fondo** (20–100 %, 86 % por defecto). La opacidad se aplica como bloque CSS propio al final de `style.css` y se recarga con `SIGUSR2` sin reiniciar Waybar; matugen lo reaplica tras regenerar el estilo.
- `hypr-barra` guarda el estado en `~/.config/hypr/barra_usuario.json` y modifica `~/.config/waybar/config.jsonc` (`position` y `height`/`width` según orientación) sin tocar el resto de módulos; si el usuario reinstala, `install.sh` conserva el estado y lo reaplica con `hypr-barra --sync`.
- **Barra lateral:** el módulo CFFI coloca los espacios **apilados** verticalmente (lee `posicion` de `barra_usuario.json` al iniciar) y la plantilla CSS da a cada espacio y al resto de módulos (`launcher`, `window`, `language`, `tray`, `mpris`, `bluetooth`, `cpu`, `memory`, `temperature`, `brightness`, `gpu`, `network`, `wireplumber`, `mic`, `idle`, `notif`, `dnd`, `clock`, `power`) una **cajita** con fondo `surface_container`, borde `primary` y contenido centrado. Los módulos vacíos (`#window.empty`, `#custom-mic.no-source`, `#custom-rec`, `#mpris.stopped`) no dibujan cajita. `hypr-barra` añade además un bloque CSS marcado (`/* hypr-aurora: cajitas de barra lateral */`) con `min-width = max(40, grosor_vertical - 20)` (tras reducir márgenes/rellenos laterales) para que las cajitas llenen el ancho útil exacto de la barra en cualquier grosor lateral (68–120 px) sin ensancharla; también ajusta dinámicamente el `max-length` en `config.jsonc` de `hyprland/window`, `mpris`, `bluetooth`, `network`, `wireplumber`, `cpu`, `memory`, `temperature`, `clock` y los módulos `custom/*` (`max(7, (grosor - 24) // 6)`) para que ningún texto (títulos, alias, SSID, «Silencio», GPU con uso y temperatura) ensanche la barra ni provoque saltos de `reserved`/pantalla; al volver a barra horizontal se restaura `max-length: 55` en ventana/mpris y se elimina el de los demás. El módulo CFFI también elide el texto de los espacios laterales. Matugen lo reaplica con `hypr-barra --sync`.
- **Adaptación automática:**
  - Hyprland reserva el hueco de Waybar (`reserved`) en el lado elegido; las ventanas, mitades y flotantes de `hypr-window-manager` ya calculan el área útil con `reserved` y se recolocan solos.
  - `config/matugen/templates/waybar.css` incluye reglas `window#waybar.left/right/bottom` que apilan los grupos, compactan módulos, ocultan el hueco vacío de MPRIS y ajustan márgenes; el estilo sigue generándose con matugen.
  - `hypr-barra` actualiza el anclaje y margen de mako en `~/.config/mako/config` para que las notificaciones no se solapen con la barra (arriba/abajo/derecha/izquierda) y recarga mako; el post-hook de matugen vuelve a aplicar `hypr-barra --sync` tras regenerar el estilo.
- CLI: `hypr-barra --list`, `--set-posicion top|bottom|left|right`, `--set-grosor N`, `--set-opacidad PCT`, `--sync`, `--no-reload`. Al cambiar posición o grosor se reinicia `waybar.service` (con `reset-failed` previo); al cambiar solo la opacidad se recarga el estilo con `SIGUSR2`; mako se recarga si cambió su configuración.
- IPC del panel: `setBarPosition <pos>`, `setBarThickness <n>`, `setBarOpacity <pct>`. `hypr-barra --list` devuelve `posicion`, `grosor`, `opacidad`, `opacidad_pct`, `posiciones`, `grosor_min`, `grosor_max`, `opacidad_min` y `opacidad_max`.
- Prueba en VM: barra a la izquierda/derecha reserva el grosor configurado (68, 72, 84, 100 y 120 px) con anchura de capa Waybar idéntica al grosor, `max-length` 7/8/10/12/16 y `min-width` 48/52/64/80/100 px; estable al variar el título de ventana (`OpenCode` → título largo → `x`), con una GPU simulada de texto largo (`󰢮 14% 60°C`) y durante 8–10 s sin cambios; en lateral los espacios quedan apilados en cajitas y el resto de módulos en cajitas centradas, `#window.empty` oculto sin ventana activa; desaparece el grupo vacío de MPRIS; mako cambia a `top-left` con margen lateral en barra derecha; la opacidad del fondo se refleja en `style.css` y en la barra.

### Vista previa de espacios en el overview (`SUPER+Tab`)

- **Panel → Ajustes → OVERVIEW (SUPER + TAB)** → interruptor **«Vista previa de los espacios de trabajo»** (`overview_vistas_previas`, activado por defecto; se guarda en `ajustes_usuario.lua` y no necesita recargar Hyprland).
- Con la vista previa activada, cada tarjeta de espacio muestra un **mini-mapa en vivo** con proporción del monitor: las ventanas se colocan en su posición y tamaño reales y cada una intenta mostrar su captura mediante `ScreencopyView` (`Quickshell.Wayland` + `Hyprland.toplevels`), con el nombre de la clase como respaldo si el compositor no entrega frames (por ejemplo, VM sin aceleración). Clic en una ventana la enfoca; clic en la cabecera del espacio cambia a ese espacio.
- Desactivado, el overview vuelve a la lista compacta de títulos y clases por espacio; el proceso Quickshell se cierra al salir en ambos modos.
- La tarjeta usa `hyprctl -j monitors` para el monitor enfocado y `hyprctl -j workspaces/clients` + `Hyprland.toplevels` para geometría y captura; el refresco sigue siendo cada 0,9 s mientras el overview está abierto.

### Vista previa al pasar por los iconos de Waybar

- **Panel → Ajustes → OVERVIEW (SUPER + TAB) Y WAYBAR** → interruptor **«Vista previa al pasar por los espacios de Waybar»** (`waybar_vistas_previas`, activado por defecto; se guarda en `ajustes_usuario.lua`). Al desactivarlo, `hypr-ajustes` detiene el proceso de vista previa y los iconos dejan de mostrar tarjeta al pasar el puntero.
- El módulo CFFI `cffi/espacios` avisa a `hypr-vista-previa mostrar ID` / `ocultar ID` al entrar o salir con el puntero; el icono también cambia de espacio al hacer clic (`hyprctl eval` de foco de espacio). La tarjeta es una ventana `PanelWindow` de Quickshell (`~/.config/quickshell/vista-previa/shell.qml`) a pantalla completa con máscara de entrada vacía (`mask: Region {}`), por lo que los clics atraviesan la tarjeta y siguen llegando a Waybar y a las ventanas.
- La tarjeta muestra el mismo mini-mapa en vivo que el overview (encabezado **ESPACIO N**, insignia **ACTIVO**, geometría real de `hyprctl -j clients` y capturas `ScreencopyView` con `Hyprland.toplevels`), colocada debajo/encima o a un lado de la barra según su posición (`hypr-barra --list`) y cerca del cursor (`hyprctl cursorpos`), con márgenes para no salirse del monitor enfocado. Se refresca cada 0,8 s mientras está visible y se oculta con un pequeño retardo al salir del icono.
- `hypr-vista-previa` arranca `qs -n -c vista-previa -d` al iniciar Waybar si el ajuste está activo (`asegurar`), lo detiene si se desactiva (`aplicar`/`detener`) y lo reinicia al cambiar el tema (`recargar`). Mientras está activada queda una instancia Quickshell en reposo (~67 MB PSS en la VM); desactivar el ajuste la elimina por completo. Logs: `/run/user/1000/quickshell/by-id/*/log.qslog`. Prueba en VM: hover sobre espacios 1–5 muestra la miniatura (contenido real de kitty, «Sin ventanas» en espacios vacíos), clic en icono cambia de espacio incluso con la tarjeta visible, barra arriba y abajo colocan la tarjeta en el lado correcto, y el interruptor del panel arranca/detiene el proceso.


---

## 5. Comandos de mantenimiento

```bash
# Recargar Hyprland y comprobar errores
hyprctl reload && hyprctl configerrors

# Ver atajos registrados (JSON)
hyprctl binds -j | python3 -m json.tool | less

# Servicios de usuario
systemctl --user status waybar hyprpaper hypridle hyprpolkitagent mako
systemctl --user restart waybar
systemctl --user restart hyprpaper
systemctl --user restart mako

# Comprobar que los scripts compilan
python3 -m py_compile ~/.local/bin/hyprlauncher-menu ~/.local/bin/hypr-window-manager ~/.local/bin/hypr-screenshot \
  ~/.local/bin/hypr_ui.py ~/.local/bin/hypr-brightness ~/.local/bin/hypr-gpu-info ~/.local/bin/hypr-mic-status \
  ~/.local/bin/hypr-mixer ~/.local/bin/hypr-wallpaper ~/.local/bin/hypr-network-menu ~/.local/bin/hypr-session-menu \
  ~/.local/bin/hypr-overview ~/.local/bin/hypr-record ~/.local/bin/hypr-idle ~/.local/bin/hypr-panel-data ~/.local/bin/hypr-panel \
  ~/.local/bin/hypr-ayuda ~/.local/bin/hypr-rendimiento ~/.local/bin/hypr_nvml.py ~/.local/bin/hypr-barra \
  ~/.local/bin/hypr-espacios ~/.local/bin/hypr-vista-previa
luac -p ~/.config/hypr/hyprland.lua

# Depurar el menú de apps sin abrirlo
~/.local/bin/hyprlauncher-menu --dump

# Estado de los scripts nuevos
~/.local/bin/hypr-brightness --status
~/.local/bin/hypr-gpu-info
~/.local/bin/hypr-mixer --list
~/.local/bin/hypr-wallpaper --list
~/.local/bin/hypr-espacios --datos
~/.local/bin/hypr-vista-previa status
~/.local/bin/hypr-network-menu --list
~/.local/bin/hypr-overview status
~/.local/bin/hypr-panel status
~/.local/bin/hypr-ayuda status
~/.local/bin/hypr-idle status
~/.local/bin/hypr-panel-data | python3 -m json.tool
qs list --all
qs ipc -c panel show
qs ipc -c ayuda show
qs ipc -c panel call panel ejecutar dnd   # probar acción del panel
ddcutil -d 1 --sleep-multiplier 0.5 getvcp 10 --brief
hyprctl hyprpaper listactive

# Regenerar tema con matugen
matugen image ~/Imágenes/fondos/fondo-aurora.png --prefer saturation --mode dark --config ~/.config/matugen/config.toml
systemctl --user restart waybar mako hypridle

# Ver qué layout tiene un espacio
hyprctl -j workspaces | python3 -c 'import sys,json; print([(w["id"], w.get("tiledLayout")) for w in json.load(sys.stdin)])'

# Espacios actuales y ventanas
hyprctl workspaces -j
hyprctl clients -j
```

### Si algo va mal
- **La barra no aparece:** `systemctl --user restart waybar` y mirar `journalctl --user -u waybar`.
- **No hay fondo:** `systemctl --user restart hyprpaper`.
- **El menú de apps no sale:** comprobar que no queda un lock viejo (`rm -f /run/user/1000/hyprlauncher-menu.lock`) y que hay un solo wofi (`pgrep -a wofi`).
- **El menú no cierra al clic fuera:** comprobar que existe el bind temporal solo mientras está abierto (se crea y destruye solo).
- **Pantalla de “lockscreen app died”:** `hyprctl eval 'hl.clear_crashed_lockscreen()'` desde otra TTY (o reiniciar).
- **El overview no abre:** `hypr-overview --restart` y mirar `qs list --all`; si Quickshell falla tras actualizar Qt, revisar `/run/user/1000/quickshell/by-id/*/log.log`.
- **El panel de control no sale o no refresca:** `hypr-panel open` o `hypr-panel rendimiento cpu`; comprobar `qs list --all` (en reposo no debe haber ninguna instancia; con el panel abierto aparece solo `panel`), `hypr-panel status` y los logs de Quickshell. Si dudas, `hypr-panel --restart` solo reinicia cuando está abierto.
- **Diálogo «Quickshell has crashed» al recargar/cerrar:** se debía al `Shortcut` de QML (Escape) con el desajuste Qt 6.12.0/6.12.1 del paquete: `QQuickShortcut::~QQuickShortcut` segfaultaba al destruir la configuración (recarga en caliente o `qs kill`). Se sustituyó en `overview`, `panel` y `ayuda` por un `Item` con `Keys.onPressed` + `forceActiveFocus()` al abrir; ya no aparecen diálogos de crash al recargar ni al reiniciar las instancias. Los informes antiguos de `~/.cache/quickshell/crashes/` se borraron. Si en el futuro Quickshell vuelve a avisar de la versión de Qt, conviene reconstruir/actualizar el paquete.
- **La ayuda no sale con F1 / SUPER+F1:** `hypr-ayuda --restart` y `qs ipc -c ayuda show`; comprobar que `hyprctl binds -j` incluye `F1` con `modmask: 0` y `modmask: 64` (SUPER). Si se editó `hyprland.lua`, ejecutar `hyprctl reload`.
- **El brillo no cambia:** `ddcutil detect --brief` debe detectar tu monitor; comprueba los permisos de `/dev/i2c-*` y el estado con `hypr-brightness --status` (puedes forzar el display con `HYPR_BRIGHTNESS_DISPLAY=N`).
- **Sin sonido en el mezclador:** comprobar `systemctl --user is-active pipewire pipewire-pulse wireplumber` y `hypr-mixer --list`.
- **Los menús wofi no salen:** comprobar que no queda un lock viejo (`rm -f /run/user/1000/hyprlauncher-menu.lock`) y que no hay un wofi colgado (`pgrep -a wofi`); `pkill -x wofi`.
- **matugen no actualiza la barra/wofi:** ejecutarlo a mano y mirar `journalctl --user -u waybar -n 30`; los CSS generados deben conservar `@define-color` y `alpha(...)`.
- **Restaurar una configuración anterior:** guarda siempre una copia antes de editar (`cp archivo archivo.bak-AAAAMMDD-HHMM`); para volver atrás, cópiala sobre el archivo original y recarga Hyprland/servicios.

---

## 6. Notas y cosas pendientes

- `input:layers_hog_keyboard_focus` / `layers_hog_keyboard_focus` no hace nada en Hyprland 0.57 (opción residual); se quitó del `.lua`.
- En **scrolling** no están implementadas las mitades (`SUPER+SHIFT+flechas` no hace nada); en **master** sí funcionan y además se añadió `mfact` con `+/-`.
- El `+`/`-` en master ajusta la proporción maestra/esclavas (no el reparto vertical entre esclavas individuales).
- El modo del monitor se escribe en `hl.monitor({ mode = "...", ... })` de `~/.config/hypr/hyprland.lua`: `install.sh` detecta el modo activo al instalar o usa `preferred` si no puede detectarlo; puedes forzarlo con `--mode` o editando el archivo. Si tu monitor no soporta VRR (`vrrCapable: no`), déjalo en `misc:vrr = 0`.
- **Bluetooth:** si no hay adaptador (`/sys/class/bluetooth` no existe; `bluetooth.service` se omite por `ConditionPathIsDirectory`) el módulo muestra «Sin adaptador». Con BlueZ, `bluez-utils` y `bluedevil` instalados, al añadir un dongle USB y activar `bluetooth.service` funcionan el módulo, `bluedevil-wizard` y la vista Red y Bluetooth del panel.
- **Micrófono:** no hay ninguna fuente real en PipeWire (solo monitores de los sinks), por eso `custom/mic` se oculta y el mezclador solo muestra salidas y aplicaciones. Al conectar un micro aparecerá solo.
- **Quickshell:** 0.3.2 avisa de que fue compilado con Qt 6.12.0 y el sistema tiene 6.12.1; el overview, el panel, la ayuda y la vista previa funcionan, pero conviene actualizar el paquete cuando haya rebuild. Las configuraciones `overview`, `panel`, `ayuda` y `bienvenida` se cargan bajo demanda y su proceso se cierra al salir (la bienvenida además se abre una sola vez con `--auto`). La configuración `vista-previa` es la única que puede quedar viva en reposo, sólo mientras el ajuste `waybar_vistas_previas` está activo; al desactivarlo se detiene y no queda ninguna instancia Quickshell. Cada una tiene su IPC y su `Colores.js` generado por matugen. No usar `Shortcut` de QML en estas configuraciones: con este desajuste de Qt provoca segfault en `QQuickShortcut` al recargar/cerrar; para `Escape` se usa `Item { Keys.onPressed: ... }` con `forceActiveFocus()`.
- **Rendimiento y memoria:** con la vista previa de Waybar desactivada, en reposo no debe quedar ningún proceso `qs`; si está activada, queda sólo `qs -n -c vista-previa -d` (~67 MB PSS) y su helper `hypr-espacios --waybar-stream`. Waybar usa intervalos largos y señales RTMIN para los módulos custom (GPU 5 s, brillo 60 s con caché, micrófono 10 s, notificaciones 5 s, grabación/no molestar/inhibidor 30 s). Si `waybar.service` sube mucho de CPU, comprobar con `systemctl --user show waybar.service -p CPUUsageNSec` y `ps -eo pid,pcpu,args | grep -E 'hypr-|qs '` qué script se repite; `hypr-brightness --status` debe responder en ~60 ms con caché (no ~0,5 s).
- **Panel de control:** el módulo `custom/idle` de Waybar y el panel comparten `hypr-idle` (estado real de inhibición); antes Waybar usaba el `idle_inhibitor` nativo con inhibición Wayland. `hypr-panel-data` guarda el delta de CPU en `/run/user/1000/hypr-panel-cpu`; no incluye brillo (se consulta aparte con `hypr-brightness --status`).
- **hyprpaper:** la versión 0.8.5 usa IPC nuevo; `hyprctl hyprpaper` solo acepta `wallpaper` y `listactive` (no `preload`/`unload`/`listloaded`).
- **Waybar:** el módulo `bluetooth` escribe una vez «no bluetooth controller found» al arrancar (normal sin adaptador); el antiguo `wireplumber` con `{format_source}` daba «argument not found» sin micrófono, por eso el micro va en `custom/mic`.
