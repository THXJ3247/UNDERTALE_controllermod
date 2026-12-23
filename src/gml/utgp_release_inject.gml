for (var i = 0; i <= 6; i += 1)
{
    if (global.utgp_inj_on[i] == 1)
    {
        keyboard_key_release(utgp_action_vk(i));
        global.utgp_inj_on[i] = 0;
    }
}
