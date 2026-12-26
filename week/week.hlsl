// Week: seven cells, Sunday to Saturday, each with its date; today's is
// lit. The day letters are text= lines in module.txt. clock.w is the
// weekday (0 = Sunday) and date = (year, month, day of the month, ...).

// The number of days in a month.
float month_days(float month, float year)
{
    if (month == 2.0)
    {
        bool leap = (fmod(year, 4.0) == 0.0 && fmod(year, 100.0) != 0.0) || fmod(year, 400.0) == 0.0;
        return leap ? 29.0 : 28.0;
    }
    return 30.0 + fmod(month + floor(month / 8.0), 2.0);
}

// Distance to a whole number of one or two digits, `origin` its top-left
// corner. The digits are worked out here with floor() alone, because
// fmod() can land a hair under a whole number on the graphics card.
float small_number(float2 q, float2 origin, float height, float value, int digits)
{
    float cell = height * 0.5;
    float tens = floor(value / 10.0 + 0.001);
    float ones = floor(value - tens * 10.0 + 0.5);
    float2 at = (q - origin) / cell;
    if (digits < 2)
    {
        return wx_digit(at, (int)ones) * cell;
    }
    return min(wx_digit(at, (int)tens), wx_digit(at - float2(1.3, 0.0), (int)ones)) * cell;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(424.0, 96.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The cell this pixel belongs to.
    float index = clamp(floor((q.x - 16.0) / 56.0), 0.0, 6.0);
    float2 centre = float2(44.0 + index * 56.0, 48.0);
    float cell = wx_box(q, centre, float2(24.0, 35.0), 10.0);
    float today = floor(clock.w + 0.5);
    float is_today = abs(index - today) < 0.5 ? 1.0 : 0.0;
    float past = index < today - 0.5 ? opt_fade : 0.0;

    // opt_cells is the place of the choice: 0 a box round every day, 1 round
    // today alone.
    float boxed = opt_cells < 0.5 ? 0.22 : 0.0;
    color = wx_over(color, opt_tint, wx_fill(cell, soft) * 0.24 * is_today);
    color = wx_over(color, lerp(highlight * 0.6, opt_tint, is_today), wx_stroke(cell, 1.3, soft) * lerp(boxed, 1.0, is_today));

    // The date of that day, carried over the ends of the month.
    float day = floor(date.z + 0.5) + index - today;
    float length_now = month_days(date.y, date.x);
    if (day < 1.0)
    {
        float before = date.y > 1.5 ? date.y - 1.0 : 12.0;
        day += month_days(before, date.x);
    }
    else if (day > length_now)
    {
        day -= length_now;
    }
    int digits = day >= 10.0 ? 2 : 1;
    float height = 24.0;
    // Without the letters above them the dates sit in the middle of the cell.
    float2 corner = float2(centre.x - wx_number_width(height, digits) * 0.5, opt_letters > 0.5 ? 46.0 : 36.0);
    float number = small_number(q, corner, height, day, digits);
    float ink = lerp(lerp(0.75, 0.4, past), 1.0, is_today);
    color = wx_over(color, highlight, wx_fill(number - 1.1, soft) * ink);
    return color;
}
