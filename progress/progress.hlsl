// Progress: four bars for the share of the day, the week, the month and
// the year that has passed. The labels are text= lines in module.txt; the
// percentages are drawn here, because there are no placeholders for them.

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

// One row: a bar filled to `amount` (0..1) and its percentage. In the
// "parts" style the bar is cut into `parts` pieces: hours, days or months.
float4 row(float4 color, float2 q, float y, float amount, float parts, float3 tint, float soft)
{
    const float left = 82.0;
    const float right = 226.0;
    amount = saturate(amount);
    float2 a = float2(left, y);
    float2 b = float2(right, y);
    float2 head = lerp(a, b, amount);
    if (opt_bars < 0.5)
    {
        float filled = wx_segment(q, a, head) - 3.0;
        color = wx_over(color, tint * 0.22, wx_fill(wx_segment(q, a, b) - 3.0, soft));
        color = wx_over(color, tint, wx_fill(filled, soft));
        color = wx_over(color, lerp(tint, highlight, 0.4), wx_glow(length(q - head) - 2.5, 4.0) * 0.55 * opt_glow);
    }
    else
    {
        float span = right - left + 6.0;
        float pitch = span / parts;
        float index = clamp(floor((q.x - left + 3.0) / pitch), 0.0, parts - 1.0);
        float2 centre = float2(left - 3.0 + (index + 0.5) * pitch, y);
        float piece = wx_box(q, centre, float2(pitch * 0.5 - 0.9, 4.0), min(1.2, pitch * 0.25));
        // The piece being filled now is part lit, so the bar moves smoothly.
        float on = saturate(amount * parts - index);
        color = wx_over(color, lerp(tint * 0.22, tint, on), wx_fill(piece, soft));
        color = wx_over(color, tint, wx_glow(piece, 3.0) * 0.16 * on * opt_glow);
    }

    // The percentage, 0 to 99, with its right edge on a line.
    float percent = min(floor(amount * 100.0), 99.0);
    int digits = percent >= 9.5 ? 2 : 1;
    float height = 13.0;
    float2 corner = float2(263.0 - wx_number_width(height, digits), y - height * 0.5);
    color = wx_over(color, highlight, wx_fill(wx_number(q, corner, height, percent, digits) - 0.75, soft) * opt_percent);
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 176.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float inside = wx_fill(card, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // How far through each span of time we are.
    float day = saturate(clock.x / 24.0);
    float weekday = floor(clock.w + 0.5) - opt_monday + 7.0;
    weekday -= 7.0 * floor(weekday / 7.0 + 0.001);
    float in_month = month_days(date.y, date.x);
    bool leap = month_days(2.0, date.x) > 28.5;
    float in_year = leap ? 366.0 : 365.0;

    // Which row this pixel is in; the rows shade from the tint towards the
    // highlight colour.
    float index = clamp(floor((q.y - 20.0) / 34.0), 0.0, 3.0);
    float y = 37.0 + index * 34.0;
    float amount = day;
    float parts = 24.0;
    if (index > 2.5)
    {
        amount = (date.w - 1.0 + day) / in_year;
        parts = 12.0;
    }
    else if (index > 1.5)
    {
        amount = (date.z - 1.0 + day) / in_month;
        parts = in_month;
    }
    else if (index > 0.5)
    {
        amount = (weekday + day) / 7.0;
        parts = 7.0;
    }
    float4 bars = row(float4(0.0, 0.0, 0.0, 0.0), q, y, amount, parts, lerp(opt_tint, highlight, index * 0.17), soft);
    color = wx_over(color, bars.rgb, bars.a * inside);
    return color;
}
