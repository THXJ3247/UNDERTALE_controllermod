if (!variable_global_exists("utgp_logstr"))
{
    return;
}
var f = file_text_open_write("utgp_log.txt");
if (f >= 0)
{
    file_text_write_string(f, global.utgp_logstr);
    file_text_close(f);
}
var path = program_directory + "utgp_log.txt";
var f2 = file_text_open_write(path);
if (f2 >= 0)
{
    file_text_write_string(f2, global.utgp_logstr);
    file_text_close(f2);
}
