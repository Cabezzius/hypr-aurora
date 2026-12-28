# Instalación paso a paso de hypr-aurora

Esta guía instala el escritorio **hypr-aurora** en Arch Linux sobre una sesión **Hyprland 0.57+** ya funcional. El instalador no instala paquetes del sistema ni usa `sudo`: copia configuraciones y scripts en tu usuario, compila la extensión de wofi y hace copia de seguridad de lo que ya tengas.

> Para la referencia completa de archivos y comandos, consulta [`guia-uso.md`](guia-uso.md). Para aprender a usar el escritorio, consulta [`uso-paso-a-paso.md`](uso-paso-a-paso.md).

## Instalación automática desde Arch / Hyprland crudo

Si partes de una instalación de Arch Linux (también si solo tienes TTY, sin Hyprland configurado), este script hace todo el proceso:

```bash
# Si aún no tienes git en una instalación mínima:
sudo pacman -S --needed git

git clone https://github.com/Cabezzius/hypr-aurora.git
cd hypr-aurora
./instalar-hyprland.sh
```

`instalar-hyprland.sh`:

1. Comprueba que es Arch Linux y que se ejecuta como usuario normal (pide `sudo` cuando hace falta).
2. Inicializa el llavero de pacman si hiciera falta y actualiza el sistema (`pacman -Syu`).
3. Instala Hyprland, SDDM, Waybar, wofi, mako, matugen, Quickshell, PipeWire, NetworkManager, Bluetooth, navegador/terminal y el resto de dependencias de hypr-aurora.
4. Si no estás dentro de Hyprland, intenta detectar el monitor conectado por DRM y lo pasa a `install.sh`.
5. Configura **SDDM** como gestor de sesión, con **autologin a la sesión Hyprland** para tu usuario (si ya tienes otro gestor de sesión, no lo sustituye y te avisa).
6. Ejecuta `install.sh` con la configuración de hypr-aurora.
7. Si estás en una TTY, inicia SDDM al terminar para entrar directamente en Hyprland.

Opciones:

```bash
./instalar-hyprland.sh --dry-run        # ver el plan sin modificar nada
./instalar-hyprland.sh --monitor DP-1 --mode 2560x1440@144
./instalar-hyprland.sh --skip-update    # no ejecuta pacman -Syu
./instalar-hyprland.sh --no-sddm        # solo paquetes + configuración
./instalar-hyprland.sh --no-autologin   # SDDM sin autologin
./instalar-hyprland.sh --no-start       # no arrancar SDDM automáticamente
```

Después de entrar en Hyprland, pasa a [Verificar la instalación y ver la demo](#verificar-la-instalación-y-ver-la-demo). Si prefieres hacerlo a mano, sigue los pasos siguientes.

## 1. Requisitos previos

Necesitas:

- **Arch Linux** con una sesión **Hyprland** que arranque (desde SDDM, otro gestor de sesión o desde TTY). La configuración de este repo usa la API Lua de Hyprland 0.57+.
- **Wayland + PipeWire + WirePlumber** funcionando (`pactl` y `wpctl` disponibles).
- Acceso a internet para clonar el repositorio y, si es la primera vez, instalar los paquetes.
- Una cuenta de usuario normal; **no ejecutes el instalador como root**.

### Paquetes necesarios

Instala los paquetes base con:

```bash
sudo pacman -S --needed \
  git hyprland hyprpaper hypridle hyprlock hyprlauncher hyprpicker hyprshutdown \
  hyprpolkitagent hyprcursor waybar wofi mako matugen quickshell \
  kitty dolphin networkmanager network-manager-applet libnotify zenity \
  grim slurp swappy wf-recorder wl-clipboard cliphist playerctl libpulse \
  pipewire pipewire-pulse wireplumber \
  ddcutil brightnessctl bluez bluez-utils bluedevil \
  python python-gobject xdg-user-dirs \
  xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
  ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji breeze \
  gcc pkgconf gtk3
```

Paquetes opcionales según tu hardware:

- `nvidia-utils`: módulo de GPU NVIDIA en Waybar.
- `ddcutil`: brillo DDC/CI (normalmente necesita permisos de lectura/escritura en `/dev/i2c-*`; logind suele dar ACL al usuario de la sesión).
- `brightnessctl`: alternativa de brillo si no hay DDC/CI.

> `install.sh` comprueba los comandos obligatorios y te indica exactamente qué paquetes faltan. Si falta alguno se detiene, salvo que uses `--ignore-missing` (no recomendado para la primera instalación).

## 2. Clonar el repositorio

Elige la carpeta donde quieras tener el proyecto (por ejemplo `~/Proyectos`):

```bash
mkdir -p ~/Proyectos
cd ~/Proyectos
git clone https://github.com/Cabezzius/hypr-aurora.git
cd hypr-aurora
```

Si tienes configurada una clave SSH en GitHub, también puedes usar:

```bash
git clone git@github.com:Cabezzius/hypr-aurora.git
```

## 3. Revisar qué se va a instalar

Antes de tocar nada, ejecuta una simulación:

```bash
chmod +x install.sh uninstall.sh
./install.sh --dry-run
```

El instalador muestra:

- el monitor y el modo detectados,
- la carpeta de imágenes (la que devuelve `xdg-user-dir PICTURES`; en un sistema en español suele ser `~/Imágenes/fondos` y en inglés `~/Pictures/fondos`),
- qué configuraciones y scripts copiaría,
- la ruta de la copia de seguridad que crearía.

Si estás ejecutando el instalador **fuera** de Hyprland o tu monitor no se detecta bien, pásale el monitor y el modo manualmente:

```bash
./install.sh --monitor HDMI-A-1 --mode 1920x1080@100 --dry-run
```

Sustituye `HDMI-A-1` y `1920x1080@100` por los de tu equipo (`hyprctl monitors` dentro de Hyprland muestra el nombre y el modo actuales; también puedes usar `--mode preferred`).

Opciones del instalador:

| Opción | Uso |
|---|---|
| `--dry-run` | Muestra lo que haría sin copiar nada |
| `--monitor NOMBRE` | Fuerza el monitor para hyprpaper/hyprlock |
| `--mode MODO` | Fuerza el modo en `hyprland.lua` (p. ej. `1920x1080@100` o `preferred`) |
| `--ignore-missing` | Continúa aunque falten dependencias (solo para pruebas) |
| `-h`, `--help` | Muestra la ayuda |

## 4. Instalar

Con la sesión Hyprland iniciada (recomendado, para detectar monitor y modo):

```bash
./install.sh
```

Si todavía no estás dentro de Hyprland, indica monitor y modo:

```bash
./install.sh --monitor HDMI-A-1 --mode 1920x1080@100
```

### Qué hace `install.sh`

1. Comprueba comandos y dependencias.
2. Hace una copia de seguridad en `~/.local/share/hyprland-dots-backup-AAAAMMDD-HHMMSS` de:
   - `~/.config/hypr`, `waybar`, `wofi`, `mako`, `matugen` y `quickshell`,
   - los scripts `~/.local/bin/hypr*` que ya existieran.
3. Copia las configuraciones sustituyendo los marcadores `@HOME@`, `@PICTURES@`, `@MONITOR@` y `@MODE@`.
4. Conserva, si ya existían, tus archivos de personalización:
   - `~/.config/hypr/atajos_usuario.lua`
   - `~/.config/hypr/atajos_custom.lua`
   - `~/.config/hypr/ajustes_usuario.lua`
   - `~/.config/hypr/tema_usuario.json`
5. Instala todos los scripts `bin/*` en `~/.local/bin/`.
6. Compila `src/wofi-scroll.c` en `~/.local/bin/hypr-wofi-scroll.so` (rueda y clic en wofi).
7. Copia los 8 fondos libres CC0 en tu carpeta de fondos (`xdg-user-dir PICTURES` + `/fondos`, p. ej. `~/Imágenes/fondos/` o `~/Pictures/fondos/`) sin sobrescribir los que ya existan.
8. Enlaza `waybar`, `mako`, `hyprpaper`, `hypridle` y `hyprpolkitagent` en `~/.config/systemd/user/hyprland-session.target.wants/`.
9. Ejecuta `matugen` para generar los estilos y colores:
   - `~/.config/waybar/style.css`
   - `~/.config/wofi/hypr-menu.css`
   - `~/.config/mako/config`
   - `~/.config/hypr/colores.lua`
   - `~/.config/quickshell/{overview,panel,ayuda,bienvenida}/Colores.js`
10. Muestra los siguientes pasos.

> Los archivos generados por matugen no se versionan y no deben editarse a mano: edita las plantillas de `~/.config/matugen/templates/` y vuelve a aplicar el tema (o ejecuta `matugen`).

## 5. Aplicar los cambios

La forma recomendada es **cerrar sesión y volver a entrar en Hyprland**. Así se aplican todos los cambios y arrancan los servicios, los tres paneles y los procesos de autostart nuevos (`hyprlauncher`, `nm-applet`, el historial del portapapeles…).

Si no quieres cerrar sesión, recarga Hyprland y reinicia los servicios a mano:

```bash
hyprctl reload
hyprctl configerrors
systemctl --user restart waybar mako hypridle hyprpaper hyprpolkitagent
hypr-panel open          # o hypr-panel rendimiento cpu
hypr-overview open
hypr-ayuda open
```

Los paneles Quickshell se cargan bajo demanda y se cierran al salir; por eso ya no
arrancan en el autostart y `--restart` solo actúa sobre una instancia abierta.
`hyprctl configerrors` debe quedar vacío. Ten en cuenta que hasta que no cierres sesión y vuelvas a entrar, algunos autostart (como `hyprlauncher`, `nm-applet` o el vigilante de `cliphist` para el portapapeles) no se habrán iniciado.

## 6. Comprobar que todo funciona

Después de volver a entrar en Hyprland (o tras ejecutar los comandos anteriores), comprueba dentro de la sesión:

```bash
# Sin errores de configuración
hyprctl configerrors

# Scripts disponibles
hypr-atajos --list | python3 -c 'import sys,json; print(len(json.load(sys.stdin)), "atajos")'
hypr-wallpaper --list | python3 -c 'import sys,json; d=json.load(sys.stdin); print("fondos:", len(d["fondos"]), "tema:", d["tema"])'
hypr-mixer --list | head

# Quickshell: deben aparecer overview, panel y ayuda (y bienvenida tras el primer inicio)
qs list --all

# Servicios de usuario
systemctl --user is-active waybar mako hypridle hyprpaper hyprpolkitagent
```

Pruebas visuales rápidas:

- `F1` o `SUPER+F1`: abre la ayuda.
- `SUPER+ALT+D`: abre el panel de control (clic fuera o `Esc` lo cierra; clic dentro no).
- `SUPER+ALT+R`: menú de aplicaciones por categorías; dentro verás la categoría **Configuración** con accesos al panel, atajos, ajustes, temas, red y notificaciones.
- `SUPER+ALT+W`: selector de fondo de pantalla con wofi.
- `SUPER+Tab`: overview de espacios.

## Verificar la instalación y ver la demo

Dentro de Hyprland, desde la carpeta del repositorio:

```bash
./verificar-instalacion.sh
```

Comprueba entorno Hyprland, comandos, scripts, archivos generados, tema de hyprlock, fondo de hyprpaper, `configerrors`, opciones obsoletas, atajos, servicios, instancias de Quickshell, autostart, datos del panel, audio, fondos y red/Bluetooth. Muestra `PASS`, `WARN` o `FAIL` y devuelve código de salida 1 si hay errores.

Para ver las funciones en marcha sin cambiar tu configuración:

```bash
./demo-aurora.sh                 # recorrido guiado: pulsa Enter entre pasos
./demo-aurora.sh --auto --delay 3  # avanza automáticamente cada 3 segundos
```

Abre el panel principal, Atajos, Ajustes, Temas, Red/BT, Notificaciones, el overview y la ayuda, y los cierra al terminar.

Al entrar por primera vez en Hyprland aparece automáticamente la ventana **Bienvenido a hypr-aurora**, con datos reales de tu equipo y los atajos actuales. Se muestra una sola vez; para abrirla de nuevo: `hypr-bienvenida`, y para que vuelva a mostrarse automáticamente en la próxima sesión: `hypr-bienvenida --reset`.

## 7. Ajustes posteriores recomendados

- **Monitor y frecuencia:** puedes editarlo en `~/.config/hypr/hyprland.lua` (`hl.monitor({...})`) o reinstalar con `./install.sh --monitor ... --mode ...`.
- **Brillo DDC/CI:** comprueba `ddcutil detect --brief` y `hypr-brightness --status`. Si el monitor no es el primero, usa `HYPR_BRIGHTNESS_DISPLAY=N`.
- **Fondos y temas:** abre `SUPER+ALT+D` → **Temas**, elige fondo y paleta, pulsa «Aplicar tema». Desde ahí puedes importar fondos propios y activar la rotación automática.
- **Escala de fuente y apariencia:** `SUPER+ALT+D` → **Ajustes**.
- **Atajos:** `SUPER+ALT+D` → **Atajos**.
- **Wi-Fi/Bluetooth:** `SUPER+ALT+D` → **Red/BT**; necesita NetworkManager y BlueZ funcionando.
- **Micrófono:** aparece automáticamente en el panel y en Waybar si PipeWire detecta una fuente real.
- **Bluetooth/micrófono ausentes:** los módulos se adaptan y se ocultan o muestran «Sin adaptador»; no rompen el escritorio.

## 8. Actualizar hypr-aurora

```bash
cd ~/Proyectos/hypr-aurora
git pull --ff-only
./install.sh --dry-run
./install.sh
hyprctl reload
systemctl --user restart waybar mako hypridle hyprpaper
```

`install.sh` crea una copia de seguridad nueva y respeta tus archivos de personalización (`atajos_usuario.lua`, `atajos_custom.lua`, `ajustes_usuario.lua`, `tema_usuario.json`). Si añades fondos propios a tu carpeta de fondos (`xdg-user-dir PICTURES` + `/fondos`), tampoco se sobrescriben.

## 9. Restaurar o desinstalar

`uninstall.sh` restaura la copia de seguridad más reciente de `~/.local/share/hyprland-dots-backup-*`:

```bash
cd ~/Proyectos/hypr-aurora
./uninstall.sh
```

También puedes indicar una copia concreta:

```bash
./uninstall.sh ~/.local/share/hyprland-dots-backup-AAAAMMDD-HHMMSS
```

El desinstalador:

- detiene y retira el servicio de rotación de fondos si lo creaste,
- restaura `~/.config/*` y los scripts que estaban en la copia,
- no borra fondos ni archivos nuevos que no existieran antes (revísalos y bórralos a mano si quieres).

## 10. Problemas frecuentes en la instalación

| Síntoma | Qué mirar |
|---|---|
| «Faltan dependencias obligatorias» | Instala los paquetes que lista el propio instalador y vuelve a ejecutar `./install.sh` |
| El monitor o la resolución no son los correctos | Usa `./install.sh --monitor NOMBRE --mode MODO` o edita `hl.monitor({...})` en `~/.config/hypr/hyprland.lua` y ejecuta `hyprctl reload` |
| Waybar no aparece | `systemctl --user restart waybar` y `journalctl --user -u waybar -n 30` |
| No hay fondo | `systemctl --user restart hyprpaper`; comprueba `~/.config/hypr/hyprpaper.conf` |
| El panel no abre | `hypr-panel open` o `hypr-panel rendimiento cpu`; `qs list --all` debe mostrar solo `panel` mientras está abierto; revisa los logs en `/run/user/1000/quickshell/by-id/*/log.log` |
| Los menús wofi no salen | Comprueba que no queda un lock viejo (`rm -f /run/user/1000/hyprlauncher-menu.lock`) o un wofi colgado (`pkill -x wofi`) |
| El brillo no cambia | `ddcutil detect --brief` y `hypr-brightness --status`; revisa permisos de `/dev/i2c-*` |
| Aviso de Quickshell por versión de Qt | Es conocido con Quickshell 0.3.2 y Qt 6.12; funciona, pero actualiza Quickshell cuando haya rebuild |
| `matugen` no actualiza colores | Ejecuta `hyprctl reload`/reinicia Waybar y mira `journalctl --user -u waybar -n 30`; los CSS generados deben conservar `@define-color` y `alpha(...)` |
| En una VM el fondo no se pinta o hyprpaper/hyprlock dan errores de DRM/GBM | Comprueba que existe `/dev/dri/renderD128`; sin nodo render (por ejemplo `virtio-gpu` sin virgl) hyprpaper y el fondo de hyprlock pueden fallar aunque el resto del escritorio y los colores funcionen. Activa aceleración gráfica virtual o prueba en hardware real |
