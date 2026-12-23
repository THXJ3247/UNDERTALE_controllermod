if (!variable_global_exists("utgp_act_held")) return 0;
if (!variable_global_exists("utgp_act_prev")) return 0;
if (!variable_global_exists("utgp_panel")) return 0;
if (global.utgp_panel == 1) return 0;
var a = argument0;
if (a < 0 || a > 6) return 0;
if (global.utgp_act_prev[a] == 1 && global.utgp_act_held[a] == 0) return 1;
return 0;
