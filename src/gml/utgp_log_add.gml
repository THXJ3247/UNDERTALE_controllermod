if (!variable_global_exists("utgp_logstr"))
{
    global.utgp_logstr = "";
}
global.utgp_logstr += string(argument0) + chr(13) + chr(10);
if (string_length(global.utgp_logstr) > 14000)
{
    global.utgp_logstr = string_copy(global.utgp_logstr, 1, 7000);
}
