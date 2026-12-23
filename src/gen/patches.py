# -*- coding: utf-8 -*-
"""Generate patched versions of existing game code entries from baseline 0.3.2 dump."""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
DUMP = os.path.join(ROOT, "work", "baseline_032", "dump", "CodeEntries")
OUT = os.path.join(ROOT, "build", "patches")
os.makedirs(OUT, exist_ok=True)

def rd(name):
    p = os.path.join(DUMP, name + ".gml")
    with open(p, encoding="utf-8") as f:
        return f.read()

def wr(name, text):
    with open(os.path.join(OUT, name + ".gml"), "w", encoding="utf-8", newline="\n") as f:
        f.write(text)

def rep(src, old, new, label, count=1):
    n = src.count(old)
    if n != count:
        raise SystemExit("patch %s: expected %d occurrence(s), found %d\n---\n%s\n---" % (label, count, n, old[:200]))
    return src.replace(old, new)

# ---- control_update & scr_replace_buttons_pc come from src/replace ----
for name in ("control_update", "scr_replace_buttons_pc"):
    txt = open(os.path.join(ROOT, "src", "replace", name + ".gml"), encoding="utf-8").read()
    wr(name, txt)

# ---- scr_getbuttonsprite: prepend icon lookup, keep original body ----
orig = rd("gml_Script_scr_getbuttonsprite")
prefix = '''utgp_init();
if (os_type == os_windows)
{
    var st = utgp_icon_style_ready();
    if (st > 0)
    {
        var act = -1;
        if (argument0 == "Z") act = 0;
        else if (argument0 == "X") act = 1;
        else if (argument0 == "C") act = 2;
        else if (argument0 == "A") act = 5;
        else if (argument0 == "D") act = 6;
        if (act >= 0)
        {
            var spr = utgp_icon_sprite(st, utgp_btn_index(global.utgp_bind[act]));
            if (spr >= 0) return spr;
        }
    }
}
'''
wr("scr_getbuttonsprite", prefix + orig)

# ---- obj_settingsmenu_Draw_0 ----
s = rd("gml_Object_obj_settingsmenu_Draw_0")
# Draw the mod panel in this room-space Draw event (not Draw GUI), so it scales
# together with the game in fullscreen mode.
s = "if (utgp_panel_is_open()) { utgp_draw_gui(); exit; }\n" + s
s = rep(s,
        "    menu_max = 2;\n    if (obj_time.j_ch == 0)\n    {\n        menu_max = 1;\n    }\n",
        "    menu_max = 2;\n",
        "settingsmenu menu_max")
s = rep(s,
        "else if (obj_time.j_ch > 0)\n{\n    if (menu != 2)",
        "else\n{\n    if (menu != 2)",
        "settingsmenu label condition")
old_blk = '''if (global.osflavor <= 2 && menu == 2 && menu_engage == 1)
{
    jc = instance_create(0, 0, obj_joypadmenu);
    jc.menu_engage = 0;
    jc.buffer = buffer;
    jc.intro = intro;
    jc.rectile = rectile;
    jc.buffer = buffer;
    jc.weather = weather;
    jc.extreme = extreme;
    jc.extreme2 = extreme2;
    jc.harp = harp;
    jc.weathermusic = weathermusic;
    instance_destroy();
}'''
new_blk = '''if (global.osflavor <= 2 && menu == 2 && menu_engage == 1)
{
    utgp_panel_open();
    menu_engage = 0;
}'''
s = rep(s, old_blk, new_blk, "settingsmenu joyconfig launch")
wr("gml_Object_obj_settingsmenu_Draw_0", s)

# ---- obj_titleimage_Draw_0 ----
s = rd("gml_Object_obj_titleimage_Draw_0")
old_t = '''    else if (global.language == "cn")
    {
        scr_setfont(fnt_maintext);
        scr_drawtext_centered_scaled(160, 200, scr_gettext("title_press_button_chinese"), 0.5, 0.5);
        scr_setfont(fnt_small);
    }
    else
    {
        draw_text(120, 180, scr_gettext("title_press_button_pc"));
    }'''
new_t = '''    else
    {
        utgp_draw_title_prompt();
    }'''
s = rep(s, old_t, new_t, "title prompt")
wr("gml_Object_obj_titleimage_Draw_0", s)

# ---- obj_pressZ_Draw_0 ----
s = rd("gml_Object_obj_pressZ_Draw_0")
old_p = '''else
{
    draw_sprite(spr_pressz_z, 0, x, y);
}'''
new_p = '''else
{
    utgp_draw_pressz();
}'''
s = rep(s, old_p, new_p, "pressz")
wr("gml_Object_obj_pressZ_Draw_0", s)

# ---- obj_time_Draw_64 (Draw GUI) ----
# The mod panel used to be drawn here, but Draw GUI is not scaled in fullscreen;
# it is now drawn from obj_settingsmenu_Draw_0 (room Draw space) instead.
# ---- keep the name/place language selection screen on every launch ----
# obj_time_Step_1 skips room_start when other.ini has realstart=1. Gate that skip
# on the player confirming the selection screen in this session.
s = rd("gml_Object_obj_time_Step_1")
s = rep(s,
        "if (started <= 0 && global.realstart)\n",
        'if (started <= 0 && global.realstart && variable_global_exists("utgp_title_ok") && global.utgp_title_ok)\n',
        "obj_time realstart gate")
wr("gml_Object_obj_time_Step_1", s)

# obj_languageHelper_Create_0 resets the session flag when room_start is entered
s = rd("gml_Object_obj_languageHelper_Create_0")
s = "global.utgp_title_ok = 0;\n" + s
wr("gml_Object_obj_languageHelper_Create_0", s)

# ---- obj_undertaletitle_Draw_0: dynamic confirm prompt + remember confirmation ----
s = rd("gml_Object_obj_undertaletitle_Draw_0")
s = rep(s,
        'scr_drawtext_centered(room_width / 2, 413, "按 Z 或 Enter 以 确 认 。");',
        'scr_drawtext_centered(room_width / 2, 413, utgp_confirm_text());',
        "title confirm prompt", count=2)
s = rep(s,
        "        snd_play(snd_select);\n",
        "        snd_play(snd_select);\n        global.utgp_title_ok = 1;\n",
        "title confirm flag", count=2)
wr("gml_Object_obj_undertaletitle_Draw_0", s)

# ---- obj_guideForUsers_Draw_0: dynamic pad prompts ----
s = rd("gml_Object_obj_guideForUsers_Draw_0")
s = rep(s,
        'scr_drawtext_centered(room_width / 2, current_y, "按 Z 或 回车键(Enter)");',
        'scr_drawtext_centered(room_width / 2, current_y, utgp_confirm_short());',
        "guide answer confirm")
s = rep(s,
        'scr_drawtext_centered_scaled(400, bar_y - 25, "按 Enter 或 Z 键跳过", 0.7, 0.7);',
        'scr_drawtext_centered_scaled(400, bar_y - 25, utgp_skip_text(), 0.7, 0.7);',
        "guide skip prompt")
wr("gml_Object_obj_guideForUsers_Draw_0", s)

# ---- scr_namingscreen: draw pad icons instead of [Z 或 ENTER] text on PC ----
s = rd("gml_Script_scr_namingscreen")
old_ns = '''            else
            {
                for (var i = 0; i < num_lines; i++)
                {
                    var key = scr_gettext("instructions_" + lines[i] + "_key");
                    var label = scr_gettext("instructions_" + lines[i] + "_label");
                    draw_text(85, 50 + (i * 18), string_hash_to_newline(key + " - " + label));
                }
                draw_text(85, 140, string_hash_to_newline(scr_gettext("instructions_hp0")));
            }'''
new_ns = '''            else
            {
                var ust = 0;
                if (global.osflavor <= 2)
                {
                    utgp_init();
                    utgp_prepare_icons();
                    ust = utgp_icon_style_ready();
                }
                for (var i = 0; i < num_lines; i++)
                {
                    var key = scr_gettext("instructions_" + lines[i] + "_key");
                    var label = scr_gettext("instructions_" + lines[i] + "_label");
                    if (ust > 0 && i <= 2)
                    {
                        if (i == 0) scr_drawtext_icons(85, 50 + (i * 18), "\\\\*Z");
                        if (i == 1) scr_drawtext_icons(85, 50 + (i * 18), "\\\\*X");
                        if (i == 2) scr_drawtext_icons(85, 50 + (i * 18), "\\\\*C");
                        draw_text(122, 50 + (i * 18), string_hash_to_newline(label));
                    }
                    else
                    {
                        draw_text(85, 50 + (i * 18), string_hash_to_newline(key + " - " + label));
                    }
                }
                draw_text(85, 140, string_hash_to_newline(scr_gettext("instructions_hp0")));
            }'''
s = rep(s, old_ns, new_ns, "namingscreen pc instructions")
wr("gml_Script_scr_namingscreen", s)

# ---- obj_modUpdateHelper_*: disable the update notice and network check ----
wr("gml_Object_obj_modUpdateHelper_Create_0",
   'request = -1;\nversion = global.modVersion;\nshow_text = "";\nupdating = 0;\nnewest = 1;\ntextAlpha = 0;\npreAlpha = draw_get_alpha();\n')
wr("gml_Object_obj_modUpdateHelper_Draw_0", "var utgp_disabled = 0;\n")
wr("gml_Object_obj_modUpdateHelper_Other_62", "var utgp_disabled = 0;\n")

print("patches generated in", OUT)
