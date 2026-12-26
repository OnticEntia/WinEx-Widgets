// System meters: processor and memory use as two rings with the
// percentage in the middle. A worked example of a widget that shows live
// readings: stats = (processor 0..1, memory 0..1, battery 0..1 or -1, charging).

// One ring filled to `amount` (0..1) with the percentage inside.
float4 meter(float4 color, float2 p, float2 centre, float amount, float3 tint, float soft)
{
    float disc = wx_circle(p, centre, 0.44);
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(disc, soft) * 0.72);
    color = wx_over(color, tint * 0.22, wx_stroke(wx_circle(p, centre, 0.36), 0.045, soft));
    float arc = wx_arc(p, centre, 0.36, saturate(amount));
    color = wx_over(color, tint, wx_fill(arc - 0.022, soft));
    // A little light spilling from the lit part of the ring.
    color = wx_over(color, tint, wx_glow(arc - 0.022, 0.03) * 0.25 * wx_fill(disc, soft));

    float percent = floor(saturate(amount) * 100.0 + 0.5);
    int digits = percent >= 100.0 ? 3 : 2;
    float height = 0.20;
    float2 corner = centre - float2(wx_number_width(height, digits), height) * 0.5;
    color = wx_over(color, highlight, wx_fill(wx_number(p, corner, height, percent, digits) - 0.012, soft));
    return color;
}

float4 widget(float2 uv, float2 px)
{
    // Units of widget height; the widget is two squares side by side.
    float2 p = px / resolution.y;
    float soft = 1.5 / resolution.y;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);
    color = meter(color, p, float2(0.5, 0.5), stats.x, accent, soft);
    color = meter(color, p, float2(1.5, 0.5), stats.y, lerp(accent, highlight, 0.5), soft);
    return color;
}
