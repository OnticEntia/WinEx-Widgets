// Date: a glass card. The words come from the text= lines in module.txt;
// this shader only draws what is behind them.

float4 widget(float2 uv, float2 px)
{
    float soft = 1.5 / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // Dark glass with a thin rim, a little brighter while the mouse is on it.
    float card = wx_box(uv, float2(0.5, 0.5), float2(0.47, 0.47), 0.09);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + accent * 0.05 * lit, wx_fill(card, soft) * 0.74);
    color = wx_over(color, accent * (0.55 + lit), wx_stroke(card, 0.008, soft));

    // A hairline between the day and the month, drawn from the middle out.
    float rule = wx_segment(uv, float2(0.26, 0.745), float2(0.74, 0.745));
    color = wx_over(color, accent, wx_fill(rule - 0.003, soft) * 0.8);
    return color;
}
