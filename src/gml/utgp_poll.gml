var cnt = gamepad_get_device_count();
if (global.utgp_dev >= 0 && !gamepad_is_connected(global.utgp_dev))
{
    utgp_log_add("device " + string(global.utgp_dev) + " disconnected");
    global.utgp_dev = -1;
    global.utgp_dev_desc = "";
    global.utgp_rm_active = 0;
    utgp_log_flush();
}
if (global.utgp_dev < 0)
{
    for (var i = 0; i < cnt; i += 1)
    {
        if (gamepad_is_connected(i))
        {
            global.utgp_dev = i;
            break;
        }
    }
    if (global.utgp_dev >= 0)
    {
        utgp_on_device();
    }
}
var pad_any = 0;
var dev = global.utgp_dev;
if (dev >= 0 && gamepad_is_connected(dev))
{
    for (var i = 0; i < 16; i += 1)
    {
        var b = gamepad_button_check(dev, 32769 + i);
        global.utgp_raw_press[i] = (b && global.utgp_raw[i] == 0);
        global.utgp_raw[i] = b;
        if (b)
        {
            pad_any = 1;
        }
    }
    var ax = gamepad_axis_value(dev, gp_axislh);
    var ay = gamepad_axis_value(dev, gp_axislv);
    if (global.utgp_ax_r == 1)
    {
        if (ax < 0.35) global.utgp_ax_r = 0;
    }
    else if (ax > 0.55) global.utgp_ax_r = 1;
    if (global.utgp_ax_l == 1)
    {
        if (ax > -0.35) global.utgp_ax_l = 0;
    }
    else if (ax < -0.55) global.utgp_ax_l = 1;
    if (global.utgp_ax_d == 1)
    {
        if (ay < 0.35) global.utgp_ax_d = 0;
    }
    else if (ay > 0.55) global.utgp_ax_d = 1;
    if (global.utgp_ax_u == 1)
    {
        if (ay > -0.35) global.utgp_ax_u = 0;
    }
    else if (ay < -0.55) global.utgp_ax_u = 1;
    if (global.utgp_ax_l + global.utgp_ax_r + global.utgp_ax_u + global.utgp_ax_d > 0)
    {
        pad_any = 1;
    }
}
else
{
    for (var i = 0; i < 16; i += 1)
    {
        global.utgp_raw_press[i] = 0;
        global.utgp_raw[i] = 0;
    }
    global.utgp_ax_l = 0;
    global.utgp_ax_r = 0;
    global.utgp_ax_u = 0;
    global.utgp_ax_d = 0;
}
for (var a = 0; a <= 6; a += 1)
{
    var held = 0;
    var bb = global.utgp_bind[a];
    if (bb >= 32769 && bb <= 32784)
    {
        held = global.utgp_raw[bb - 32769];
    }
    if (a == 3 && global.utgp_ax_u == 1) held = 1;
    if (a == 4 && global.utgp_ax_d == 1) held = 1;
    if (a == 5 && global.utgp_ax_l == 1) held = 1;
    if (a == 6 && global.utgp_ax_r == 1) held = 1;
    global.utgp_act_press[a] = (held == 1 && global.utgp_act_prev[a] == 0);
    global.utgp_act_held[a] = held;
    global.utgp_act_prev[a] = held;
}
// Our own virtual-key injection for pad directions is visible to
// keyboard_check() on the following frame, so while any injected key is
// still down (including the frame the pad button is released) ignore
// keyboard state and never treat the pad's own injection as keyboard input.
var injecting = 0;
for (var i = 0; i <= 6; i += 1)
{
    if (global.utgp_inj_on[i] == 1) injecting = 1;
}
var kb_any = 0;
if (injecting == 0)
{
    if (keyboard_check(vk_left) || keyboard_check(vk_right) || keyboard_check(vk_up) || keyboard_check(vk_down)) kb_any = 1;
    if (keyboard_check(ord("Z")) || keyboard_check(ord("X")) || keyboard_check(ord("C"))) kb_any = 1;
    if (keyboard_check(vk_enter) || keyboard_check(vk_space) || keyboard_check(vk_escape) || keyboard_check(vk_shift) || keyboard_check(vk_control) || keyboard_check(vk_backspace)) kb_any = 1;
    if (mouse_check_button(mb_left)) kb_any = 1;
}
if (pad_any == 1)
{
    global.utgp_use_pad = 1;
}
else if (kb_any == 1)
{
    global.utgp_use_pad = 0;
}
