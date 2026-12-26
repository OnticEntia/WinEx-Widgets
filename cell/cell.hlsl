// Battery ring: the charge as a ring, the percentage inside it (a text=
// line in module.txt) and a bolt while on mains power. stats.z is the
// charge (0..1, or -1 on a machine with no battery); stats.w is 1 on mains.

// Distance to a lightning bolt centred on `at`, `reach` tall each way.
float bolt_shape(float2 q, float2 at, float reach)
{
    float2 a = at + float2(0.33, -1.0) * reach;
    float2 b = at + float2(-0.55, 0.17) * reach;
    float2 c = at + float2(0.55, -0.17) * reach;
    float2 d = at + float2(-0.33, 1.0) * reach;
    return min(wx_segment(q, a, b), min(wx_segment(q, b, c), wx_segment(q, c, d)));
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(124.0, 124.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float2 centre = size * 0.5;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float face = wx_circle(q, centre, 59.0);
    float inside = wx_fill(face, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(face, 1.6, soft));

    // The charge. With no battery the ring is whole but dim; a nearly
    // empty one pulses.
    bool present = stats.z >= 0.0;
    float level = present ? saturate(stats.z) : 1.0;
    float low = present && level < opt_warn && stats.w < 0.5 ? 0.6 + 0.4 * sin(time * 4.0) : 1.0;
    float3 tint = present ? opt_tint * low : highlight * 0.3;
    const float radius = 45.0;
    color = wx_over(color, opt_tint * 0.22, wx_stroke(wx_circle(q, centre, radius), opt_thick, soft));
    float arc = wx_arc(q, centre, radius, level) - opt_thick * 0.5;
    color = wx_over(color, tint, wx_fill(arc, soft));
    color = wx_over(color, tint, wx_glow(arc, 4.0) * 0.2 * inside);

    // On mains power: a bolt under the percentage, or a larger one in the
    // middle when the percentage is switched off.
    if (stats.w > 0.5 && opt_bolt > 0.5)
    {
        float bolt = opt_percent > 0.5 ? bolt_shape(q, float2(62.0, 84.0), 8.0) - 1.0
                                       : bolt_shape(q, centre, 17.0) - 2.0;
        color = wx_over(color, highlight, wx_fill(bolt, soft));
    }
    return color;
}
