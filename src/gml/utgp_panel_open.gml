utgp_init();
global.utgp_panel = 1;
global.utgp_pview = 0;
global.utgp_psel = 0;
global.utgp_rep_t = 0;
global.utgp_msg = "";
global.utgp_msg_end = 0;
// Ignore input for the first couple of steps: the press that opened the panel
// (pad A and/or its injected virtual key) can still be pending as a fresh
// keyboard_check_pressed() edge on the next frame and would otherwise toggle
// the first row (icon style) immediately.
global.utgp_panel_grace = 3;
utgp_release_inject();
utgp_log_add("panel opened");
utgp_log_flush();
