utgp_init();
utgp_poll();
utgp_rumble_update();
utgp_hp_monitor();
if (global.utgp_panel == 1)
{
    utgp_release_inject();
    utgp_panel_step();
}
else
{
    utgp_apply_inject();
}
with (obj_time)
{
    j_ch = 0;
}
var new_state = keyboard_check(ord("Z")) || keyboard_check(vk_enter) || utgp_pad_held(0);
global.control_new_state[0] = new_state;
new_state = keyboard_check(ord("X")) || keyboard_check(vk_shift) || utgp_pad_held(1);
global.control_new_state[1] = new_state;
new_state = keyboard_check(ord("C")) || keyboard_check(vk_control) || utgp_pad_held(2);
global.control_new_state[2] = new_state;
for (var i = 0; i <= 2; i++)
{
    global.control_pressed[i] = !global.control_state[i] && global.control_new_state[i];
    global.control_state[i] = global.control_new_state[i];
}
