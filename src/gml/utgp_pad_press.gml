if (!variable_global_exists("utgp_act_press")) return 0;
if (!variable_global_exists("utgp_panel")) return 0;
if (global.utgp_panel == 1) return 0;
var a = argument0;
if (a < 0 || a > 6) return 0;
return global.utgp_act_press[a];
