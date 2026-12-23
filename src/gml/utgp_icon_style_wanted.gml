if (global.utgp_style == 6) return 0;
if (global.utgp_style >= 1 && global.utgp_style <= 5) return global.utgp_style;
if (global.utgp_use_pad == 1 && global.utgp_dev >= 0) return global.utgp_auto_style;
return 0;
