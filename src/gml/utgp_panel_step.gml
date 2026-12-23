if (!variable_global_exists("utgp_panel_grace")) global.utgp_panel_grace = 0;
if (global.utgp_panel_grace > 0)
{
    global.utgp_panel_grace -= 1;
    return;
}
if (global.utgp_msg != "" && current_time > global.utgp_msg_end)
{
    global.utgp_msg = "";
}
if (global.utgp_pview == 2)
{
    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("X")))
    {
        global.utgp_pview = 1;
        return;
    }
    for (var i = 0; i < 16; i += 1)
    {
        if (global.utgp_raw_press[i] == 1)
        {
            var btn = 32769 + i;
            var act = global.utgp_capture_act;
            var old = global.utgp_bind[act];
            if (btn != old)
            {
                for (var j = 0; j <= 6; j += 1)
                {
                    if (j != act && global.utgp_bind[j] == btn)
                    {
                        global.utgp_bind[j] = old;
                    }
                }
                global.utgp_bind[act] = btn;
                utgp_cfg_save();
            }
            global.utgp_pview = 1;
            global.utgp_psel = act;
            break;
        }
    }
    return;
}
var up_press = global.utgp_act_press[3] || keyboard_check_pressed(vk_up);
var dn_press = global.utgp_act_press[4] || keyboard_check_pressed(vk_down);
var lf_press = global.utgp_act_press[5] || keyboard_check_pressed(vk_left);
var rt_press = global.utgp_act_press[6] || keyboard_check_pressed(vk_right);
var ok_press = global.utgp_act_press[0] || keyboard_check_pressed(ord("Z")) || keyboard_check_pressed(vk_enter);
var cc_press = global.utgp_act_press[1] || keyboard_check_pressed(ord("X")) || keyboard_check_pressed(vk_escape);
var up_held = global.utgp_act_held[3] || keyboard_check(vk_up);
var dn_held = global.utgp_act_held[4] || keyboard_check(vk_down);
if (up_held || dn_held)
{
    global.utgp_rep_t += 1;
}
else
{
    global.utgp_rep_t = 0;
}
if (global.utgp_rep_t >= 16 && ((global.utgp_rep_t - 16) mod 5 == 0))
{
    if (up_held) up_press = 1;
    if (dn_held) dn_press = 1;
}
if (global.utgp_pview == 0)
{
    var rows = 6;
    if (up_press)
    {
        global.utgp_psel -= 1;
        if (global.utgp_psel < 0) global.utgp_psel = rows - 1;
    }
    if (dn_press)
    {
        global.utgp_psel += 1;
        if (global.utgp_psel >= rows) global.utgp_psel = 0;
    }
    if (global.utgp_psel == 0)
    {
        var d = 0;
        if (rt_press) d = 1;
        if (lf_press) d = -1;
        if (ok_press) d = 1;
        if (d != 0)
        {
            global.utgp_style += d;
            if (global.utgp_style > 6) global.utgp_style = 0;
            if (global.utgp_style < 0) global.utgp_style = 6;
            utgp_cfg_save();
        }
    }
    else if (global.utgp_psel == 1)
    {
        if (ok_press || lf_press || rt_press)
        {
            global.utgp_rumble_on = 1 - global.utgp_rumble_on;
            if (global.utgp_rumble_on == 0) utgp_rumble_stop();
            utgp_cfg_save();
        }
    }
    else if (global.utgp_psel == 2)
    {
        var d2 = 0;
        if (rt_press || ok_press) d2 = 10;
        if (lf_press) d2 = -10;
        if (d2 != 0)
        {
            global.utgp_rumble_power += d2;
            if (global.utgp_rumble_power > 100) global.utgp_rumble_power = 100;
            if (global.utgp_rumble_power < 0) global.utgp_rumble_power = 0;
            utgp_cfg_save();
        }
    }
    else if (global.utgp_psel == 3)
    {
        if (ok_press)
        {
            global.utgp_pview = 1;
            global.utgp_psel = 0;
            global.utgp_rep_t = 0;
        }
    }
    else if (global.utgp_psel == 4)
    {
        if (ok_press)
        {
            utgp_defaults();
            utgp_cfg_save();
            global.utgp_msg = utgp_t("saved");
            global.utgp_msg_end = current_time + 1500;
        }
    }
    else if (global.utgp_psel == 5)
    {
        if (ok_press)
        {
            utgp_panel_close();
            return;
        }
    }
    if (cc_press)
    {
        utgp_panel_close();
    }
    return;
}
if (global.utgp_pview == 1)
{
    var rows2 = 9;
    if (up_press)
    {
        global.utgp_psel -= 1;
        if (global.utgp_psel < 0) global.utgp_psel = rows2 - 1;
    }
    if (dn_press)
    {
        global.utgp_psel += 1;
        if (global.utgp_psel >= rows2) global.utgp_psel = 0;
    }
    if (global.utgp_psel <= 6)
    {
        if (ok_press)
        {
            global.utgp_pview = 2;
            global.utgp_capture_act = global.utgp_psel;
            global.utgp_rep_t = 0;
        }
    }
    else if (global.utgp_psel == 7)
    {
        if (ok_press)
        {
            utgp_defaults_binds();
            utgp_cfg_save();
            global.utgp_msg = utgp_t("saved");
            global.utgp_msg_end = current_time + 1500;
        }
    }
    else if (global.utgp_psel == 8)
    {
        if (ok_press)
        {
            global.utgp_pview = 0;
            global.utgp_psel = 3;
            global.utgp_rep_t = 0;
        }
    }
    if (cc_press)
    {
        global.utgp_pview = 0;
        global.utgp_psel = 3;
        global.utgp_rep_t = 0;
    }
}
