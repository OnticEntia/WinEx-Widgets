// Graphics card: a ring that fills with how busy the card is, and a bar
// of how much of its own memory is in use. The numbers are text= lines in
// module.txt; this shader draws the card, the ring and the bar.
//
// What it knows comes from the readings module.txt names: sys_load and
// sys_mem, each with .y from 0 to 1 and .w 1 once it is known. Before
// that the ring and the bar are empty.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 150.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The ring: how busy the card is.
    float2 centre = float2(62.0, 86.0);
    float busy = saturate(sys_load.y) * sys_load.w;
    float track = abs(wx_circle(q, centre, 38.0)) - 2.5;
    color = wx_over(color, opt_tint * 0.22, wx_fill(track, soft));
    float filled = wx_arc(q, centre, 38.0, busy) - 2.5;
    color = wx_over(color, opt_tint, wx_fill(filled, soft) * sys_load.w);
    color = wx_over(color, opt_tint, wx_glow(filled, 5.0) * 0.16 * sys_load.w);

    // A hairline between the ring and the memory.
    float rule = wx_segment(q, float2(116.0, 44.0), float2(116.0, 128.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.35);

    // The bar: how much of the card's memory is in use.
    float2 from = float2(132.0, 92.0);
    float2 to = float2(278.0, 92.0);
    float used = saturate(sys_mem.y) * sys_mem.w;
    color = wx_over(color, opt_tint, wx_fill(wx_segment(q, from, to) - 2.5, soft) * 0.2);
    if (used > 0.001)
    {
        float part = wx_segment(q, from, lerp(from, to, used)) - 2.5;
        color = wx_over(color, opt_tint, wx_fill(part, soft));
        color = wx_over(color, opt_tint, wx_glow(part, 5.0) * 0.14);
    }
    return color;
}
