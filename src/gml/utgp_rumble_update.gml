if (global.utgp_rm_active != 1) return;
var now = current_time;
if (global.utgp_dev < 0 || global.utgp_dev != global.utgp_rm_dev || !gamepad_is_connected(global.utgp_dev))
{
    global.utgp_rm_active = 0;
    return;
}
if (now >= global.utgp_rm_end)
{
    global.utgp_rm_active = 0;
    if (gamepad_is_connected(global.utgp_rm_dev))
    {
        gamepad_set_vibration(global.utgp_rm_dev, 0, 0);
    }
    return;
}
if (!window_has_focus())
{
    global.utgp_rm_active = 0;
    if (gamepad_is_connected(global.utgp_rm_dev))
    {
        gamepad_set_vibration(global.utgp_rm_dev, 0, 0);
    }
    return;
}
if (now >= global.utgp_rm_retick)
{
    if (gamepad_is_connected(global.utgp_rm_dev))
    {
        gamepad_set_vibration(global.utgp_rm_dev, global.utgp_rm_left, global.utgp_rm_right);
    }
    global.utgp_rm_retick = now + 80;
}
