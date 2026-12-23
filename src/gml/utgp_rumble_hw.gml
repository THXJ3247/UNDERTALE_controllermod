if (global.utgp_rm_active == 1 && global.utgp_rm_dev != global.utgp_dev)
{
    if (global.utgp_rm_dev >= 0 && gamepad_is_connected(global.utgp_rm_dev))
    {
        gamepad_set_vibration(global.utgp_rm_dev, 0, 0);
    }
}
if (global.utgp_dev >= 0 && gamepad_is_connected(global.utgp_dev))
{
    gamepad_set_vibration(global.utgp_dev, argument0, argument1);
}
