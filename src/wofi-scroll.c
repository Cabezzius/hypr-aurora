/*
 * wofi-scroll.c — ratón para mover y activar la selección en wofi.
 *
 * Se carga con LD_PRELOAD solo en el proceso de wofi. Intercepta el manejador
 * global de eventos de GDK:
 *  - el movimiento del ratón selecciona el elemento bajo el puntero (y lo
 *    mantiene visible), así el menú reacciona al instante aunque la ventana
 *    acabe de abrirse bajo un cursor quieto;
 *  - la rueda mueve la selección de GtkFlowBox y la desplaza a la vista;
 *  - el clic izquierdo dentro del menú activa el elemento pulsado o, si cae
 *    fuera de un elemento (o la selección se movió con rueda/teclado), el que
 *    esté seleccionado. El buscador conserva su comportamiento normal.
 */

#define _GNU_SOURCE
#include <gtk/gtk.h>
#include <gdk/gdk.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

typedef void (*GdkEventFuncReal)(GdkEvent *event, gpointer data);
typedef void (*GdkEventSetReal)(GdkEventFunc func, gpointer data, GDestroyNotify notify);

static GdkEventFuncReal original_handler = NULL;
static gpointer original_data = NULL;
static GdkEventSetReal real_event_handler_set = NULL;
static gboolean swallow_release = FALSE;
/* TRUE cuando la rueda o el teclado cambiaron la selección y el clic debe
 * respetarla aunque el cursor siga encima de otro elemento. Un movimiento del
 * puntero lo vuelve a FALSE y sincroniza la selección con lo que hay debajo. */
static gboolean seleccion_manual = FALSE;
static gboolean puntero_inicial_revisado = FALSE;
static gboolean puntero_movido = FALSE;
static int intentos_puntero_inicial = 0;
/* GTK Wayland emite dos eventos por giro de rueda: uno discreto y otro suave.
 * Se atiende solo el discreto y se ignora el suave inmediato para avanzar un
 * único elemento por muesca. */
static gint64 ultimo_discreto_us = 0;
static gdouble acumulado_vertical = 0.0;
#define UMBRAL_RUEDA_SUAVE 0.8

static gboolean debug_activo(void) {
    return getenv("WOFI_SCROLL_DEBUG") != NULL;
}

static GtkWidget *buscar_flowbox(GtkWidget *widget) {
    if (!widget) {
        return NULL;
    }
    if (GTK_IS_FLOW_BOX(widget)) {
        return widget;
    }
    if (!GTK_IS_CONTAINER(widget)) {
        return NULL;
    }
    GList *hijos = gtk_container_get_children(GTK_CONTAINER(widget));
    GtkWidget *encontrado = NULL;
    for (GList *l = hijos; l != NULL; l = l->next) {
        encontrado = buscar_flowbox(GTK_WIDGET(l->data));
        if (encontrado) {
            break;
        }
    }
    g_list_free(hijos);
    return encontrado;
}

static GtkWidget *flowbox_desde_evento(GdkEvent *event, GtkWidget **ventana_out) {
    GtkWidget *widget = gtk_get_event_widget(event);
    if (!widget) {
        return NULL;
    }
    GtkWidget *ventana = gtk_widget_get_toplevel(widget);
    if (!ventana || !GTK_IS_WINDOW(ventana)) {
        return NULL;
    }
    GtkWidget *flow = buscar_flowbox(ventana);
    if (!flow || !GTK_IS_FLOW_BOX(flow)) {
        return NULL;
    }
    if (ventana_out) {
        *ventana_out = ventana;
    }
    return flow;
}

static gboolean hijo_visible(GtkWidget *hijo) {
    return hijo && gtk_widget_get_visible(hijo) && gtk_widget_get_child_visible(hijo);
}

static void asegurar_visible(GtkWidget *flow, GtkWidget *hijo) {
    GtkWidget *scroll = NULL;
    for (GtkWidget *p = gtk_widget_get_parent(flow); p != NULL; p = gtk_widget_get_parent(p)) {
        if (GTK_IS_SCROLLED_WINDOW(p)) {
            scroll = p;
            break;
        }
    }
    if (!scroll) {
        return;
    }
    GtkAdjustment *adj = gtk_scrolled_window_get_vadjustment(GTK_SCROLLED_WINDOW(scroll));
    if (!adj) {
        return;
    }
    int x = 0, y = 0;
    if (!gtk_widget_translate_coordinates(hijo, scroll, 0, 0, &x, &y)) {
        return;
    }
    GtkAllocation alloc;
    gtk_widget_get_allocation(hijo, &alloc);
    double arriba = y;
    double abajo = y + alloc.height;
    double valor = gtk_adjustment_get_value(adj);
    double pagina = gtk_adjustment_get_page_size(adj);
    double maximo = gtk_adjustment_get_upper(adj) - pagina;
    if (maximo < 0) {
        maximo = 0;
    }
    if (arriba < valor) {
        valor = arriba;
    } else if (abajo > valor + pagina) {
        valor = abajo - pagina;
    }
    if (valor < 0) {
        valor = 0;
    }
    if (valor > maximo) {
        valor = maximo;
    }
    if (debug_activo()) {
        fprintf(stderr, "[wofi-scroll] visible y=%d h=%d val=%.1f page=%.1f max=%.1f -> %.1f\n",
                y, alloc.height, gtk_adjustment_get_value(adj), pagina,
                gtk_adjustment_get_upper(adj) - pagina, valor);
    }
    gtk_adjustment_set_value(adj, valor);
}

static void seleccionar_hijo(GtkWidget *flow, GtkFlowBoxChild *hijo) {
    gtk_widget_grab_focus(GTK_WIDGET(hijo));
    gtk_flow_box_select_child(GTK_FLOW_BOX(flow), hijo);
    asegurar_visible(flow, GTK_WIDGET(hijo));
}

static GtkFlowBoxChild *hijo_seleccionado(GtkWidget *flow) {
    GList *sel = gtk_flow_box_get_selected_children(GTK_FLOW_BOX(flow));
    GtkFlowBoxChild *hijo = sel ? GTK_FLOW_BOX_CHILD(sel->data) : NULL;
    g_list_free(sel);
    return hijo;
}

static GtkFlowBoxChild *hijo_bajo_puntero(GtkWidget *flow, GdkEvent *event) {
    GtkWidget *widget = gtk_get_event_widget(event);
    if (!widget) {
        return NULL;
    }
    gdouble ex = 0.0, ey = 0.0;
    if (!gdk_event_get_coords(event, &ex, &ey)) {
        return NULL;
    }
    int fx = 0, fy = 0;
    if (!gtk_widget_translate_coordinates(widget, flow, (int)ex, (int)ey, &fx, &fy)) {
        return NULL;
    }
    GtkFlowBoxChild *pos = gtk_flow_box_get_child_at_pos(GTK_FLOW_BOX(flow), fx, fy);
    if (!pos || !hijo_visible(GTK_WIDGET(pos))) {
        return NULL;
    }
    return pos;
}

static void sincronizar_puntero(GtkWidget *flow, GdkEvent *event) {
    GtkFlowBoxChild *pos = hijo_bajo_puntero(flow, event);
    if (!pos) {
        return;
    }
    puntero_movido = TRUE;
    if (hijo_seleccionado(flow) != pos) {
        if (debug_activo()) {
            fprintf(stderr, "[wofi-scroll] puntero selecciona indice=%d\n",
                    gtk_flow_box_child_get_index(pos));
        }
        gtk_flow_box_select_child(GTK_FLOW_BOX(flow), pos);
    }
    seleccion_manual = FALSE;
}

/* Al abrirse un menú bajo un cursor quieto Wayland no manda ningún evento de
 * puntero y GDK tampoco conoce su posición. El lanzador escribe en un fichero
 * temporal la posición del cursor relativa a la ventana (la obtiene de
 * Hyprland); en cuanto la ventana está colocada la traducimos a coordenadas de
 * la lista y seleccionamos la fila que hay debajo, para que el resaltado y el
 * primer clic coincidan desde el principio. Si el usuario mueve el ratón antes,
 * su movimiento manda y no se toca la selección. */
static gboolean revisar_puntero_inicial(gpointer data) {
    (void)data;
    if (puntero_inicial_revisado) {
        return G_SOURCE_REMOVE;
    }
    if (puntero_movido) {
        puntero_inicial_revisado = TRUE;
        return G_SOURCE_REMOVE;
    }
    const char *ruta = getenv("HYPRLAUNCHER_PUNTERO");
    if (!ruta || !*ruta) {
        puntero_inicial_revisado = TRUE;
        return G_SOURCE_REMOVE;
    }
    if (intentos_puntero_inicial++ >= 80) {
        puntero_inicial_revisado = TRUE;
        return G_SOURCE_REMOVE;
    }
    GtkWidget *flow = NULL;
    GtkWidget *toplevel = NULL;
    GList *tops = gtk_window_list_toplevels();
    for (GList *l = tops; l != NULL && !flow; l = l->next) {
        GtkWidget *w = GTK_WIDGET(l->data);
        if (!GTK_IS_WIDGET(w) || !gtk_widget_get_mapped(w)) {
            continue;
        }
        GtkWidget *encontrado = buscar_flowbox(w);
        if (encontrado && GTK_IS_FLOW_BOX(encontrado)) {
            GtkAllocation alloc;
            gtk_widget_get_allocation(encontrado, &alloc);
            if (alloc.width > 1 && alloc.height > 1) {
                flow = encontrado;
                toplevel = w;
            }
        }
    }
    g_list_free(tops);
    if (!flow) {
        return G_SOURCE_CONTINUE;
    }
    FILE *archivo = fopen(ruta, "r");
    if (!archivo) {
        return G_SOURCE_CONTINUE;
    }
    int lx = 0, ly = 0;
    int leidos = fscanf(archivo, "%d %d", &lx, &ly);
    fclose(archivo);
    unlink(ruta);
    puntero_inicial_revisado = TRUE;
    if (leidos != 2 || puntero_movido) {
        return G_SOURCE_REMOVE;
    }
    int fx = 0, fy = 0;
    if (!gtk_widget_translate_coordinates(toplevel, flow, lx, ly, &fx, &fy)) {
        return G_SOURCE_REMOVE;
    }
    GtkFlowBoxChild *pos = gtk_flow_box_get_child_at_pos(GTK_FLOW_BOX(flow), fx, fy);
    if (pos && !hijo_visible(GTK_WIDGET(pos))) {
        pos = NULL;
    }
    if (debug_activo()) {
        fprintf(stderr, "[wofi-scroll] inicial local=%d,%d flujo=%d,%d hijo=%d\n",
                lx, ly, fx, fy, pos ? gtk_flow_box_child_get_index(pos) : -1);
    }
    if (pos && hijo_seleccionado(flow) != pos) {
        gtk_flow_box_select_child(GTK_FLOW_BOX(flow), pos);
    }
    if (pos) {
        seleccion_manual = FALSE;
    }
    return G_SOURCE_REMOVE;
}

static gboolean manejar_rueda(GdkEvent *event) {
    GtkWidget *flow = flowbox_desde_evento(event, NULL);
    if (!flow) {
        return FALSE;
    }
    int paso = 0;
    gdouble dx = 0.0, dy = 0.0;
    gint64 ahora = g_get_monotonic_time();
    if (gdk_event_get_scroll_deltas(event, &dx, &dy)) {
        if (ultimo_discreto_us != 0 && ahora - ultimo_discreto_us < 40000) {
            /* Duplicado suave del mismo giro ya atendido como discreto. */
            acumulado_vertical = 0.0;
            return TRUE;
        }
        gdouble principal = fabs(dy) >= fabs(dx) ? dy : dx;
        if (fabs(principal) < 0.0001) {
            return TRUE; /* evento de parada del eje */
        }
        acumulado_vertical += principal;
        if (fabs(acumulado_vertical) < UMBRAL_RUEDA_SUAVE) {
            return TRUE;
        }
        paso = acumulado_vertical > 0 ? 1 : -1;
        acumulado_vertical = 0.0;
    } else {
        GdkScrollDirection dir;
        if (gdk_event_get_scroll_direction(event, &dir)) {
            if (dir == GDK_SCROLL_DOWN || dir == GDK_SCROLL_RIGHT) {
                paso = 1;
            } else if (dir == GDK_SCROLL_UP || dir == GDK_SCROLL_LEFT) {
                paso = -1;
            }
        }
        if (paso != 0) {
            ultimo_discreto_us = ahora;
            acumulado_vertical = 0.0;
        }
    }
    if (paso == 0) {
        return FALSE;
    }
    GtkFlowBoxChild *actual = hijo_seleccionado(flow);
    int indice = actual ? gtk_flow_box_child_get_index(actual) : (paso > 0 ? -1 : 0);
    if (debug_activo()) {
        fprintf(stderr, "[wofi-scroll] rueda paso=%d indice=%d\n", paso, indice);
    }
    for (int intentos = 0; intentos < 10000; intentos++) {
        indice += paso;
        if (indice < 0) {
            break;
        }
        GtkFlowBoxChild *candidato = gtk_flow_box_get_child_at_index(GTK_FLOW_BOX(flow), indice);
        if (!candidato) {
            break;
        }
        if (!hijo_visible(GTK_WIDGET(candidato))) {
            continue;
        }
        seleccionar_hijo(flow, candidato);
        seleccion_manual = TRUE;
        return TRUE;
    }
    return TRUE;
}

static gboolean descendiente_de(GtkWidget *widget, gboolean (*pred)(GtkWidget *)) {
    for (GtkWidget *p = widget; p != NULL; p = gtk_widget_get_parent(p)) {
        if (pred(p)) {
            return TRUE;
        }
    }
    return FALSE;
}

static gboolean es_entry(GtkWidget *w) {
    return GTK_IS_ENTRY(w);
}

static gboolean manejar_clic(GdkEvent *event) {
    if (event->button.button != 1) {
        return FALSE;
    }
    GtkWidget *widget = gtk_get_event_widget(event);
    if (!widget) {
        return FALSE;
    }
    GtkWidget *ventana = NULL;
    GtkWidget *flow = flowbox_desde_evento(event, &ventana);
    if (!flow) {
        return FALSE;
    }
    if (debug_activo()) {
        fprintf(stderr, "[wofi-scroll] clic widget=%s nombre=%s x=%.0f y=%.0f entry=%d\n",
                G_OBJECT_TYPE_NAME(widget), gtk_widget_get_name(widget),
                event->button.x, event->button.y, descendiente_de(widget, es_entry));
    }
    /* El buscador y sus iconos conservan su comportamiento normal. */
    if (descendiente_de(widget, es_entry)) {
        return FALSE;
    }
    /* Si el usuario movió la rueda o el teclado, el clic respeta esa
     * selección aunque el cursor esté encima de otra fila. En cambio, al
     * abrirse un menú bajo un cursor quieto, el primer clic elige la fila
     * que está debajo del puntero. */
    GtkFlowBoxChild *hijo = NULL;
    if (!seleccion_manual) {
        hijo = hijo_bajo_puntero(flow, event);
        if (hijo) {
            seleccionar_hijo(flow, hijo);
        }
    }
    if (!hijo) {
        hijo = hijo_seleccionado(flow);
    }
    if (!hijo) {
        return FALSE;
    }
    if (debug_activo()) {
        fprintf(stderr, "[wofi-scroll] clic activa hijo indice=%d\n",
                gtk_flow_box_child_get_index(hijo));
    }
    seleccionar_hijo(flow, hijo);
    seleccion_manual = FALSE;
    swallow_release = TRUE;
    g_signal_emit_by_name(flow, "child-activated", hijo, NULL);
    return TRUE;
}

static gboolean tecla_de_navegacion(guint keyval) {
    switch (keyval) {
        case GDK_KEY_Up:
        case GDK_KEY_Down:
        case GDK_KEY_KP_Up:
        case GDK_KEY_KP_Down:
        case GDK_KEY_Page_Up:
        case GDK_KEY_Page_Down:
        case GDK_KEY_KP_Page_Up:
        case GDK_KEY_KP_Page_Down:
        case GDK_KEY_Home:
        case GDK_KEY_KP_Home:
        case GDK_KEY_End:
        case GDK_KEY_KP_End:
        case GDK_KEY_Tab:
        case GDK_KEY_ISO_Left_Tab:
            return TRUE;
        default:
            return FALSE;
    }
}

static void manejador_eventos(GdkEvent *event, gpointer data) {
    (void)data;
    if (event) {
        if (event->type == GDK_SCROLL) {
            if (manejar_rueda(event)) {
                return;
            }
        } else if (event->type == GDK_BUTTON_PRESS) {
            if (manejar_clic(event)) {
                return;
            }
        } else if (event->type == GDK_BUTTON_RELEASE && swallow_release) {
            swallow_release = FALSE;
            return;
        } else if (event->type == GDK_MOTION_NOTIFY || event->type == GDK_ENTER_NOTIFY) {
            GtkWidget *flow = flowbox_desde_evento(event, NULL);
            if (flow) {
                sincronizar_puntero(flow, event);
            }
        } else if (event->type == GDK_KEY_PRESS) {
            if (tecla_de_navegacion(event->key.keyval)) {
                seleccion_manual = TRUE;
            }
        }
    }
    if (original_handler) {
        original_handler(event, original_data);
    }
}

void gdk_event_handler_set(GdkEventFunc func, gpointer data, GDestroyNotify notify) {
    if (!real_event_handler_set) {
        real_event_handler_set = (GdkEventSetReal)dlsym(RTLD_NEXT, "gdk_event_handler_set");
        g_timeout_add(30, revisar_puntero_inicial, NULL);
    }
    original_handler = func;
    original_data = data;
    (void)notify;
    if (real_event_handler_set) {
        real_event_handler_set(manejador_eventos, NULL, NULL);
    }
}
