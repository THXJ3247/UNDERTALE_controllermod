if (global.utgp_rm_active == 1)
{
    if (global.utgp_rm_dev >= 0 && gamepad_is_connected(global.utgp_rm_dev))
    {
        gamepad_set_vibration(global.utgp_rm_dev, 0, 0);
    }
}
global.utgp_rm_active = 0;
