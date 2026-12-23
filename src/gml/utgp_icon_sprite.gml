var st = argument0;
var ix = argument1;
if (st < 1 || st > 5) return -1;
if (ix < 0 || ix > 15) return -1;
if (global.utgp_style_built[st] != 1)
{
    utgp_build_style(st);
}
var spr = global.utgp_iconspr[st * 16 + ix];
if (spr >= 0) return spr;
return -1;
