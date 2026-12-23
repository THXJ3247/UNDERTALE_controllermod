draw_set_color(make_color_rgb(18, 22, 34));
draw_rectangle(40, 28, 600, 452, false);
draw_set_color(c_white);
draw_rectangle(40, 28, 600, 452, true);
draw_set_color(c_white);
utgp_text_center(320, 54, utgp_t("cfg_title"), 2, 2);
draw_set_color(make_color_rgb(70, 78, 100));
draw_line(70, 84, 570, 84);
var y0 = 112;
for (var r = 0; r < 6; r += 1)
{
    var ry = y0 + r * 34;
    var sel = (global.utgp_psel == r);
    if (sel)
    {
        draw_set_color(make_color_rgb(54, 64, 98));
        draw_rectangle(62, ry - 14, 578, ry + 14, false);
        draw_set_color(make_color_rgb(255, 220, 80));
        draw_rectangle(68, ry - 4, 74, ry + 4, false);
    }
    if (sel) draw_set_color(make_color_rgb(255, 220, 80));
    else draw_set_color(c_white);
    var label = "";
    var value = "";
    if (r == 0)
    {
        label = utgp_t("cfg_style");
        value = utgp_style_name(global.utgp_style);
    }
    else if (r == 1)
    {
        label = utgp_t("cfg_rumble");
        if (global.utgp_rumble_on == 1) value = utgp_t("on");
        else value = utgp_t("off");
    }
    else if (r == 2)
    {
        label = utgp_t("cfg_power");
        value = string(global.utgp_rumble_power) + "%";
    }
    else if (r == 3)
    {
        label = utgp_t("cfg_remap");
        value = ">";
    }
    else if (r == 4)
    {
        label = utgp_t("cfg_reset");
    }
    else
    {
        label = utgp_t("cfg_back");
    }
    utgp_text_left(88, ry, label);
    if (value != "")
    {
        if (r <= 2 && sel) value = "< " + value + " >";
        if (r <= 2 && sel) draw_set_color(make_color_rgb(255, 220, 80));
        else draw_set_color(make_color_rgb(220, 225, 235));
        utgp_text_right(562, ry, value);
    }
}
if (global.utgp_msg != "")
{
    draw_set_color(make_color_rgb(255, 220, 80));
    utgp_text_center(320, 326, global.utgp_msg, 1, 1);
}
if (global.utgp_dev >= 0)
{
    draw_set_color(make_color_rgb(160, 210, 170));
    utgp_text_center(320, 362, utgp_t("device") + global.utgp_dev_desc, 1, 1);
}
else
{
    draw_set_color(make_color_rgb(220, 130, 130));
    utgp_text_center(320, 362, utgp_t("nodev"), 1, 1);
}
draw_set_color(make_color_rgb(150, 155, 170));
utgp_text_center(320, 426, utgp_t("hint_main"), 1, 1);
