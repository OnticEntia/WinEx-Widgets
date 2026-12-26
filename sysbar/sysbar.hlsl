// System strip: processor and memory use as two rows of segments on a
// pill. The labels and percentages are text= lines in module.txt.

// A bar of fourteen segments starting at `left`, lit up to `amount` (0..1).
// With opt_bars on its second choice it is one solid bar instead.
float4 bar(float4 color, float2 q, float left, float amount, float3 tint, float soft)
{
    const float count = 14.0;
    const float pitch = 8.0;
    if (opt_bars > 0.5)
    {
        float2 a = float2(left + 4.0, 28.0);
        float2 b = float2(left + count * pitch - 4.0, 28.0);
        float2 head = lerp(a, b, saturate(amount));
        float filled = wx_segment(q, a, head) - 3.0;
        color = wx_over(color, tint * 0.22, wx_fill(wx_segment(q, a, b) - 3.0, soft));
        color = wx_over(color, tint, wx_fill(filled, soft));
        color = wx_over(color, tint, wx_glow(filled, 3.0) * 0.18 * opt_glow);
        return color;
    }
    float index = clamp(floor((q.x - left) / pitch), 0.0, count - 1.0);
    float2 centre = float2(left + (index + 0.5) * pitch, 28.0);
    float segment = wx_box(q, centre, float2(2.6, 7.0), 1.2);
    // The last lit segment fades in, so the bar moves smoothly.
    float on = saturate(saturate(amount) * count - index);
    color = wx_over(color, lerp(tint * 0.22, tint, on), wx_fill(segment, soft));
    color = wx_over(color, tint, wx_glow(segment, 3.0) * 0.18 * on * opt_glow);
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(460.0, 56.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 25.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float4 bars = float4(0.0, 0.0, 0.0, 0.0);
    bars = bar(bars, q, 64.0, stats.x, opt_tint, soft);
    bars = bar(bars, q, 284.0, stats.y, lerp(opt_tint, highlight, 0.5), soft);
    color = wx_over(color, bars.rgb, bars.a * wx_fill(card, soft));

    // A hairline between the two halves.
    float rule = wx_segment(q, float2(232.0, 18.0), float2(232.0, 38.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.5);
    return color;
}
