// UniFi Switch Ports: adaptive port matrix colour-coded by negotiated speed,
// using up to 24 ports (even top, odd bottom like a physical UniFi switch).

float3 speed_colour(float mbps)
{
    if (mbps >= 10000.0) return float3(0.94, 0.96, 1.0);
    if (mbps >= 1001.0)  return float3(0.22, 0.72, 1.0);
    if (mbps >= 101.0)   return float3(0.18, 0.82, 0.50);
    return float3(1.0, 0.69, 0.125); // #FFB020 for 10/100M
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(340.0, 154.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    float3 rim_col = lerp(opt_tint, wx_alert.rgb, wx_alert.w);
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, rim_col * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Live dot by the header.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(320.0, 21.0), 3.5);
    color = wx_over(color, (wx_alert.w > 0.5 || live < 0.5) ? opt_alert : opt_tint, wx_fill(dot, soft) * beat);

    // Header and legend rules.
    float top_rule = wx_segment(q, float2(18.0, 48.0), float2(322.0, 48.0));
    float bot_rule = wx_segment(q, float2(18.0, 121.0), float2(322.0, 121.0));
    color = wx_over(color, opt_tint, wx_fill(top_rule - 0.5, soft) * 0.30);
    color = wx_over(color, opt_tint, wx_fill(bot_rule - 0.5, soft) * 0.30);

    float speeds[24] = {
        net_p0,  net_p1,  net_p2,  net_p3,  net_p4,  net_p5,
        net_p6,  net_p7,  net_p8,  net_p9,  net_p10, net_p11,
        net_p12, net_p13, net_p14, net_p15, net_p16, net_p17,
        net_p18, net_p19, net_p20, net_p21, net_p22, net_p23
    };
    float has_p[24] = {
        net_has_p0,  net_has_p1,  net_has_p2,  net_has_p3,  net_has_p4,  net_has_p5,
        net_has_p6,  net_has_p7,  net_has_p8,  net_has_p9,  net_has_p10, net_has_p11,
        net_has_p12, net_has_p13, net_has_p14, net_has_p15, net_has_p16, net_has_p17,
        net_has_p18, net_has_p19, net_has_p20, net_has_p21, net_has_p22, net_has_p23
    };

    int total = (int)clamp(net_ports, 0.0, 24.0);
    if (total < 1 && net_has_ports < 0.5) total = 0;

    int rows = total > 8 ? 2 : 1;
    int cols = total > 16 ? 12 : (total > 8 ? 8 : max(total, 1));
    float area_x = 18.0;
    float area_w = 304.0;
    float pitch_x = area_w / (float)cols;
    float jack_w = total > 16 ? 19.0 : (total > 8 ? 28.0 : min(pitch_x - 8.0, 28.0));
    float jack_h = rows == 2 ? 19.0 : 24.0;

    [unroll]
    for (int i = 0; i < 24; i++)
    {
        if (i < total)
        {
            int row = rows == 2 ? (i & 1) : 0;
            int col = rows == 2 ? (i / 2) : i;
            float cx = area_x + ((float)col + 0.5) * pitch_x;
            float cy = rows == 2 ? (row == 0 ? 71.0 : 98.0) : 84.5;

            float d = wx_box(q, float2(cx, cy), float2(jack_w * 0.5, jack_h * 0.5), 3.6);
            float up = has_p[i] * step(0.5, speeds[i]);
            if (up > 0.5)
            {
                float3 pc = speed_colour(speeds[i]);
                color = wx_over(color, pc * 0.90, wx_fill(d, soft) * 0.92);
                color = wx_over(color, pc, wx_glow(d, 4.0) * 0.14);
                // Tiny recessed tab notch along bottom edge for an RJ45 look.
                float notch = wx_box(q, float2(cx, cy + jack_h * 0.5 - 2.2), float2(jack_w * 0.22, 1.4), 0.6);
                color = wx_over(color, float3(0.03, 0.04, 0.05), wx_fill(notch, soft) * 0.55);
            }
            else
            {
                color = wx_over(color, opt_tint * 0.12, wx_fill(d, soft) * 0.55);
                color = wx_over(color, float3(0.45, 0.50, 0.58) * 0.55, wx_stroke(d, 1.0, soft));
            }
        }
    }

    // Legend dots along the bottom bar.
    color = wx_over(color, float3(1.0, 0.69, 0.125),     wx_fill(wx_circle(q, float2(24.0, 134.5), 3.0), soft));
    color = wx_over(color, float3(0.18, 0.82, 0.50),     wx_fill(wx_circle(q, float2(82.0, 134.5), 3.0), soft));
    color = wx_over(color, float3(0.22, 0.72, 1.0),      wx_fill(wx_circle(q, float2(124.0, 134.5), 3.0), soft));
    color = wx_over(color, float3(0.94, 0.96, 1.0),      wx_fill(wx_circle(q, float2(174.0, 134.5), 3.0), soft));
    color = wx_over(color, float3(0.45, 0.50, 0.58) * 0.65, wx_stroke(wx_circle(q, float2(222.0, 134.5), 3.0), 1.1, soft));

    return color;
}
