// Countdown: a glass card with a ring around the number of days, filled by
// what is left of the day that is running. The words are text= lines in
// module.txt.
//
// until_day is what the until= line there counts: .x whole days, .y the
// share of a day over, .z 1 once the date is past, .w 1 when one is set.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 120.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float2 centre = float2(58.0, 60.0);
    float ring = wx_circle(q, centre, 40.0);
    color = wx_over(color, opt_tint, wx_stroke(ring, 3.0, soft) * 0.22);
    if (until_day.w > 0.5)
    {
        // The first day after it, the whole ring is lit.
        float today = until_day.z * step(until_day.x, 0.5);
        float share = max(until_day.y, today);
        // Once it is past, the ring fills again, a little fainter.
        float strong = lerp(1.0, 0.55, until_day.z * (1.0 - today));
        float arc = share > 0.999 ? abs(ring) - 1.5 : wx_arc(q, centre, 40.0, share) - 1.5;
        color = wx_over(color, opt_tint, wx_glow(arc, 6.0) * (0.18 + 0.22 * today) * strong);
        color = wx_over(color, opt_tint, wx_fill(arc, soft) * strong);
    }
    return color;
}
