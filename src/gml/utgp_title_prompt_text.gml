utgp_init();
var st = utgp_icon_style_wanted();
var lang = global.language;
if (st <= 0)
{
    if (lang == "cn") return scr_gettext("title_press_button_chinese");
    return scr_gettext("title_press_button_pc");
}
var lab = utgp_button_text_label(st, utgp_btn_index(global.utgp_bind[0]));
if (lang == "cn") return utgp_t("title_pre") + lab + utgp_t("title_post");
return "[PRESS " + lab + " TO START]";
