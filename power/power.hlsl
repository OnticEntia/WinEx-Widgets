// Power: a battery on a pill, filled to the charge. The percentage is a
// text= line in module.txt. stats.z is the charge (0..1, or -1 on a
// machine with no battery) and stats.w is 1 on mains power.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(190.0, 68.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 31.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The battery's outline and its cap. Without the percentage beside it
    // the battery sits in the middle of the pill.
    float2 centre = float2(opt_percent > 0.5 ? 54.0 : 93.0, 34.0);
    float body = wx_box(q, centre, float2(25.0, 13.0), 5.0);
    float cap = wx_box(q, centre + float2(29.5, 0.0), float2(2.0, 5.0), 1.5);
    color = wx_over(color, highlight * 0.85, wx_stroke(body, 1.6, soft));
    color = wx_over(color, highlight * 0.85, wx_fill(cap, soft));

    // The charge. With no battery the cell is shown full but dim; a nearly
    // empty one pulses.
    bool present = stats.z >= 0.0;
    float level = present ? saturate(stats.z) : 1.0;
    float low = present && level < opt_warn && stats.w < 0.5 ? 0.6 + 0.4 * sin(time * 4.0) : 1.0;
    float3 tint = present ? opt_tint * low : highlight * 0.3;
    float half_width = max(21.0 * level, 2.0);
    float charge = wx_box(q, float2(centre.x - 21.0 + half_width, centre.y), float2(half_width, 9.0), 2.5);
    color = wx_over(color, tint, wx_fill(charge, soft));

    // On mains power: a bolt across the battery.
    if (stats.w > 0.5 && opt_bolt > 0.5)
    {
        float2 a = centre + float2(3.0, -9.0);
        float2 b = centre + float2(-5.0, 1.5);
        float2 c = centre + float2(5.0, -1.5);
        float2 d = centre + float2(-3.0, 9.0);
        float bolt = min(wx_segment(q, a, b), min(wx_segment(q, b, c), wx_segment(q, c, d)));
        color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(bolt - 2.6, soft) * 0.85);
        color = wx_over(color, highlight, wx_fill(bolt - 1.2, soft));
    }
    return color;
}
