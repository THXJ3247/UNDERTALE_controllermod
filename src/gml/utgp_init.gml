if (variable_global_exists("utgp_inited") && global.utgp_inited == 1)
{
    return;
}
global.utgp_inited = 1;
global.utgp_ready = 0;
global.utgp_ver = "1.0.0";
global.utgp_logstr = "=== UTGP mod init " + global.utgp_ver;
global.utgp_dev = -1;
global.utgp_dev_desc = "";
global.utgp_auto_style = 1;
global.utgp_use_pad = 0;
global.utgp_ax_l = 0;
global.utgp_ax_r = 0;
global.utgp_ax_u = 0;
global.utgp_ax_d = 0;
for (var i = 0; i <= 15; i += 1)
{
    global.utgp_raw[i] = 0;
    global.utgp_raw_press[i] = 0;
}
for (var i = 0; i <= 6; i += 1)
{
    global.utgp_act_held[i] = 0;
    global.utgp_act_press[i] = 0;
    global.utgp_act_prev[i] = 0;
    global.utgp_inj_on[i] = 0;
}
for (var i = 0; i <= 80; i += 1)
{
    global.utgp_iconspr[i] = -2;
}
for (var i = 0; i <= 5; i += 1)
{
    global.utgp_style_built[i] = 0;
}
global.utgp_rm_active = 0;
global.utgp_rm_prio = 0;
global.utgp_rm_left = 0;
global.utgp_rm_right = 0;
global.utgp_rm_end = 0;
global.utgp_rm_retick = 0;
global.utgp_rm_dev = -1;
global.utgp_prev_hp = -1;
global.utgp_panel = 0;
global.utgp_pview = 0;
global.utgp_psel = 0;
global.utgp_rep_t = 0;
global.utgp_capture_act = 0;
global.utgp_msg = "";
global.utgp_msg_end = 0;
utgp_defaults();
utgp_cfg_load();
global.utgp_ready = 1;
utgp_log_add("init done: style=" + string(global.utgp_style) + " rumble=" + string(global.utgp_rumble_on) + " power=" + string(global.utgp_rumble_power));
utgp_log_flush();
