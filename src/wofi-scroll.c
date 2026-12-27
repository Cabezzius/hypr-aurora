/*
 * wofi-scroll.c — rueda del ratón para mover la selección en wofi y clic
 * para activar la selección actual aunque no se pulse encima del elemento.
 *
 * Se carga con LD_PRELOAD solo en el proceso de wofi. Intercepta el manejador
 * global de eventos de GDK: los eventos de rueda mueven la selección de
 * GtkFlowBox (y la desplazan a la vista) y los clics izquierdos dentro de la
 * ventana activan el elemento pulsado o, si el clic cae fuera de un elemento,
 * el que esté seleccionado. El resto de eventos pasan intactos a GTK.
 */

#define _GNU_SOURCE
#include <gtk/gtk.h>
#include <gdk/gdk.h>
#include <dlfcn.h>
#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef void (*GdkEventFuncReal)(GdkEvent *event, gpointer data);
typedef void (*GdkEventSetReal)(GdkEventFunc func, gpointer data, GDestroyNotify notify);

static GdkEventFuncReal original_handler = NULL;
static gpointer original_data = NULL;
static GdkEventSetReal real_event_handler_set = NULL;
static gboolean swallow_release = FALSE;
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
    /* El campo de búsqueda y sus iconos conservan su comportamiento normal. */
    if (descendiente_de(widget, es_entry)) {
        return FALSE;
    }
    GtkFlowBoxChild *hijo = NULL;
    int fx = 0, fy = 0;
    if (gtk_widget_translate_coordinates(widget, flow,
                                         (int)event->button.x, (int)event->button.y,
                                         &fx, &fy)) {
        GtkFlowBoxChild *pos = gtk_flow_box_get_child_at_pos(GTK_FLOW_BOX(flow), fx, fy);
        if (pos && hijo_visible(GTK_WIDGET(pos))) {
            hijo = pos;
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
    swallow_release = TRUE;
    g_signal_emit_by_name(flow, "child-activated", hijo, NULL);
    return TRUE;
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
        }
    }
    if (original_handler) {
        original_handler(event, original_data);
    }
}

void gdk_event_handler_set(GdkEventFunc func, gpointer data, GDestroyNotify notify) {
    if (!real_event_handler_set) {
        real_event_handler_set = (GdkEventSetReal)dlsym(RTLD_NEXT, "gdk_event_handler_set");
    }
    original_handler = func;
    original_data = data;
    (void)notify;
    if (real_event_handler_set) {
        real_event_handler_set(manejador_eventos, NULL, NULL);
    }
}
