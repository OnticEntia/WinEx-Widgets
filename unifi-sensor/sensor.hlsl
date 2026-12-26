// UniFi Sensor: a glass card for one Protect sensor. The numbers are text
// lines; the shader draws the card, a dot for whether the sensor is
// connected, its battery as a thin bar along the bottom, and an amber
// pulsing rim past a limit or with a leak.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(220.0, 150.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 16.0);
    float lit = wx_hover() * 0.35;

    // Past a warning level set in Protect (each kind only if it is
    // switched on there, each mark only if it is set), or with a leak:
    // amber, and slowly pulsing.
    float warm = net_has_temp * net_ton * (net_has_thi * step(net_thi, net_temp) + net_has_tlo * step(net_temp, net_tlo));
    float damp = net_has_hum * net_hon * (net_has_hhi * step(net_hhi, net_hum) + net_has_hlo * step(net_hum, net_hlo));
    float lit_up = net_has_lux * net_lon * (net_has_lhi * step(net_lhi, net_lux) + net_has_llo * step(net_lux, net_llo));
    float alert = saturate(warm + damp + lit_up + net_has_leak);
    float3 rim = lerp(opt_tint, float3(1.0, 0.6, 0.1), alert);
    float pulse = lerp(1.0, 0.78 + 0.22 * sin(time * 3.0), alert);
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(card, soft) * opt_glass);

    // Connected: a steady dot in the rim colour; not: a dim one.
    float there = net_has_on * net_on;
    float dot = wx_circle(q, float2(19.0, 19.5), 3.5);
    color = wx_over(color, lerp(float3(0.35, 0.35, 0.38), rim, there), wx_fill(dot, soft) * pulse);

    // Battery: a track and how much of it is left.
    if (net_has_batt > 0.5)
    {
        float2 centre = float2(110.0, 139.0);
        float track = wx_box(q, centre, float2(94.0, 1.5), 1.5);
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(track, soft) * 0.12);
        float left = saturate(net_batt / 100.0);
        float filled = step(q.x, 16.0 + 188.0 * left);
        float3 ink = left < 0.2 ? float3(1.0, 0.25, 0.2) : opt_tint;
        color = wx_over(color, ink, wx_fill(track, soft) * filled * 0.9);
    }

    color = wx_over(color, rim * (0.55 + lit + 0.45 * alert), wx_stroke(card, 1.6 + alert, soft) * pulse);
    return color;
}
