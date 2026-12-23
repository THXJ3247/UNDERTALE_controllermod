utgp_init();
utgp_prepare_icons();
if (global.language == "cn")
{
    scr_setfont(fnt_maintext);
    scr_drawtext_centered_scaled(160, 200, utgp_title_prompt_text(), 0.5, 0.5);
    scr_setfont(fnt_small);
}
else
{
    draw_text(120, 180, utgp_title_prompt_text());
}
