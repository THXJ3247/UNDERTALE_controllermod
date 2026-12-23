utgp_prepare_icons();
if (variable_global_exists("utgp_ready") && global.utgp_ready == 1)
{
    var st = utgp_icon_style_ready();
    if (st > 0)
    {
        var spr = utgp_icon_sprite(st, utgp_btn_index(global.utgp_bind[0]));
        if (spr >= 0)
        {
            draw_sprite_ext(spr, 0, x - 21, y - 21, 3, 3, 0, c_white, 1);
            exit;
        }
    }
}
draw_sprite(spr_pressz_z, 0, x, y);
