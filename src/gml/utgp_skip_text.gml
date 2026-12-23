utgp_init();
utgp_prepare_icons();
var st = utgp_icon_style_wanted();
if (st > 0)
{
    var lab = utgp_button_text_label(st, utgp_btn_index(global.utgp_bind[0]));
    return "按 " + lab + " 键 跳 过";
}
return "按 Enter 或 Z 键跳过";
