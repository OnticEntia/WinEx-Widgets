// UniFi Event Log: a glass card with a row for each of the latest events.
// The words are text lines; the shader draws the card, a rule under the
// heading and a dot before each row that has an event (the newest brighter).

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(340.0, 220.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 16.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(card, soft) * opt_glass);

    float rule = wx_box(q, float2(170.0, 36.0), float2(154.0, 0.5), 0.0);
    color = wx_over(color, opt_tint, wx_fill(rule, soft) * 0.35);

    float has[6] = { net_has_w0, net_has_w1, net_has_w2, net_has_w3, net_has_w4, net_has_w5 };
    for (int i = 0; i < 6; i++)
    {
        float dot = wx_circle(q, float2(20.0, 54.5 + i * 27.0), 2.6);
        color = wx_over(color, opt_tint, wx_fill(dot, soft) * has[i] * (i == 0 ? 1.0 : 0.45));
    }

    // The rim takes the colour of an alert while one holds.
    color = wx_over(color, lerp(opt_tint, wx_alert.rgb, wx_alert.w) * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
