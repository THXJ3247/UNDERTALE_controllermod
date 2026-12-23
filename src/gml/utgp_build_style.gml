var st = argument0;
if (st < 1 || st > 5) return 0;
if (global.utgp_style_built[st] == 1)
{
    if (global.utgp_iconspr[st * 16] >= 0) return 1;
    return 0;
}
global.utgp_style_built[st] = 1;
for (var i = 0; i < 16; i += 1)
{
    global.utgp_iconspr[st * 16 + i] = -1;
}
var surf = surface_create(14 * 16, 14);
if (surf < 0) return 0;
surface_set_target(surf);
draw_clear_alpha(c_black, 0);
draw_enable_alphablend(1);
draw_set_alpha(1);
for (var idx = 0; idx < 16; idx += 1)
{
    var mat = utgp_icon_matrix(st, idx);
    var matlen = string_length(mat);
    var row = 0;
    var col = 0;
    var base = idx * 14;
    for (var p = 1; p <= matlen; p += 1)
    {
        var ch = string_char_at(mat, p);
        if (ch == "|")
        {
            row += 1;
            col = 0;
        }
        else
        {
            if (ch != ".")
            {
                var ci = utgp_char_pal_idx(ch);
                if (ci >= 0)
                {
                    draw_set_color(utgp_pal_color(st, ci));
                    draw_rectangle(base + col, row, base + col + 1, row + 1, false);
                }
            }
            col += 1;
        }
    }
}
surface_reset_target();
for (var idx = 0; idx < 16; idx += 1)
{
    var spr = sprite_create_from_surface(surf, idx * 14, 0, 14, 14, false, false, 0, 0);
    if (spr >= 0)
    {
        global.utgp_iconspr[st * 16 + idx] = spr;
    }
}
surface_free(surf);
if (global.utgp_iconspr[st * 16] >= 0)
{
    utgp_log_add("icons built style=" + string(st));
    utgp_log_flush();
    return 1;
}
return 0;
