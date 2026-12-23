if (!variable_global_exists("utgp_ready")) return;
if (global.utgp_ready != 1) return;
var st = utgp_icon_style_wanted();
if (st > 0 && global.utgp_style_built[st] != 1)
{
    utgp_build_style(st);
}
