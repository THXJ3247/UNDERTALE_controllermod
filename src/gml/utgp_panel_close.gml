utgp_cfg_save();
global.utgp_panel = 0;
global.utgp_pview = 0;
global.utgp_psel = 0;
utgp_release_inject();
utgp_log_add("panel closed");
utgp_log_flush();
