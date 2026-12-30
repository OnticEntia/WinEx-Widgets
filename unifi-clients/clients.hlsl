// UniFi Clients: glass card with Wi-Fi vs Wired split bar and three active
// client rows. Numbers and names are text= lines in module.txt.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 168.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Status dot in header.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(280.0, 21.0), 3.5);
    color = wx_over(color, live < 0.5 ? float3(1.0, 0.69, 0.125) : opt_tint, wx_fill(dot, soft) * beat);

    // Segmented horizontal bar: Wi-Fi (opt_tint) vs Wired (opt_number).
    float bar_x = 18.0;
    float bar_w = 264.0;
    float bar_y = 75.0;
    float bar_h = 6.0;
    float track = wx_box(q, float2(bar_x + bar_w * 0.5, bar_y), float2(bar_w * 0.5, bar_h * 0.5), 3.0);
    color = wx_over(color, opt_tint * 0.18, wx_fill(track, soft));

    float known = max(net_has_wifi, net_has_wired);
    float sum = max(net_wifi + net_wired, 1.0);
    float wifi_frac = known * saturate(net_wifi / sum);
    float wired_frac = known * saturate(net_wired / sum);
    float gap = (wifi_frac > 0.01 && wired_frac > 0.01) ? 3.0 : 0.0;

    float wifi_w = max(bar_w * wifi_frac - gap * 0.5, 0.0);
    float wired_w = max(bar_w * wired_frac - gap * 0.5, 0.0);
    if (wifi_w > 1.0)
    {
        float d = wx_box(q, float2(bar_x + wifi_w * 0.5, bar_y), float2(wifi_w * 0.5, bar_h * 0.5), 3.0);
        color = wx_over(color, opt_tint, wx_fill(d, soft));
        color = wx_over(color, opt_tint, wx_glow(d, 4.5) * 0.14);
    }
    if (wired_w > 1.0)
    {
        float rx = bar_x + bar_w - wired_w;
        float d = wx_box(q, float2(rx + wired_w * 0.5, bar_y), float2(wired_w * 0.5, bar_h * 0.5), 3.0);
        color = wx_over(color, opt_number, wx_fill(d, soft));
        color = wx_over(color, opt_number, wx_glow(d, 4.5) * 0.12);
    }

    // Hairline divider above client rows.
    float rule = wx_segment(q, float2(18.0, 88.0), float2(282.0, 88.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.30);

    // Subtle bullets for populated client rows.
    float has[3] = { net_has_c0, net_has_c1, net_has_c2 };
    [unroll]
    for (int i = 0; i < 3; i++)
    {
        float b = wx_circle(q, float2(22.0, 104.5 + i * 21.0), 2.4);
        color = wx_over(color, opt_tint, wx_fill(b, soft) * has[i] * (i == 0 ? 0.95 : 0.45));
    }

    return color;
}
