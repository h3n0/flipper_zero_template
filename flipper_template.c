#include <furi.h>
#include <gui/gui.h>
#include <gui/view_port.h>
#include <input/input.h>

typedef struct {
    FuriMessageQueue* input_queue;
    bool running;
} FlipperTemplateApp;

static void flipper_template_draw_callback(Canvas* canvas, void* context) {
    UNUSED(context);

    canvas_clear(canvas);
    canvas_set_font(canvas, FontPrimary);
    canvas_draw_str(canvas, 8, 16, "Flipper Template");

    canvas_set_font(canvas, FontSecondary);
    canvas_draw_str(canvas, 8, 32, "Starter scaffold is running.");
    canvas_draw_str(canvas, 8, 44, "Press Back to exit.");
}

static void flipper_template_input_callback(InputEvent* input_event, void* context) {
    FlipperTemplateApp* app = context;
    furi_message_queue_put(app->input_queue, input_event, FuriWaitForever);
}

int32_t flipper_template_app(void* p) {
    UNUSED(p);

    FlipperTemplateApp* app = malloc(sizeof(FlipperTemplateApp));
    app->input_queue = furi_message_queue_alloc(8, sizeof(InputEvent));
    app->running = true;

    ViewPort* view_port = view_port_alloc();
    view_port_draw_callback_set(view_port, flipper_template_draw_callback, app);
    view_port_input_callback_set(view_port, flipper_template_input_callback, app);

    Gui* gui = furi_record_open(RECORD_GUI);
    gui_add_view_port(gui, view_port, GuiLayerFullscreen);

    while(app->running) {
        InputEvent input_event;

        if(furi_message_queue_get(app->input_queue, &input_event, FuriWaitForever) != FuriStatusOk) {
            continue;
        }

        if(input_event.type == InputTypePress && input_event.key == InputKeyBack) {
            app->running = false;
        }
    }

    gui_remove_view_port(gui, view_port);
    view_port_free(view_port);
    furi_record_close(RECORD_GUI);

    furi_message_queue_free(app->input_queue);
    free(app);

    return 0;
}