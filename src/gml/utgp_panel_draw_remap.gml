draw_set_color(make_color_rgb(18, 22, 34));
draw_rectangle(40, 28, 600, 452, false);
draw_set_color(c_white);
draw_rectangle(40, 28, 600, 452, true);
draw_set_color(c_white);
utgp_text_center(320, 54, utgp_t("remap_title"), 2, 2);
draw_set_color(make_color_rgb(70, 78, 100));
draw_line(70, 84, 570, 84);
var y0 = 108;
var pstyle = utgp_panel_icon_style();
for (var r = 0; r < 9; r += 1)
{
    var ry = y0 + r * 27;
    var sel = (global.utgp_psel == r);
    if (sel)
    {
        draw_set_color(make_color_rgb(54, 64, 98));
        draw_rectangle(62, ry - 12, 578, ry + 12, false);
        draw_set_color(make_color_rgb(255, 220, 80));
        draw_rectangle(68, ry - 4, 74, ry + 4, false);
    }
    if (sel) draw_set_color(make_color_rgb(255, 220, 80));
    else draw_set_color(c_white);
    var label = "";
    if (r <= 6)
    {
        label = utgp_t("act_" + string(r));
    }
    else if (r == 7)
    {
        label = utgp_t("remap_reset");
    }
    else
    {
        label = utgp_t("cfg_back");
    }
    utgp_text_left(88, ry, label);
    if (r <= 6)
    {
        var btn = global.utgp_bind[r];
        var ix = utgp_btn_index(btn);
        var spr = utgp_icon_sprite(pstyle, ix);
        if (spr >= 0)
        {
            draw_sprite_ext(spr, 0, 516, ry - 7, 1, 1, 0, c_white, 1);
            draw_set_color(make_color_rgb(170, 176, 196));
            utgp_text_left(540, ry, utgp_button_text_label(pstyle, ix));
        }
        else
        {
            utgp_text_right(562, ry, utgp_button_text_label(pstyle, ix));
        }
    }
}
if (global.utgp_msg != "")
{
    draw_set_color(make_color_rgb(255, 220, 80));
    utgp_text_center(320, 370, global.utgp_msg, 1, 1);
}
draw_set_color(make_color_rgb(150, 155, 170));
utgp_text_center(320, 426, utgp_t("hint_remap"), 1, 1);
