draw_set_color(make_color_rgb(18, 22, 34));
draw_rectangle(70, 120, 570, 376, false);
draw_set_color(c_white);
draw_rectangle(70, 120, 570, 376, true);
draw_set_color(make_color_rgb(255, 220, 80));
utgp_text_center(320, 174, utgp_t("act_" + string(global.utgp_capture_act)), 2, 2);
draw_set_color(c_white);
utgp_text_center(320, 236, utgp_t("capture_prompt"), 1, 1);
var pstyle = utgp_panel_icon_style();
var btn = global.utgp_bind[global.utgp_capture_act];
var spr = utgp_icon_sprite(pstyle, utgp_btn_index(btn));
if (spr >= 0)
{
    draw_sprite_ext(spr, 0, 313, 268, 2, 2, 0, c_white, 1);
}
draw_set_color(make_color_rgb(150, 155, 170));
utgp_text_center(320, 330, utgp_t("capture_cancel"), 1, 1);
