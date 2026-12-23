var c = ord(argument0);
if (c >= 48 && c <= 57) return c - 48;
if (c >= 97 && c <= 102) return c - 97 + 10;
if (c >= 65 && c <= 70) return c - 65 + 10;
return -1;
