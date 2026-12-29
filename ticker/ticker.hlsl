// Ticker: a glass card with a price on it. The price and the percentage
// are text= lines in module.txt; this shader draws the card, an arrow that
// points the way the price has gone in a day, and a bar from the day's
// low to its high with a dot where the price stands.
//
// What it knows comes from the values module.txt reads: net_change (percent
// in 24 hours), net_last, net_low and net_high. Until they are known the
// arrow is a dash and the bar is empty.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 130.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Which way: 1 up, -1 down, 0 level or not known.
    float way = net_has_change > 0.5 ? sign(net_change) : 0.0;
    float3 paint = way > 0.5 ? opt_up : (way < -0.5 ? opt_down : float3(0.6, 0.6, 0.64));

    // The arrow: a triangle that points up or down, or a dash.
    float2 a = q - float2(28.0, 96.0);
    float mark;
    if (abs(way) > 0.5)
    {
        a.y *= -way;                                   // now it always points up
        mark = max(abs(a.x) * 0.87 + a.y * 0.5 - 3.6, -a.y - 4.2);
    }
    else
    {
        mark = wx_box(a, float2(0.0, 0.0), float2(6.0, 1.2), 1.0);
    }
    color = wx_over(color, paint, wx_fill(mark, soft));

    // The day's range, low at the left, and where the price is in it.
    float2 from = float2(150.0, 96.0);
    float2 to = float2(280.0, 96.0);
    float bar = wx_segment(q, from, to) - 1.5;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(bar, soft) * 0.14);
    float known = net_has_last * net_has_low * net_has_high * step(net_low, net_high - 0.0000001);
    if (known > 0.5)
    {
        float along = saturate((net_last - net_low) / max(net_high - net_low, 0.0000001));
        float2 at = lerp(from, to, along);
        color = wx_over(color, paint, wx_fill(wx_segment(q, from, at) - 1.5, soft) * 0.55);
        color = wx_over(color, paint, wx_glow(wx_circle(q, at, 4.0), 6.0) * 0.18);
        color = wx_over(color, paint, wx_fill(wx_circle(q, at, 4.0), soft));
    }
    return color;
}
