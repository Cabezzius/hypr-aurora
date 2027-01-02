# hypr-aurora

Escritorio **Hyprland** para Arch Linux con Waybar, wofi, mako, matugen y paneles
hechos con **Quickshell**: bienvenida dinámica, overview de espacios, panel de control y ayuda.

Incluye scripts propios para grabación, capturas, mezclador de audio por aplicaciones,
brillo DDC/CI, fondos con matugen, mezclador de red/sesión, bloqueo con atenuado
progresivo y más.

> Probado con: **Hyprland 0.57.2** (configuración Lua), **hyprpaper 0.8.5**,
> **Waybar 0.16**, **matugen 4.2**, **Quickshell 0.3.2** y Arch Linux en un equipo
> con GPU NVIDIA (el módulo GPU es opcional). La configuración de Hyprland usa la API
> Lua de 0.57+.

## Guías paso a paso

- [Instalación paso a paso](docs/instalacion.md): requisitos, paquetes, `install.sh`, verificación, actualización y desinstalación.
- [Uso paso a paso](docs/uso-paso-a-paso.md): panel, atajos, temas, fondos y rotación, audio, red/Bluetooth, ventanas y mantenimiento diario.
- [Guía completa de referencia](docs/guia-uso.md): todos los archivos, scripts, atajos y detalles técnicos.

## Instalación automática desde Arch / Hyprland crudo

Si partes de Arch Linux (incluso en una TTY, sin Hyprland configurado) y quieres entrar directamente en hypr-aurora:

```bash
sudo pacman -S --needed git
git clone https://github.com/Cabezzius/hypr-aurora.git
cd hypr-aurora
./instalar-hyprland.sh
```

El script actualiza el sistema, instala Hyprland y todas las dependencias, configura **SDDM con autologin a Hyprland**, ejecuta `install.sh` y arranca SDDM si estás en una TTY. Tiene opciones `--dry-run`, `--no-sddm`, `--no-autologin`, `--no-start`, `--skip-update`, `--monitor` y `--mode` (`./instalar-hyprland.sh --help`).

Al entrar en Hyprland:

```bash
./verificar-instalacion.sh   # comprueba que todo ha salido bien (PASS/WARN/FAIL)
./demo-aurora.sh             # recorrido guiado por las funciones; --auto para modo automático
```

## Características

- **Hyprland**: `hyprland.lua` con layouts master/scrolling de prueba (espacios 11/12),
  smart gaps, `dwindle.force_split`, atajos tipo KDE (`hypr-window-manager`), reglas de
  ventanas, blur/sombras/animaciones y modo de monitor detectado al instalar (o
  `preferred`; ajústalo con `--mode` o en `hyprland.lua`).
- **Render de vídeos sin molestar:** la ventana de Godot con clase `Studio Godot Runtime`
  (la que usa el pipeline de vídeos) se abre **flotante, sin robar el foco y mandada al
  scratchpad** (`no_focus`, `focus_on_activate = false`, `workspace = "special:scratch"`),
  así que mientras se renderiza **no se ve ninguna ventana** y puedes seguir trabajando: no
  pierdes el teclado, el puntero no salta y el mosaico de ventanas no se mueve. Sin `no_focus`
  la ventana se llevaba el foco al crearse y el teclado se quedaba en una ventana invisible
  (pasaba con los previews, que duran un frame).
- **Layouts por espacio:** 11 = master, 12 y `special:magic` = scrolling con columnas a ancho
  completo; `SUPER + ALT + S` alterna el espacio activo entre scrolling y dwindle y el
  cambio se persiste en `~/.local/state/hypr-aurora/layouts_espacios.lua`, sobreviviendo a
  cambios de fondo/color y recargas de configuración.
- **Waybar**: workspaces con iconos por aplicación mediante módulo CFFI propio
  (`src/waybar-espacios.c`); al pasar el puntero por un icono de espacio se muestra una
  vista previa en vivo junto a la barra (configurable en Ajustes → **Waybar**), además
  de CPU/RAM/temperatura, brillo DDC, GPU NVIDIA, red, volumen, micrófono, inhibidor de
  inactividad, grabación, historial de notificaciones (icono `󰋚` + contador; clic abre
  la vista Notificaciones del panel y clic derecho descarta las visibles), No molestar,
  idioma, reloj y apagado. Tooltips detallados y menús al clic derecho.
- **Panel de control rediseñado (`SUPER+ALT+D`):** barra lateral de navegación fija (Inicio, Ajustes, Temas, Colores, Atajos, Red/BT, Notificaciones, Rendimiento), cabecera limpia con reloj y muestras de paleta, y **Ajustes** dividido en dos pestañas (*Escritorio y barra* e *Interfaz, ventanas y teclado*). El panel permanece abierto mientras se cambian ajustes; al aplicar tema o paleta, `hypr-panel --restart` recuerda la vista y pestaña actuales y reabre el panel ahí mismo. Solo se cierra con Esc (desde Inicio) o clic fuera.
- **Steam protegido:** `hypr-steam-guard` mantiene la pantalla encendida mientras el cliente de Steam está abierto, porque su interfaz es X11 y se destruye al apagar y encender el monitor (el cliente moría con `BMainLoop stalled`). Además borra el `steam.pid` obsoleto que impedía arrancar Steam.
- **Apagar la pantalla a mano:** Ajustes → *Interfaz, ventanas y teclado* → tarjeta **PANTALLA** con el interruptor «Apagar la pantalla» (`hypr-apagar-pantalla`). Apaga el monitor aunque la inactividad esté inhibida (el ojo de inhibición activado o una grabación) y lo vuelve a encender al detectar actividad (movimiento del puntero; también el teclado si el usuario está en el grupo `input`). **Con Steam abierto no se apaga**: su interfaz es X11 y se rompe al apagar y encender el monitor; el interruptor avisa y no hace nada.
- **Quickshell bajo demanda**: solo existe el proceso de la ventana abierta y se cierra al salir (se liberan ~440 MB frente a tener las cuatro instancias permanentes). La única excepción opcional es la vista previa de Waybar, que mantiene un proceso `vista-previa` mientras su ajuste está activo (~67 MB PSS en la VM) y se detiene al desactivarlo.
  - `bienvenida` (primera sesión o `hypr-bienvenida`): ventana dinámica con saludo, monitor y versión de Hyprland, tema/fondo/rotación, audio, red, layout, sistema, primeros pasos y los atajos actuales; se muestra una sola vez tras instalar y se puede reabrir o reiniciar con `hypr-bienvenida --reset`.
  - `overview` (`SUPER+Tab`): tarjetas por espacio con ventanas clicables.
  - `panel` (`SUPER+ALT+D`): audio maestro, **selección de salida de audio** y mezcla **por aplicación**, brillo, acciones
    rápidas, estado del sistema, **editor gráfico de atajos de teclado** (botón
    «Atajos»: 138 acciones, apps instaladas y combinaciones extra) y **ajustes
    visuales y de teclado** (botón «Ajustes»: márgenes, borde, redondeo, opacidades,
    blur, sombras, animaciones, smart gaps, layout, force split, idioma del teclado y
    opciones XKB), **temas** (botón «Temas»: miniaturas de los fondos, botón
    «Importar fondos» para copiar imágenes propias, **rotación automática** con
    intervalo configurable en minutos o presets, paleta
    automática con 10 esquemas de matugen o 12 temas famosos, modo
    oscuro/claro/automático y contraste; se guarda en
    `~/.config/hypr/tema_usuario.json` y la rotación en
    `~/.config/hypr/rotacion_fondo.json`), **atajos resaltados** (los que tienen
    combinación asignada se marcan con color de acento), **rendimiento** (clic en CPU,
    RAM/temperatura o GPU de Waybar: gráficas de los últimos 60 s de CPU, temperatura,
    RAM, GPU y VRAM con pestañas **CPU y memoria** / **Gráfica**; también
    `hypr-panel rendimiento cpu|gpu`) y **red/Bluetooth** (botón «Red/BT»: buscar
    y conectar Wi-Fi con diálogo de contraseña, activar/desactivar conexiones y
    Bluetooth, emparejar/conectar dispositivos y abrir Conexiones de red o el
    asistente Bluetooth), **notificaciones** (botón «Ver historial de
    notificaciones» y vista propia con visibles e historial de mako, copiar,
    actualizar y descartar visibles). Todo se aplica al instante y se guarda en
    `~/.config/hypr/{atajos_usuario,atajos_custom,ajustes_usuario}.lua`).
  - `ayuda` (`F1` / `SUPER+F1`): atajos y guía de uso con scroll.
- **matugen 4 + temas famosos**: paleta Material You generada desde el fondo (10 esquemas, modo oscuro/claro/automático y contraste) o paletas fijas de **Catppuccin Mocha/Latte, Tokyo Night, Gruvbox Dark, Nord, Rosé Pine, Dracula, Everforest, Kanagawa Wave, One Dark, Solarized Dark y Monokai**; colorea Waybar, wofi, mako, bordes de Hyprland, la pantalla de bloqueo (hyprlock) y los tres paneles de Quickshell.
- **Scripts** en `~/.local/bin/hypr*`: brillo (`hypr-brightness`), mezclador
  (`hypr-mixer`, con `--set-sink`), micrófono (`hypr-mic-status`), GPU (`hypr-gpu-info`), grabar
  (`hypr-record` con inhibición de inactividad), atajos (`hypr-atajos`), ajustes
  (`hypr-ajustes`), temas/fondos (`hypr-wallpaper`, con `--import`, `--rotacion`, `--siguiente`, `--aplicar-paleta-personalizada` y paleta personalizada editable), capturas con swappy
  (`hypr-screenshot`), red y Bluetooth (`hypr-network-menu`, `hypr-red-bt`),
  sesión (`hypr-session-menu`), DND (`hypr-dnd`), notificaciones
  (`hypr-notificaciones`), inhibidor (`hypr-idle`), rendimiento (`hypr-rendimiento` y
  `hypr_nvml.py`, `hypr-barra`), espacios y vista previa de Waybar (`hypr-espacios` y
  `hypr-vista-previa`), bienvenida/overview/panel/ayuda, gestor de
  ventanas (`hypr-window-manager`) y menú de apps/emojis/portapapeles
  (`hyprlauncher-menu`). El menú de apps **se ordena por tu uso real**: anota
  cada app que lanzas desde él (en la misma caché que usa el lanzador `SUPER+R`)
  y con esa cuenta coloca primero las categorías y apps que más abres, dejando
  al final las que nunca usas; también descarta lanzadores duplicados (Steam
  como Flatpak y como paquete del sistema sale una sola vez). La extensión
  `src/wofi-scroll.c` se compila al instalar en
  `~/.local/bin/hypr-wofi-scroll.so` y hace que el ratón mande en el menú: al abrirse
  se resalta la fila que hay bajo el puntero, la rueda mueve la selección (un elemento
  por muesca) y el clic activa la fila del puntero (o la selección movida con rueda o
  teclado si el puntero no se ha movido); las listas del panel y la ayuda también se
  desplazan con la rueda. El menú nunca mueve el cursor al abrirse ni al encadenar
  submenús, así que el ratón no queda despegado. `src/waybar-espacios.c` se compila a
  `~/.config/waybar/cffi/waybar-espacios.so` para los iconos de espacio con hover.
- **Atajos editables:** 138 acciones predefinidas (aplicaciones, ventanas, espacios,
  layout, grupos/pestañas, paneles, escritorio, sistema y capturas; 60 extra sin
  combinación por defecto basadas en dispatchers de Hyprland) más **atajos nuevos**
  desde un selector gráfico con pestañas: aplicaciones instaladas (buscador, iconos,
  sin saber comandos) y acciones del escritorio para asignar o añadir combinaciones
  extra; hay modo avanzado opcional. También por CLI (`hypr-atajos --list|--apps|
  --set ID TECLA|--reset ID|--reset-all|--add-app ETIQUETA ID_APP TECLA|--add-action
  ETIQUETA ID_ACCION TECLA|--add-custom ETIQUETA COMANDO TECLA|--del-custom ID`). Las
  personalizaciones viven en `~/.config/hypr/atajos_usuario.lua` y los atajos nuevos en
  `~/.config/hypr/atajos_custom.lua`; ninguno se sobrescribe al reinstalar.
- **Red y Bluetooth:** panel «Red/BT» + `hypr-red-bt` (NetworkManager/BlueZ), con búsqueda y conexión Wi-Fi, contraseña, conexiones Ethernet/VPN y emparejamiento Bluetooth; Waybar enlaza red y Bluetooth con el panel y los menús/asistentes del sistema.
- **Ajustes visuales, perfiles y entrada:** panel «Ajustes» (desplazable, con
  tarjetas de perfiles, sliders, interruptores y chips) respaldado por
  `hypr-ajustes` y `~/.config/hypr/ajustes_usuario.lua`. **Perfiles de escritorio**:
  Rendimiento (sin blur/sombras/animaciones), Equilibrado y Bonito (cristal,
  sombras, animaciones y bordes redondeados). **Perfiles de entrada**: Touchpad
  (scroll natural, toque, clic por dedos, drag lock y gestos), Ratón y Teclado
  puro (`follow_mouse=0`). Incluye combinaciones rápidas (**Clásico**,
  **Portátil**, **Sobremesa** y **Foco**) y **perfiles automáticos**: batería →
  Rendimiento / corriente → Bonito y touchpad detectado → Touchpad / si no →
  Ratón (`hypr-perfil-auto`, daemon solo activo si alguna automatización está
  encendida; configuración en `~/.config/hypr/perfil_auto.json`). Incluye gaps, borde, redondeo, opacidades, blur,
  sombras, animaciones, smart gaps, layout, ancho de columna en scrolling (1.0
  por defecto: ancho completo, también en el espacio mágico), escala de fuente,
  9 fuentes de interfaz (panel, Waybar, wofi, mako y bloqueo), force_split,
  sensibilidad, scroll del touchpad, foco del puntero, Bloq Num, 21 distribuciones
  de teclado y opciones XKB. Se aplica con `hyprctl reload` y revierte si hay
  errores; los perfiles se definen de forma declarativa (`PERFILES`) y se aplican
  con `hypr-ajustes --perfil ID`.
- **Barra configurable (`hypr-barra`):** panel «Ajustes» → **Barra (Waybar)**
  para moverla a **arriba, abajo, izquierda o derecha**, ajustar su grosor
  (28–120 px; 68 px mínimo en lateral) y la **opacidad del fondo** (20–100 %,
  86 % por defecto). Hyprland reserva el hueco y adapta ventanas/mitades; en
  lateral los espacios se apilan y cada módulo queda en una cajita centrada que
  se adapta al grosor exacto de la barra, sin ensancharla ni provocar saltos de
  pantalla al cambiar de ventana activa o de valores (bloque CSS y `max-length`
  dinámicos generados por `hypr-barra`), y mako reancla sus notificaciones.
  Estado en `~/.config/hypr/barra_usuario.json`; CLI `hypr-barra --set-posicion`,
  `--set-grosor`, `--set-opacidad`, `--list`, `--sync`.
- **Vista previa de espacios en el overview (`SUPER+Tab`):** configurable en
  Ajustes → **Overview** (`overview_vistas_previas`, activada por defecto).
  Cada espacio muestra un mini-mapa en vivo con las ventanas en su posición y
  tamaño reales (`ScreencopyView` + `Hyprland.toplevels`, con respaldo de la
  clase si no hay captura); desactivada vuelve a la lista de títulos.
- **Vista previa en los iconos de espacio de Waybar:** configurable en Ajustes →
  **Waybar** (`waybar_vistas_previas`, activada por defecto). Al pasar el
  puntero por un icono de espacio, una tarjeta Quickshell (`vista-previa`) muestra
  el mini-mapa en vivo del espacio junto a la barra, respetando su posición
  (arriba/abajo/izquierda/derecha) y sin bloquear clics; desactivada detiene el
  proceso de vista previa y libera su memoria.
- **Menú de apps:** iconos de categoría 64×64 con glifo Nerd Font centrado y
  colores de la paleta matugen actual; se regeneran solos al cambiar el tema.
  Incluye una categoría **Configuración** con accesos directos al panel de control,
  atajos, ajustes, temas y fondos, colores, red/Bluetooth, notificaciones, portapapeles
  y bienvenida. La ventana **crece con el contenido** (16 filas por defecto, ajustables
  con `hyprlauncher-menu --filas N`, sin tapar la barra de Waybar), así que las listas
  largas no se recortan a un número fijo de elementos.
- **Temas:** panel «Temas» con miniaturas de fondos, paleta **Automática**
  (10 esquemas de matugen: Tonal Spot, Vibrante, Expresivo, Fiel, Contenido,
  Neutro, Monocromo, Arcoíris, Ensalada de frutas, Inteligente; modo
  oscuro/claro/automático y contraste de -1 a 1), **Temas famosos** (Catppuccin
  Mocha/Latte, Tokyo Night, Gruvbox Dark, Nord, Rosé Pine, Dracula, Everforest,
  Kanagawa Wave, One Dark, Solarized Dark y Monokai) o **Personalizada**; se
  guarda en `~/.config/hypr/tema_usuario.json` y se regenera todo con
  `hypr-wallpaper`. Incluye 8 fondos libres CC0 en `assets/wallpapers/`.
- **Paleta personalizada (módulo Colores):** botón **Colores** en la cabecera
  del panel (`hypr-panel colores`) para editar los 15 roles del tema con
  deslizadores RGB o hexadecimal, con **vista previa en vivo** (mini barra,
  panel, botones, textos, error y notificación) que usa el borrador sin cambiar
  el tema hasta aplicar, capturar los colores actuales y aplicar la paleta
  personalizada (`~/.config/hypr/paleta_personalizada.json`) a Waybar, wofi,
  mako, bordes de Hyprland, hyprlock y Quickshell mediante matugen. Incluye
  biblioteca de **temas personalizados guardados** con nombre en
  `~/.config/hypr/temas_personalizados.json` (guardar, actualizar, usar y
  borrar; CLI `--guardar-tema`, `--aplicar-tema-guardado`, `--borrar-tema`).

Empieza por [`docs/instalacion.md`](docs/instalacion.md) si es la primera vez y por [`docs/uso-paso-a-paso.md`](docs/uso-paso-a-paso.md) para el día a día. La referencia técnica completa está en [`docs/guia-uso.md`](docs/guia-uso.md).

## Requisitos (Arch Linux)

```bash
sudo pacman -S --needed \
  hyprland hyprpaper hypridle hyprlock hyprlauncher hyprpicker hyprshutdown \
  hyprpolkitagent hyprcursor waybar wofi mako matugen quickshell \
  kitty dolphin networkmanager network-manager-applet libnotify zenity \
  grim slurp swappy wf-recorder wl-clipboard cliphist playerctl libpulse \
  ddcutil brightnessctl bluez-utils bluedevil python python-gobject \
  xdg-user-dirs xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji breeze gcc pkgconf
```

> Los scripts necesitan `python` y `python-gobject` (PyGObject/Gio). Los paquetes `ddcutil`,
> `brightnessctl`, `bluez-utils`, `bluedevil` y `nvidia-utils` son opcionales según tu
> hardware. `install.sh` comprueba los comandos y te dice exactamente qué falta.

- Sesión **Wayland/Hyprland** con PipeWire + WirePlumber (`pactl`/`wpctl`).
- Fuente **JetBrainsMono Nerd Font** (`ttf-jetbrains-mono-nerd`).
- Opcional: GPU NVIDIA para el módulo GPU (`nvidia-smi`).
- Opcional: `ddcutil` con permisos de lectura/escritura sobre `/dev/i2c-*`
  (normalmente ACL de udev/logind para tu usuario; si no, añade tu usuario al grupo
  `i2c` y vuelve a iniciar sesión).

## Instalación

```bash
git clone https://github.com/Cabezzius/hypr-aurora.git
cd hypr-aurora
chmod +x install.sh uninstall.sh
./install.sh --dry-run     # opcional: ver qué haría
./install.sh               # instalar
```

`install.sh`:

1. Comprueba dependencias y avisa de las que falten.
2. Hace copia de seguridad de `~/.config/{hypr,waybar,wofi,mako,matugen,quickshell}`
   y de `~/.local/bin/hypr*` en
   `~/.local/share/hyprland-dots-backup-AAAAMMDD-HHMMSS`.
3. Copia configs y scripts sustituyendo `@HOME@`, `@PICTURES@` y `@MONITOR@`.
4. Detecta el monitor activo con `hyprctl` (o usa `--monitor HDMI-A-1`, `DP-1`, etc.).
5. Instala el fondo de ejemplo en `~/Imágenes/fondos/` (o `xdg-user-dir PICTURES`).
6. Enlaza `waybar`, `mako`, `hyprpaper`, `hypridle` y `hyprpolkitagent` en
   `hyprland-session.target.wants`.
7. Genera los estilos y colores con **matugen**.
8. Imprime los siguientes pasos.

Opciones: `--dry-run`, `--ignore-missing`, `--monitor NOMBRE`, `--mode MODO`, `-h`.

Después:

```bash
hyprctl reload
systemctl --user restart waybar mako hypridle hyprpaper
```

o simplemente **cierra sesión y vuelve a entrar**.

Si el monitor no es `HDMI-A-1` y no estabas dentro de Hyprland al instalar, edita
`~/.config/hypr/hyprpaper.conf` (`monitor = ...`) o usa el selector de fondos
(`SUPER+ALT+W`), que detecta el monitor automáticamente.

### Brillo DDC/CI

`hypr-brightness` autodetecta el primer display DDC/CI con `ddcutil detect` y lo cachea
en `$XDG_RUNTIME_DIR/hypr-brightness.display`. Si tienes varios monitores:
`HYPR_BRIGHTNESS_DISPLAY=2` (o exporta la variable en tu entorno).

## Atajos principales

| Atajo | Acción |
|---|---|
| `F1` / `SUPER+F1` | Mostrar/cerrar la ayuda (atajos y uso) |
| `SUPER+Tab` | Overview de espacios y ventanas |
| `SUPER+ALT+D` | Panel de control gráfico |
| `SUPER+ALT+W` | Selector de fondo de pantalla (matugen) |
| `SUPER+ALT+V` | Mezclador de audio por apps (wofi) |
| `SUPER+ALT+R` | Menú de aplicaciones por categorías |
| `SUPER+R` | Lanzador rápido (hyprlauncher) |
| `SUPER+Q` / `SUPER+E` | Terminal (kitty) / Explorador (Dolphin) |
| `SUPER+C` | Cerrar ventana |
| `SUPER+F` / `SUPER+CTRL+F` | Maximizar / pantalla completa real |
| `SUPER+L` | Bloquear pantalla |
| `SUPER+ALT+N` | Modo No molestar |
| `PRINT` | Captura de región → swappy |
| `SUPER+SHIFT+R` / `SUPER+ALT+SHIFT+R` | Grabar pantalla / región |

La tabla completa está en [`docs/guia-uso.md`](docs/guia-uso.md) y dentro de la propia
ayuda (`F1`/`SUPER+F1`).

## Estructura del repositorio

```
bin/                         scripts hypr* (se instalan en ~/.local/bin)
src/wofi-scroll.c            extensión LD_PRELOAD para rueda/clic en wofi (se compila al instalar)
src/waybar-espacios.c        módulo CFFI de Waybar: iconos de espacio con vista previa al pasar
config/hypr/                 hyprland.lua, hypridle, hyprlock, hyprpaper, hyprlauncher, atajos_usuario.lua, atajos_custom.lua, ajustes_usuario.lua, tema_usuario.json
config/waybar/config.jsonc   módulos y acciones de Waybar
config/wofi/hypr-menu.conf   configuración del menú wofi
config/matugen/              config.toml + plantillas de Waybar, wofi, mako,
                             bordes Hyprland y paleta Quickshell
config/quickshell/           bienvenida/, overview/, panel/, ayuda/ y vista-previa/ (QML)
assets/wallpapers/           8 fondos libres originales CC0 (fondo-*.png)
docs/instalacion.md          guía de instalación paso a paso
docs/uso-paso-a-paso.md      guía de uso diaria paso a paso
docs/guia-uso.md             guía completa de uso y mantenimiento
instalar-hyprland.sh         instalación completa de Hyprland + hypr-aurora (Arch/TTY)
verificar-instalacion.sh     comprobación posterior a la instalación
demo-aurora.sh               recorrido guiado por las funciones del escritorio
install.sh / uninstall.sh
```

Los archivos **generados** (`waybar/style.css`, `wofi/hypr-menu.css`,
`mako/config`, `hypr/colores.lua`, `quickshell/*/Colores.js`) no se versionan: los crea
`install.sh` ejecutando matugen.

## Personalización

- **Fondo/tema**: panel «Temas» (con «Importar fondos» y «Rotación automática»), `SUPER+ALT+W` (`hypr-wallpaper`), `hypr-wallpaper --import [imagen...]`, `hypr-wallpaper --rotacion on 30` o `hypr-wallpaper --set <imagen> --paleta auto|catppuccin-mocha|... --esquema scheme-tonal-spot --modo dark --contraste 0`.
- **Plantillas visuales**: edita `~/.config/matugen/templates/*` y vuelve a ejecutar matugen (no edites los archivos generados).
- **Monitor/Hz**: `install.sh` detecta el monitor y el modo activo (o usa `--monitor`/`--mode`); también se puede editar `hl.monitor({...})` en `~/.config/hypr/hyprland.lua`.
- **Rutas**: si quieres tu propio fork, los `@HOME@`/`@PICTURES@`/`@MONITOR@` solo se
  sustituyen en la instalación; no los cambies en tus configs instaladas.

## Notas y limitaciones

- **Hyprland 0.57+**: usa configuración Lua (`hyprland.lua`); versiones anteriores no
  entienden `hl.*` ni `require("colores")`.
- **hyprpaper 0.8.5+**: su IPC con `hyprctl` solo admite `wallpaper` y `listactive`
  (el script ya lo usa así).
- **Quickshell 0.3.2 + Qt 6.12**: puede mostrar un aviso de versión; evita `Shortcut`
  de QML en estas configs (se usa `Item { Keys.onPressed }` para `Esc`) porque provoca
  un segfault al recargar/cerrar con el desajuste de versiones. Si puedes, actualiza
  `quickshell` cuando haya rebuild para Qt 6.12.1.
- **Bluetooth/micrófono**: los módulos son opcionales y se adaptan si no hay adaptador
  Bluetooth o micrófono real (`custom/mic` se oculta y el mezclador no muestra fuentes
  de monitor).
- **NVIDIA**: el módulo GPU y la extensión Flatpak de Steam de 32 bits se documentan en
  la guía; no son necesarios si usas otra GPU. `hypr-gpu-info` y `hypr-rendimiento`
  leen NVML por `ctypes` (<1 ms) con reserva a `nvidia-smi`.
- **Rendimiento**: Waybar usa intervalos largos y señales `RTMIN` para sus módulos
  custom (GPU por NVML cada 5 s, brillo con caché de 120 s, micrófono 10 s,
  notificaciones 5 s, grabación/No molestar/inhibidor 30 s); en el equipo de
  desarrollo `waybar.service` baja de ~15,9 % a ~3,9 % de un núcleo. Sin ventanas
  abiertas no hay procesos Quickshell de overview/panel/ayuda/bienvenida; si la vista
  previa de Waybar está activada queda sólo `qs -n -c vista-previa -d` (~67 MB PSS en
  la VM) y al desactivar el ajuste se detiene. Detalles en `docs/guia-uso.md`.
- **Fondos libres**: los 8 fondos `assets/wallpapers/fondo-*.png` son originales
  generados por código para este proyecto y se publican bajo CC0/dominio público; no
  dependen de imágenes externas.
- **Copia de seguridad**: `uninstall.sh` restaura la última copia creada por
  `install.sh`.

## Licencia

MIT (ver [`LICENSE`](LICENSE)).
