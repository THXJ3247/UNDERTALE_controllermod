utgp_prepare_icons();
if (!variable_global_exists("utgp_panel")) return;
if (global.utgp_panel != 1) return;

// The settings room is 320x240 with a 2x view to 640x480, so draw the
// 640x480 panel into a surface first and then scale it down to room space.
if (!variable_global_exists("utgp_psurf")) global.utgp_psurf = -1;
if (global.utgp_psurf < 0 || !surface_exists(global.utgp_psurf))
{
    global.utgp_psurf = surface_create(640, 480);
}
surface_set_target(global.utgp_psurf);
draw_clear_alpha(c_black, 0);
utgp_panel_draw();
surface_reset_target();
draw_surface_ext(global.utgp_psurf, 0, 0, 0.5, 0.5, 0, c_white, 1);
