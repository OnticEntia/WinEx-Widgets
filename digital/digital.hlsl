// Digital clock: a glass card whose words come from the text= lines in
// module.txt. The shader draws the card and a bar that fills once a minute.

float4 widget(float2 uv, float2 px)
{
    // Work in the widget's own units, the same ones the text lines use.
    float2 size = float2(340.0, 132.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float inside = wx_fill(card, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + accent * 0.05 * lit, inside * 0.74);
    color = wx_over(color, accent * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The seconds bar, with a mark above it every five seconds.
    float2 from = float2(26.0, 110.0);
    float2 to = float2(314.0, 110.0);
    float slot = clamp(floor((q.x - from.x) / 24.0 + 0.5), 0.0, 12.0);
    float mark_x = from.x + slot * 24.0;
    float mark = wx_segment(q, float2(mark_x, 99.0), float2(mark_x, 102.0));
    color = wx_over(color, highlight, wx_fill(mark - 0.6, soft) * 0.35);

    float2 head = lerp(from, to, clock.z / 60.0);
    color = wx_over(color, accent * 0.25, wx_fill(wx_segment(q, from, to) - 2.0, soft));
    color = wx_over(color, accent, wx_fill(wx_segment(q, from, head) - 2.0, soft));
    color = wx_over(color, lerp(accent, highlight, 0.4), wx_glow(length(q - head) - 2.0, 5.0) * 0.6 * inside);
    return color;
}
