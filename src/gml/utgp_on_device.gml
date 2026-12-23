var desc = "";
desc = gamepad_get_description(global.utgp_dev);
global.utgp_dev_desc = desc;
global.utgp_use_pad = 1;
var d = string_lower(desc);
global.utgp_auto_style = 1;
if (string_pos("xbox", d) > 0)
{
    global.utgp_auto_style = 1;
}
else if (string_pos("nintendo", d) > 0 || string_pos("switch", d) > 0)
{
    global.utgp_auto_style = 3;
}
else if (string_pos("playstation", d) > 0 || string_pos("dualshock", d) > 0 || string_pos("dualsense", d) > 0 || string_pos("wireless controller", d) > 0 || string_pos("ps4", d) > 0 || string_pos("ps5", d) > 0)
{
    global.utgp_auto_style = 2;
}
utgp_log_add("device connected: idx=" + string(global.utgp_dev) + " desc=[" + desc + "] auto_style=" + string(global.utgp_auto_style) + " devcount=" + string(gamepad_get_device_count()));
utgp_log_flush();
