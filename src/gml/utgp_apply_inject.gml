for (var i = 0; i <= 6; i += 1)
{
    var want = global.utgp_act_held[i];
    if (want == 1 && global.utgp_inj_on[i] == 0)
    {
        keyboard_key_press(utgp_action_vk(i));
        global.utgp_inj_on[i] = 1;
    }
    else if (want == 0 && global.utgp_inj_on[i] == 1)
    {
        keyboard_key_release(utgp_action_vk(i));
        global.utgp_inj_on[i] = 0;
    }
}
