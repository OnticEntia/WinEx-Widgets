// Calendar: the days of this month in a grid of seven columns, today
// marked. The month and year are text= lines in module.txt; the day
// letters and the numbers are drawn here, because which letter heads a
// column depends on an option. clock.w is the weekday (0 = Sunday) and
// date = (year, month, day of the month, day of the year).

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

// A whole number of days brought into 0..6. floor() and not fmod(), which
// can land a hair under a whole number on the graphics card.
float weekday_of(float days)
{
    return days - 7.0 * floor(days / 7.0 + 0.001);
}

// Distance to the first letter of a weekday (0 = Sunday), in the same cell
// as wx_digit: one unit wide and two tall.
float day_letter(float2 p, float weekday)
{
    if (weekday < 0.5 || weekday > 5.5)
    {
        return wx_digit(p, 5);                                              // S
    }
    float left = wx_segment(p, float2(0.12, 0.12), float2(0.12, 1.88));
    float right = wx_segment(p, float2(0.88, 0.12), float2(0.88, 1.88));
    float top = wx_segment(p, float2(0.12, 0.12), float2(0.88, 0.12));
    if (weekday < 1.5)                                                      // M
    {
        float fold = min(wx_segment(p, float2(0.12, 0.12), float2(0.5, 1.0)), wx_segment(p, float2(0.5, 1.0), float2(0.88, 0.12)));
        return min(min(left, right), fold);
    }
    if (weekday > 2.5 && weekday < 3.5)                                     // W
    {
        float fold = min(wx_segment(p, float2(0.12, 1.88), float2(0.5, 1.0)), wx_segment(p, float2(0.5, 1.0), float2(0.88, 1.88)));
        return min(min(left, right), fold);
    }
    if (weekday > 4.5)                                                      // F
    {
        return min(min(left, top), wx_segment(p, float2(0.12, 1.0), float2(0.7, 1.0)));
    }
    return min(top, wx_segment(p, float2(0.5, 0.12), float2(0.5, 1.88)));   // T
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(272.0, 240.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The column and row this pixel belongs to.
    float column = clamp(floor((q.x - 17.0) / 34.0), 0.0, 6.0);
    float row = clamp(floor((q.y - 70.5) / 25.0), 0.0, 5.0);
    float2 centre = float2(34.0 + column * 34.0, 83.0 + row * 25.0);

    // The weekday at the head of this column, and whether it is a weekend.
    float weekday = weekday_of(column + opt_monday);
    float weekend = (weekday < 0.5 || weekday > 5.5) ? opt_weekend : 0.0;
    float3 ink = lerp(highlight, opt_tint, weekend * 0.6);

    // The day letters, and a hairline under them.
    float letter_height = 9.0;
    float2 letter_at = (q - float2(centre.x - letter_height * 0.25, 49.0)) / (letter_height * 0.5);
    float letter = day_letter(letter_at, weekday) * letter_height * 0.5;
    color = wx_over(color, ink, wx_fill(letter - 0.55, soft) * 0.6);
    float rule = wx_segment(q, float2(22.0, 66.0), float2(250.0, 66.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.4, soft) * 0.45);

    // Where the first of the month falls: today's weekday, counted back.
    float today = floor(date.z + 0.5);
    float first = weekday_of(floor(clock.w + 0.5) - (today - 1.0) + 35.0);
    float lead = weekday_of(first - opt_monday + 7.0);
    float day = row * 7.0 + column - lead + 1.0;
    float length_now = month_days(date.y, date.x);
    float outside = 0.0;
    if (day < 1.0)
    {
        float before = date.y > 1.5 ? date.y - 1.0 : 12.0;
        day += month_days(before, date.x);
        outside = 1.0;
    }
    else if (day > length_now)
    {
        day -= length_now;
        outside = 1.0;
    }
    float is_today = (outside < 0.5 && abs(day - today) < 0.5) ? 1.0 : 0.0;

    // Today's cell: filled, or (the second choice of opt_today) ringed.
    float cell = wx_box(q, centre, float2(14.0, 10.5), 6.0);
    float filled = opt_today < 0.5 ? 1.0 : 0.0;
    color = wx_over(color, opt_tint, wx_fill(cell, soft) * is_today * lerp(0.2, 0.92, filled));
    color = wx_over(color, opt_tint, wx_stroke(cell, 1.3, soft) * is_today);

    // The number. Days of the months either side are faint, or left out.
    int digits = day >= 9.5 ? 2 : 1;
    float height = 12.0;
    float2 corner = float2(centre.x - wx_number_width(height, digits) * 0.5, centre.y - height * 0.5);
    float number = wx_number(q, corner, height, day, digits);
    float strength = outside > 0.5 ? 0.22 * opt_others : 0.85;
    float3 number_ink = lerp(ink, highlight, is_today);
    color = wx_over(color, number_ink, wx_fill(number - 0.7, soft) * lerp(strength, 1.0, is_today));
    return color;
}
