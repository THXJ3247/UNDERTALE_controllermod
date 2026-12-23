scr_setfont(fnt_maintext);
draw_set_alpha(1);
draw_set_color(c_black);
draw_rectangle(0, 0, 640, 480, false);
draw_set_alpha(0.88);
draw_set_color(make_color_rgb(8, 10, 16));
draw_rectangle(0, 0, 640, 480, false);
draw_set_alpha(1);
if (global.utgp_pview == 0)
{
    utgp_panel_draw_main();
}
else if (global.utgp_pview == 1)
{
    utgp_panel_draw_remap();
}
else
{
    utgp_panel_draw_capture();
}
draw_set_color(c_white);
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
