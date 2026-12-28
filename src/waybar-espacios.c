// Módulo CFFI de Waybar: iconos de espacios con vista previa al pasar el puntero.
// Sustituye a hyprland/workspaces manteniendo el estilo #workspaces de style.css.

#include <gtk/gtk.h>
#include <glib-unix.h>
#include <signal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

// ABI mínima de Waybar CFFI v2 (resources/custom_modules/cffi_example/waybar_cffi_module.h)
typedef struct wbcffi_module wbcffi_module;

typedef struct {
  wbcffi_module* obj;
  const char* waybar_version;
  GtkContainer* (*get_root_widget)(wbcffi_module* obj);
  void (*queue_update)(wbcffi_module*);
} wbcffi_init_info;

typedef struct {
  const char* key;
  const char* value;
} wbcffi_config_entry;

const size_t wbcffi_version = 2;

typedef struct {
  int id;
  char* nombre;
  char* flags;
  char* iconos;
} DatosEspacio;

typedef struct BotonEspacio {
  struct ModuloEspacios* modulo;
  int id;
  GtkWidget* boton;
  GtkWidget* label;
  char* nombre;
  char* flags;
  char* iconos;
} BotonEspacio;

typedef struct ModuloEspacios {
  wbcffi_module* modulo;
  GtkWidget* caja;
  GPtrArray* botones;
  GPtrArray* pendientes;
  GString* acumulado;
  char* ruta_espacios;
  char* ruta_previa;
  GIOChannel* canal;
  guint fuente_io;
  guint watch_hijo;
  guint reintento_id;
  GPid pid_hijo;
  gboolean destruido;
  gboolean lateral;
  int max_chars;
} ModuloEspacios;

static void leer_estado_barra(gboolean* lateral, int* grosor_vertical) {
  *lateral = FALSE;
  *grosor_vertical = 68;
  const char* home = g_get_home_dir();
  gchar* ruta = g_build_filename(home, ".config", "hypr", "barra_usuario.json", NULL);
  gchar* contenido = NULL;
  gsize len = 0;
  if (g_file_get_contents(ruta, &contenido, &len, NULL)) {
    const char* p = strstr(contenido, "\"posicion\"");
    if (p) {
      p = strchr(p, ':');
      if (p) {
        p++;
        while (*p == ' ' || *p == '\t' || *p == '\n' || *p == '\r')
          p++;
        if (*p == '"')
          p++;
        *lateral = g_str_has_prefix(p, "left") || g_str_has_prefix(p, "right");
      }
    }
    p = strstr(contenido, "\"grosor_vertical\"");
    if (p) {
      p = strchr(p, ':');
      if (p) {
        gchar* fin = NULL;
        long valor = strtol(p + 1, &fin, 10);
        if (fin != p + 1 && valor >= 68 && valor <= 120)
          *grosor_vertical = (int)valor;
      }
    }
    g_free(contenido);
  }
  g_free(ruta);
}

static void ejecutar_script(ModuloEspacios* m, const char* ruta, const char* accion, int id) {
  (void)m;
  if (!ruta || !g_file_test(ruta, G_FILE_TEST_IS_EXECUTABLE))
    return;
  gchar* cotizada = g_shell_quote(ruta);
  gchar* comando;
  if (accion && *accion) {
    if (id > 0)
      comando = g_strdup_printf("%s %s %d", cotizada, accion, id);
    else
      comando = g_strdup_printf("%s %s", cotizada, accion);
  } else if (id > 0) {
    comando = g_strdup_printf("%s %d", cotizada, id);
  } else {
    comando = g_strdup(cotizada);
  }
  g_spawn_command_line_async(comando, NULL);
  g_free(comando);
  g_free(cotizada);
}

static void al_click(GtkButton* boton, gpointer data) {
  (void)boton;
  BotonEspacio* b = data;
  ejecutar_script(b->modulo, b->modulo->ruta_espacios, "--activar", b->id);
}

static gboolean al_entrar(GtkWidget* widget, GdkEventCrossing* evento, gpointer data) {
  (void)widget;
  (void)evento;
  BotonEspacio* b = data;
  ejecutar_script(b->modulo, b->modulo->ruta_previa, "mostrar", b->id);
  return FALSE;
}

static gboolean al_salir(GtkWidget* widget, GdkEventCrossing* evento, gpointer data) {
  (void)widget;
  (void)evento;
  BotonEspacio* b = data;
  ejecutar_script(b->modulo, b->modulo->ruta_previa, "ocultar", b->id);
  return FALSE;
}

static BotonEspacio* buscar_boton(ModuloEspacios* m, int id) {
  for (guint i = 0; i < m->botones->len; i++) {
    BotonEspacio* b = g_ptr_array_index(m->botones, i);
    if (b->id == id)
      return b;
  }
  return NULL;
}

static void actualizar_estilo(BotonEspacio* b) {
  GtkStyleContext* ctx = gtk_widget_get_style_context(b->boton);
  const char* clases[] = {"active", "empty", "urgent", "visible", "persistent", NULL};
  for (int i = 0; clases[i]; i++)
    gtk_style_context_remove_class(ctx, clases[i]);
  const char* f = b->flags ? b->flags : "";
  if (strchr(f, 'a')) gtk_style_context_add_class(ctx, "active");
  if (strchr(f, 'e')) gtk_style_context_add_class(ctx, "empty");
  if (strchr(f, 'u')) gtk_style_context_add_class(ctx, "urgent");
  if (strchr(f, 'v')) gtk_style_context_add_class(ctx, "visible");
  if (strchr(f, 'p')) gtk_style_context_add_class(ctx, "persistent");
}

static void actualizar_boton(BotonEspacio* b, const char* nombre, const char* flags, const char* iconos) {
  g_free(b->nombre);
  g_free(b->flags);
  g_free(b->iconos);
  b->nombre = g_strdup(nombre ? nombre : "");
  b->flags = g_strdup(flags ? flags : "");
  b->iconos = g_strdup(iconos ? iconos : "");
  gchar* texto;
  if (b->iconos && *b->iconos)
    texto = g_strdup_printf("%s %s", b->nombre, b->iconos);
  else
    texto = g_strdup(b->nombre);
  gchar* markup = g_markup_escape_text(texto, -1);
  gtk_label_set_markup(GTK_LABEL(b->label), markup);
  g_free(markup);
  g_free(texto);
  actualizar_estilo(b);
}

static BotonEspacio* crear_boton(ModuloEspacios* m, int id) {
  BotonEspacio* b = g_new0(BotonEspacio, 1);
  b->modulo = m;
  b->id = id;
  b->boton = gtk_button_new();
  gtk_button_set_relief(GTK_BUTTON(b->boton), GTK_RELIEF_NONE);
  gtk_widget_set_focus_on_click(b->boton, FALSE);
  gtk_widget_set_can_focus(b->boton, FALSE);
  b->label = gtk_label_new("");
  if (m->lateral && m->max_chars > 0) {
    gtk_label_set_ellipsize(GTK_LABEL(b->label), PANGO_ELLIPSIZE_END);
    gtk_label_set_single_line_mode(GTK_LABEL(b->label), TRUE);
    gtk_label_set_max_width_chars(GTK_LABEL(b->label), m->max_chars);
  }
  gtk_container_add(GTK_CONTAINER(b->boton), b->label);
  gtk_widget_add_events(b->boton, GDK_ENTER_NOTIFY_MASK | GDK_LEAVE_NOTIFY_MASK);
  g_signal_connect(b->boton, "clicked", G_CALLBACK(al_click), b);
  g_signal_connect(b->boton, "enter-notify-event", G_CALLBACK(al_entrar), b);
  g_signal_connect(b->boton, "leave-notify-event", G_CALLBACK(al_salir), b);
  gtk_box_pack_start(GTK_BOX(m->caja), b->boton, FALSE, FALSE, 0);
  gtk_widget_show_all(b->boton);
  g_ptr_array_add(m->botones, b);
  return b;
}

static void liberar_boton(gpointer p) {
  BotonEspacio* b = p;
  if (!b)
    return;
  g_free(b->nombre);
  g_free(b->flags);
  g_free(b->iconos);
  g_free(b);
}

static void liberar_dato(gpointer p) {
  DatosEspacio* d = p;
  if (!d)
    return;
  g_free(d->nombre);
  g_free(d->flags);
  g_free(d->iconos);
  g_free(d);
}

static gint comparar_botones(gconstpointer a, gconstpointer b) {
  const BotonEspacio* ba = *(BotonEspacio* const*)a;
  const BotonEspacio* bb = *(BotonEspacio* const*)b;
  return ba->id - bb->id;
}

static void aplicar_estado(ModuloEspacios* m) {
  if (m->destruido)
    return;
  GHashTable* vistos = g_hash_table_new(g_direct_hash, g_direct_equal);
  for (guint i = 0; i < m->pendientes->len; i++) {
    DatosEspacio* d = g_ptr_array_index(m->pendientes, i);
    BotonEspacio* b = buscar_boton(m, d->id);
    if (!b)
      b = crear_boton(m, d->id);
    actualizar_boton(b, d->nombre, d->flags, d->iconos);
    g_hash_table_insert(vistos, GINT_TO_POINTER(d->id), GINT_TO_POINTER(1));
  }
  // Quitar espacios que ya no existen
  for (guint i = 0; i < m->botones->len;) {
    BotonEspacio* b = g_ptr_array_index(m->botones, i);
    if (!g_hash_table_contains(vistos, GINT_TO_POINTER(b->id))) {
      gtk_widget_destroy(b->boton);
      g_ptr_array_remove_index(m->botones, i);
      liberar_boton(b);
    } else {
      i++;
    }
  }
  // Mantener orden ascendente por id
  GPtrArray* orden = g_ptr_array_new();
  for (guint i = 0; i < m->botones->len; i++)
    g_ptr_array_add(orden, g_ptr_array_index(m->botones, i));
  g_ptr_array_sort(orden, comparar_botones);
  for (guint i = 0; i < orden->len; i++) {
    BotonEspacio* b = g_ptr_array_index(orden, i);
    gtk_box_reorder_child(GTK_BOX(m->caja), b->boton, (gint)i);
  }
  g_ptr_array_free(orden, TRUE);
  g_hash_table_destroy(vistos);
  for (guint i = 0; i < m->pendientes->len; i++)
    liberar_dato(g_ptr_array_index(m->pendientes, i));
  g_ptr_array_set_size(m->pendientes, 0);
}

static void procesar_linea(ModuloEspacios* m, gchar* linea) {
  if (g_str_has_prefix(linea, "W\t")) {
    gchar** partes = g_strsplit(linea, "\t", 5);
    if (partes[1]) {
      DatosEspacio* d = g_new0(DatosEspacio, 1);
      d->id = atoi(partes[1]);
      d->nombre = g_strdup(partes[2] ? partes[2] : "");
      d->flags = g_strdup(partes[3] ? partes[3] : "");
      d->iconos = g_strdup(partes[4] ? partes[4] : "");
      if (d->id > 0)
        g_ptr_array_add(m->pendientes, d);
      else
        liberar_dato(d);
    }
    g_strfreev(partes);
  } else if (linea[0] == 'F') {
    aplicar_estado(m);
  }
}

static void procesar_lineas(ModuloEspacios* m) {
  for (;;) {
    char* nl = strchr(m->acumulado->str, '\n');
    if (!nl)
      break;
    gsize len = (gsize)(nl - m->acumulado->str);
    gchar* linea = g_strndup(m->acumulado->str, len);
    if (len > 0 && linea[len - 1] == '\r')
      linea[len - 1] = '\0';
    procesar_linea(m, linea);
    g_free(linea);
    g_string_erase(m->acumulado, 0, (gssize)(len + 1));
  }
}

static gboolean reintento_flujo(gpointer data);

static void programar_reinicio(ModuloEspacios* m) {
  if (m->destruido || m->reintento_id)
    return;
  m->reintento_id = g_timeout_add(600, reintento_flujo, m);
}

static void cerrar_canal(ModuloEspacios* m) {
  if (m->fuente_io) {
    g_source_remove(m->fuente_io);
    m->fuente_io = 0;
  }
  if (m->canal) {
    g_io_channel_shutdown(m->canal, FALSE, NULL);
    g_io_channel_unref(m->canal);
    m->canal = NULL;
  }
}

static gboolean leer_flujo(GIOChannel* src, GIOCondition cond, gpointer data) {
  ModuloEspacios* m = data;
  gchar buf[4096];
  for (;;) {
    gsize n = 0;
    GError* error = NULL;
    GIOStatus estado = g_io_channel_read_chars(src, buf, sizeof(buf), &n, &error);
    if (error)
      g_error_free(error);
    if (estado == G_IO_STATUS_NORMAL && n > 0) {
      g_string_append_len(m->acumulado, buf, (gssize)n);
      procesar_lineas(m);
    } else if (estado == G_IO_STATUS_AGAIN) {
      break;
    } else if (estado == G_IO_STATUS_EOF) {
      m->fuente_io = 0;
      cerrar_canal(m);
      programar_reinicio(m);
      return G_SOURCE_REMOVE;
    } else {
      break;
    }
  }
  if (cond & (G_IO_HUP | G_IO_ERR)) {
    m->fuente_io = 0;
    cerrar_canal(m);
    programar_reinicio(m);
    return G_SOURCE_REMOVE;
  }
  return G_SOURCE_CONTINUE;
}

static void al_terminar_hijo(GPid pid, gint status, gpointer data) {
  (void)status;
  ModuloEspacios* m = data;
  m->watch_hijo = 0;
  if (m->pid_hijo == pid)
    m->pid_hijo = 0;
  g_spawn_close_pid(pid);
  cerrar_canal(m);
  programar_reinicio(m);
}

static gboolean iniciar_flujo(ModuloEspacios* m) {
  if (m->destruido || !m->ruta_espacios || !g_file_test(m->ruta_espacios, G_FILE_TEST_IS_EXECUTABLE)) {
    programar_reinicio(m);
    return FALSE;
  }
  gchar* argv[] = {m->ruta_espacios, "--waybar-stream", NULL};
  gint salida = -1;
  GError* error = NULL;
  gboolean ok = g_spawn_async_with_pipes(NULL, argv, NULL,
                                         G_SPAWN_SEARCH_PATH | G_SPAWN_DO_NOT_REAP_CHILD,
                                         NULL, NULL, &m->pid_hijo, NULL, &salida, NULL, &error);
  if (!ok) {
    if (error)
      g_error_free(error);
    m->pid_hijo = 0;
    programar_reinicio(m);
    return FALSE;
  }
  g_unix_set_fd_nonblocking(salida, TRUE, NULL);
  m->canal = g_io_channel_unix_new(salida);
  g_io_channel_set_encoding(m->canal, NULL, NULL);
  g_io_channel_set_buffered(m->canal, FALSE);
  m->fuente_io = g_io_add_watch(m->canal, G_IO_IN | G_IO_HUP | G_IO_ERR, leer_flujo, m);
  m->watch_hijo = g_child_watch_add(m->pid_hijo, al_terminar_hijo, m);
  return TRUE;
}

static gboolean reintento_flujo(gpointer data) {
  ModuloEspacios* m = data;
  m->reintento_id = 0;
  if (!m->destruido)
    iniciar_flujo(m);
  return G_SOURCE_REMOVE;
}

void* wbcffi_init(const wbcffi_init_info* init_info, const wbcffi_config_entry* config_entries,
                  size_t config_entries_len) {
  (void)config_entries;
  (void)config_entries_len;
  ModuloEspacios* m = g_new0(ModuloEspacios, 1);
  m->modulo = init_info->obj;
  m->botones = g_ptr_array_new();
  m->pendientes = g_ptr_array_new();
  m->acumulado = g_string_new("");
  const char* home = g_get_home_dir();
  m->ruta_espacios = g_build_filename(home, ".local", "bin", "hypr-espacios", NULL);
  m->ruta_previa = g_build_filename(home, ".local", "bin", "hypr-vista-previa", NULL);

  GtkContainer* root = init_info->get_root_widget(init_info->obj);
  gboolean lateral = FALSE;
  int grosor_vertical = 68;
  leer_estado_barra(&lateral, &grosor_vertical);
  m->lateral = lateral;
  m->max_chars = lateral ? MAX(5, (grosor_vertical - 24) / 6) : 0;
  m->caja = gtk_box_new(lateral ? GTK_ORIENTATION_VERTICAL : GTK_ORIENTATION_HORIZONTAL, 0);
  gtk_widget_set_name(m->caja, "workspaces");
  gtk_widget_set_valign(m->caja, GTK_ALIGN_CENTER);
  gtk_widget_set_halign(m->caja, lateral ? GTK_ALIGN_CENTER : GTK_ALIGN_START);
  gtk_container_add(root, m->caja);
  gtk_widget_show_all(m->caja);

  ejecutar_script(m, m->ruta_previa, "asegurar", 0);
  iniciar_flujo(m);
  return m;
}

void wbcffi_deinit(void* instance) {
  ModuloEspacios* m = instance;
  if (!m)
    return;
  m->destruido = TRUE;
  if (m->reintento_id) {
    g_source_remove(m->reintento_id);
    m->reintento_id = 0;
  }
  if (m->watch_hijo) {
    g_source_remove(m->watch_hijo);
    m->watch_hijo = 0;
  }
  cerrar_canal(m);
  if (m->pid_hijo > 0) {
    kill(m->pid_hijo, SIGTERM);
    g_spawn_close_pid(m->pid_hijo);
    m->pid_hijo = 0;
  }
  if (m->caja && GTK_IS_WIDGET(m->caja))
    gtk_widget_destroy(m->caja);
  for (guint i = 0; i < m->botones->len; i++)
    liberar_boton(g_ptr_array_index(m->botones, i));
  g_ptr_array_free(m->botones, TRUE);
  for (guint i = 0; i < m->pendientes->len; i++)
    liberar_dato(g_ptr_array_index(m->pendientes, i));
  g_ptr_array_free(m->pendientes, TRUE);
  g_string_free(m->acumulado, TRUE);
  g_free(m->ruta_espacios);
  g_free(m->ruta_previa);
  g_free(m);
}

void wbcffi_update(void* instance) { (void)instance; }
void wbcffi_refresh(void* instance, int signal) { (void)instance; (void)signal; }
void wbcffi_doaction(void* instance, const char* action_name) { (void)instance; (void)action_name; }
