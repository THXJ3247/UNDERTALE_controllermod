var st = argument0;
var ix = argument1;
if (ix < 4)
{
    if (st == 2)
    {
        if (ix == 0) return "CROSS";
        if (ix == 1) return "CIRCLE";
        if (ix == 2) return "SQUARE";
        return "TRIANGLE";
    }
    if (st == 3)
    {
        if (ix == 0) return "B";
        if (ix == 1) return "A";
        if (ix == 2) return "Y";
        return "X";
    }
    if (st == 5)
    {
        return string(ix + 1);
    }
    if (ix == 0) return "A";
    if (ix == 1) return "B";
    if (ix == 2) return "X";
    return "Y";
}
if (ix == 4 || ix == 6)
{
    var side = "L";
    if (ix == 6) side = "R";
    if (st == 2 || st == 4 || st == 5) return side + "1";
    if (st == 3) return side;
    return side + "B";
}
if (ix == 5 || ix == 7)
{
    side = "L";
    if (ix == 7) side = "R";
    if (st == 2 || st == 4 || st == 5) return side + "2";
    if (st == 3) return "Z" + side;
    return side + "T";
}
if (ix == 8)
{
    if (st == 2) return "CREATE";
    if (st == 3) return "-";
    return "SELECT";
}
if (ix == 9)
{
    if (st == 2) return "OPTIONS";
    if (st == 3) return "+";
    return "START";
}
if (ix == 10) return "L3";
if (ix == 11) return "R3";
if (ix == 12) return "UP";
if (ix == 13) return "DOWN";
if (ix == 14) return "LEFT";
return "RIGHT";
