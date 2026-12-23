var key = "utgp_" + string(argument0) + "_";
var s = "";
if (variable_global_exists("language"))
{
    s = scr_gettext(key + string(global.language));
}
if (s == "")
{
    s = scr_gettext(key + "cn");
}
return s;
