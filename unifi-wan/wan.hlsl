// UniFi WAN: live download/upload throughput in either horizontal bars
// (320x168, scaled against speedtest capacity with a latency pill) or
// rolling three-minute sparkline graphs (300x130, pixel-matched to Network).

// An arrow in a box about 12 across, pointing down (way 1) or up (way -1).
float arrow(float2 q, float2 at, float way)
{
    float2 a = q - at;
    a.y *= way;
    float stem = wx_segment(a, float2(0.0, -5.0), float2(0.0, 3.0)) - 1.0;
    float head = min(wx_segment(a, float2(-4.0, 0.5), float2(0.0, 5.0)), wx_segment(a, float2(4.0, 0.5), float2(0.0, 5.0))) - 1.0;
    return min(stem, head);
}

// One line's graph with the foot it stands on, and a dot at the present.
float4 past(float4 color, float2 q, float4 box, float which, float2 range, float tens, float3 paint, float soft)
{
    float foot = wx_segment(q, float2(box.x, box.y + box.w), box.xy + box.zw) - 0.5;
    color = wx_over(color, paint, wx_fill(foot, soft) * 0.22);
    color = wx_graph(color, q, box, which, range, tens, paint, soft);
    if (wx_past_known(which, 1.0) > 0.5)
    {
        float share = wx_graph_share(wx_past(which, 1.0), range.x, range.y, tens);
        float dot_ = wx_circle(q, box.xy + float2(box.z, box.w * (1.0 - share)), 2.4);
        color = wx_over(color, paint, wx_glow(dot_, 3.0) * 0.3);
        color = wx_over(color, paint, wx_fill(dot_, soft));
    }
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = wx_units.xy;
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    float3 rim_col = lerp(opt_tint, wx_alert.rgb, wx_alert.w);
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, rim_col * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Shared status dot state: alert colour on alert, blinking amber while connecting, tint live.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float3 dot_col = wx_alert.w > 0.5 ? wx_alert.rgb : (live < 0.5 ? opt_alert : opt_tint);

    if (opt_style < 0.5)
    {
        // Latency pill: tint <50ms, alert 50..119ms, red >=120ms.
        float3 lat_col = opt_tint;
        if (net_has_lat > 0.5)
        {
            if (net_lat >= 120.0)      lat_col = float3(1.0, 0.24, 0.20);
            else if (net_lat >= 50.0)  lat_col = opt_alert;
        }
        float pill = wx_box(q, float2(264.0, 20.5), float2(25.0, 9.5), 9.5);
        color = wx_over(color, lat_col * 0.25, wx_fill(pill, soft));
        color = wx_over(color, lat_col * 0.78, wx_stroke(pill, 1.0, soft));

        float dot = wx_circle(q, float2(302.0, 20.5), 3.5);
        color = wx_over(color, dot_col, wx_fill(dot, soft) * beat);

        // Header and footer dividers.
        float top_rule = wx_segment(q, float2(18.0, 45.0), float2(302.0, 45.0));
        float bot_rule = wx_segment(q, float2(18.0, 127.0), float2(302.0, 127.0));
        color = wx_over(color, opt_tint, wx_fill(top_rule - 0.5, soft) * 0.30);
        color = wx_over(color, opt_tint, wx_fill(bot_rule - 0.5, soft) * 0.30);

        // Download and Upload bars scaled against speedtest capacity (floor 100 Mbps).
        float bar_x = 18.0;
        float bar_w = 284.0;
        float bar_h = 6.5;
        float bar_r = 3.25;

        float down_cap = max(net_st_down, 100.0);
        float rx_share = net_has_rx * saturate(net_rx / down_cap);
        float rx_track = wx_box(q, float2(bar_x + bar_w * 0.5, 74.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
        color = wx_over(color, opt_tint * 0.22, wx_fill(rx_track, soft));
        float rx_w = max(bar_w * rx_share, bar_h);
        float rx_fill = wx_box(q, float2(bar_x + rx_w * 0.5, 74.5), float2(rx_w * 0.5, bar_h * 0.5), bar_r);
        float rx_on = step(0.004, rx_share);
        color = wx_over(color, opt_tint, wx_fill(rx_fill, soft) * rx_on);
        color = wx_over(color, opt_tint, wx_glow(rx_fill, 5.0) * 0.16 * rx_on);

        float up_cap = max(net_st_up, 100.0);
        float tx_share = net_has_tx * saturate(net_tx / up_cap);
        float tx_track = wx_box(q, float2(bar_x + bar_w * 0.5, 111.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
        color = wx_over(color, opt_tint * 0.22, wx_fill(tx_track, soft));
        float tx_w = max(bar_w * tx_share, bar_h);
        float tx_fill = wx_box(q, float2(bar_x + tx_w * 0.5, 111.5), float2(tx_w * 0.5, bar_h * 0.5), bar_r);
        float3 tx_col = lerp(opt_tint, highlight, 0.50);
        float tx_on = step(0.004, tx_share);
        color = wx_over(color, tx_col, wx_fill(tx_fill, soft) * tx_on);
        color = wx_over(color, tx_col, wx_glow(tx_fill, 5.0) * 0.14 * tx_on);
    }
    else
    {
        float dot = wx_circle(q, float2(282.0, 20.0), 3.3);
        color = wx_over(color, dot_col, wx_fill(dot, soft) * beat);

        // Rolling three-minute graphs matched pixel-for-pixel to Network.
        float tens = opt_scale;
        float2 fixed_ = float2(0.1, 1000.0);
        float2 rx_range = tens > 0.5 ? fixed_ : float2(0.0, max(1.0, wx_past_high(past_rx) * 1.05));
        float2 tx_range = tens > 0.5 ? fixed_ : float2(0.0, max(1.0, wx_past_high(past_tx) * 1.05));

        color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 46.0), 1.0), soft) * (0.45 + 0.55 * net_has_rx));
        color = past(color, q, float4(134.0, 36.0, 108.0, 32.0), past_rx, rx_range, tens, opt_tint, soft);
        color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 90.0), -1.0), soft) * (0.45 + 0.55 * net_has_tx));
        color = past(color, q, float4(134.0, 80.0, 108.0, 32.0), past_tx, tx_range, tens, opt_tint, soft);
    }

    return color;
}
