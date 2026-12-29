// Drive: a glass card with the room left on one drive. The numbers are
// text= lines in module.txt; this shader draws the card and a bar that is
// as full as the drive is.
//
// What it knows comes from the readings module.txt names: sys_load is how
// full the drive is (.y from 0 to 1, .w 1 once it is known). Until it is
// known, or for a drive that is not there, the bar is empty.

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

    // The bar: its track, and the part that is full. Over nine tenths
    // full it takes the colour for that.
    float2 from = float2(22.0, 90.0);
    float2 to = float2(278.0, 90.0);
    float share = saturate(sys_load.y) * sys_load.w;
    float3 paint = share > 0.9 ? opt_full : opt_tint;
    color = wx_over(color, paint, wx_fill(wx_segment(q, from, to) - 3.0, soft) * 0.2);
    if (share > 0.001)
    {
        float filled = wx_segment(q, from, lerp(from, to, share)) - 3.0;
        color = wx_over(color, paint, wx_fill(filled, soft));
        color = wx_over(color, paint, wx_glow(filled, 5.0) * 0.14);
    }
    return color;
}
