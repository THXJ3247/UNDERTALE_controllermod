var st = utgp_icon_style_wanted();
if (st <= 0) return 0;
if (global.utgp_style_built[st] == 1 && global.utgp_iconspr[st * 16] >= 0) return st;
return 0;
