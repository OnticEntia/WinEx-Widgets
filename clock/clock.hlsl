// Clock: an analogue face with hour, minute and second hands, and the time
// in digits underneath. A worked example of a WinEx widget.

float4 widget(float2 uv, float2 px)
{
    // Units of widget width: the face is round whatever the widget's shape.
    float2 p = px / resolution.x;
    float soft = 1.5 / resolution.x;
    float2 centre = float2(0.5, 0.5);
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // Dark glass face with a thin rim.
    float face = wx_circle(p, centre, 0.46);
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(face, soft) * opt_glass);
    color = wx_over(color, opt_rim * 0.6, wx_stroke(face, 0.008, soft));

    // Twelve hour marks; the quarters are longer.
    float turn = wx_turn(p, centre);
    float hour_slot = floor(turn * 12.0 + 0.5);
    float inner = fmod(hour_slot, 3.0) < 0.5 ? 0.36 : 0.40;
    float mark = wx_segment(p, wx_hand(centre, hour_slot / 12.0, inner), wx_hand(centre, hour_slot / 12.0, 0.43));
    // opt_marks is the place of the choice: 0 all, 1 quarters only, 2 none.
    float quarter = fmod(hour_slot, 3.0) < 0.5 ? 1.0 : 0.0;
    float shown = opt_marks < 0.5 ? 1.0 : (opt_marks < 1.5 ? quarter : 0.0);
    color = wx_over(color, highlight * 0.8, wx_fill(mark - 0.005, soft) * shown);

    // Hands. clock = (hours 0..24, minutes 0..60, seconds 0..60), each
    // carrying its fraction, so the hands sweep instead of ticking.
    float hours = wx_segment(p, centre, wx_hand(centre, clock.x / 12.0, 0.22));
    float minutes = wx_segment(p, centre, wx_hand(centre, clock.y / 60.0, 0.33));
    float seconds = wx_segment(p, wx_hand(centre, clock.z / 60.0, -0.06), wx_hand(centre, clock.z / 60.0, 0.38));
    color = wx_over(color, highlight, wx_fill(hours - 0.014, soft));
    color = wx_over(color, highlight, wx_fill(minutes - 0.009, soft));
    color = wx_over(color, opt_rim, wx_fill(seconds - 0.004, soft) * opt_seconds);
    color = wx_over(color, opt_rim, wx_fill(wx_circle(p, centre, 0.02), soft));

    // The time in digits below the face: HH:MM (or H:MM in 12-hour mode).
    float hour_val = floor(clock.x);
    float hour_digits = 2.0;
    if (opt_hours > 0.5)
    {
        hour_val = fmod(hour_val, 12.0);
        if (hour_val < 0.5) hour_val = 12.0;
        hour_digits = hour_val >= 9.5 ? 2.0 : 1.0;
    }
    float height = 0.10;
    float h_width = wx_number_width(height, hour_digits);
    float m_width = wx_number_width(height, 2.0);
    float gap = height * 0.35;
    float total_w = h_width + gap + m_width;
    float2 corner = float2(0.5 - total_w * 0.5, 1.02);
    float digits = min(
        wx_number(p, corner, height, hour_val, hour_digits),
        wx_number(p, corner + float2(h_width + gap, 0.0), height, floor(clock.y), 2.0));
    // The colon blinks once a second.
    float blink = step(0.5, frac(clock.z));
    float colon_x = corner.x + h_width + gap * 0.5;
    float colon = min(
        wx_circle(p, float2(colon_x, corner.y + height * 0.3), 0.007),
        wx_circle(p, float2(colon_x, corner.y + height * 0.7), 0.007));
    color = wx_over(color, highlight, wx_fill(digits - 0.006, soft) * opt_digits);
    color = wx_over(color, highlight, wx_fill(colon, soft) * (0.35 + 0.65 * blink) * opt_digits);

    return color;
}
