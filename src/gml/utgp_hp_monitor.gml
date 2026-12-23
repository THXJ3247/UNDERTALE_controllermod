var hp = -1;
if (variable_global_exists("hp"))
{
    hp = global.hp;
}
if (global.utgp_prev_hp >= 0 && hp >= 0 && hp != global.utgp_prev_hp)
{
    if (hp < global.utgp_prev_hp)
    {
        if (hp <= 0)
        {
            utgp_rumble_play(3, 0.95, 0.95, 480);
        }
        else
        {
            utgp_rumble_play(3, 0.80, 0.85, 200);
        }
    }
    else
    {
        utgp_rumble_play(2, 0.35, 0.45, 160);
    }
}
global.utgp_prev_hp = hp;
