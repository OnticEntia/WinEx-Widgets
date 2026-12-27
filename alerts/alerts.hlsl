// Alerts: a glass card listing what is calling for attention. The lines
// are text; the shader draws the card, a rule under the heading and a
// dot before each line in the colour of its alert.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(260.0, 170.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 16.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(card, soft) * opt_glass);

    float rule = wx_box(q, float2(130.0, 36.0), float2(114.0, 0.5), 0.0);
    color = wx_over(color, opt_tint, wx_fill(rule, soft) * 0.35);

    // A dot before each line, in the colour of its alert.
    for (int i = 0; i < 5; i++)
    {
        float dot = wx_circle(q, float2(22.0, 54.5 + i * 24.0), 3.2);
        color = wx_over(color, saturate(wx_alerts[i].rgb), wx_fill(dot, soft) * wx_alerts[i].w);
    }

    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
