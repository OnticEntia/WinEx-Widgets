// System meters: processor and memory use as two rings with the
// percentage in the middle and, from text= lines in module.txt, a label
// under it saying which is which. A worked example of a widget that shows live
// readings: stats = (processor 0..1, memory 0..1, battery 0..1 or -1, charging).

// One ring filled to `amount` (0..1) with the percentage inside.
float4 meter(float4 color, float2 p, float2 centre, float amount, float3 tint, float soft)
{
    float disc = wx_circle(p, centre, 0.44);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + tint * 0.05 * lit, wx_fill(disc, soft) * opt_glass);
    color = wx_over(color, tint * 0.22, wx_stroke(wx_circle(p, centre, 0.36), opt_thick, soft));
    float arc = wx_arc(p, centre, 0.36, saturate(amount)) - (opt_thick * 0.5 - 0.0005);
    color = wx_over(color, tint, wx_fill(arc, soft));
    // A little light spilling from the lit part of the ring.
    color = wx_over(color, tint, wx_glow(arc, 0.03) * 0.25 * wx_fill(disc, soft) * opt_glow);

    float percent = floor(saturate(amount) * 100.0 + 0.5);
    int digits = percent >= 100.0 ? 3 : 2;
    float height = 0.20;
    // With a label under it the number sits a little higher.
    float2 corner = centre - float2(wx_number_width(height, digits), height) * 0.5 - float2(0.0, 0.04 * opt_labels);
    float number = wx_number(p, corner, height, percent, digits);
    color = wx_over(color, highlight, wx_fill(number - 0.012, soft) * opt_numbers);
    return color;
}

float4 widget(float2 uv, float2 px)
{
    // Units of widget height; the widget is two squares side by side.
    float2 p = px / resolution.y;
    float soft = 1.5 / resolution.y;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);
    color = meter(color, p, float2(0.5, 0.5), stats.x, opt_ring, soft);
    color = meter(color, p, float2(1.5, 0.5), stats.y, lerp(opt_ring, highlight, 0.5), soft);
    return color;
}
