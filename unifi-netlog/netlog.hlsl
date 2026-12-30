// UniFi Network Log: glass card matching unifi-log's 340x220 layout with a
// header rule, live dot, and row bullets (newest brighter) tinted on alarm.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(340.0, 220.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 16.0);
    float lit = wx_hover() * 0.35;
    float alert_on = max(wx_alert.w, step(0.5, net_crit + net_highs));
    float3 rim_col = lerp(opt_tint, wx_alert.w > 0.5 ? wx_alert.rgb : opt_alert, alert_on);
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);

    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot_top = wx_circle(q, float2(320.0, 19.0), 3.3);
    color = wx_over(color, (alert_on > 0.5 || live < 0.5) ? opt_alert : opt_tint, wx_fill(dot_top, soft) * beat);

    float rule = wx_box(q, float2(170.0, 36.0), float2(154.0, 0.5), 0.0);
    color = wx_over(color, opt_tint, wx_fill(rule, soft) * 0.35);

    float has[6] = { net_has_m0, net_has_m1, net_has_m2, net_has_m3, net_has_m4, net_has_m5 };
    [unroll]
    for (int i = 0; i < 6; i++)
    {
        float row_dot = wx_circle(q, float2(20.0, 53.5 + i * 27.0), 2.6);
        color = wx_over(color, rim_col, wx_fill(row_dot, soft) * has[i] * (i == 0 ? 1.0 : 0.45));
    }

    color = wx_over(color, rim_col * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
