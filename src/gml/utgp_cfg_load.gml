ini_open("utgp.ini");
global.utgp_style = ini_read_real("utgp", "style", global.utgp_style);
global.utgp_rumble_on = ini_read_real("utgp", "rumble", global.utgp_rumble_on);
global.utgp_rumble_power = ini_read_real("utgp", "power", global.utgp_rumble_power);
if (global.utgp_style < 0) global.utgp_style = 0;
if (global.utgp_style > 6) global.utgp_style = 6;
if (global.utgp_rumble_on != 0) global.utgp_rumble_on = 1;
if (global.utgp_rumble_power < 0) global.utgp_rumble_power = 0;
if (global.utgp_rumble_power > 100) global.utgp_rumble_power = 100;
for (var i = 0; i <= 6; i += 1)
{
    var dv = global.utgp_bind[i];
    var bv = ini_read_real("utgp", "bind" + string(i), dv);
    if (bv >= 32769 && bv <= 32784)
    {
        global.utgp_bind[i] = bv;
    }
}
ini_close();
