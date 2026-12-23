ini_open("utgp.ini");
ini_write_real("utgp", "style", global.utgp_style);
ini_write_real("utgp", "rumble", global.utgp_rumble_on);
ini_write_real("utgp", "power", global.utgp_rumble_power);
for (var i = 0; i <= 6; i += 1)
{
    ini_write_real("utgp", "bind" + string(i), global.utgp_bind[i]);
}
ini_close();
utgp_log_add("cfg saved: style=" + string(global.utgp_style) + " rumble=" + string(global.utgp_rumble_on) + " power=" + string(global.utgp_rumble_power) + " b=" + string(global.utgp_bind[0]) + "," + string(global.utgp_bind[1]) + "," + string(global.utgp_bind[2]) + "," + string(global.utgp_bind[3]) + "," + string(global.utgp_bind[4]) + "," + string(global.utgp_bind[5]) + "," + string(global.utgp_bind[6]));
utgp_log_flush();
