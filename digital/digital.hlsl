// Digital clock: a glass card whose words come from the text= lines in
// module.txt. The shader draws the card and a bar that fills once a minute
// (or once an hour or a day: opt_bar).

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
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // opt_bar is the place of the choice: 0 a minute, 1 an hour, 2 a day,
    // 3 no bar at all.
    float amount = opt_bar < 0.5 ? clock.z / 60.0 : (opt_bar < 1.5 ? clock.y / 60.0 : clock.x / 24.0);
    float shown = opt_bar < 2.5 ? 1.0 : 0.0;

    // The bar, with twelve marks above it: every five seconds, five
    // minutes or two hours.
    float2 from = float2(26.0, 110.0);
    float2 to = float2(314.0, 110.0);
    float slot = clamp(floor((q.x - from.x) / 24.0 + 0.5), 0.0, 12.0);
    float mark_x = from.x + slot * 24.0;
    float mark = wx_segment(q, float2(mark_x, 99.0), float2(mark_x, 102.0));
    color = wx_over(color, highlight, wx_fill(mark - 0.6, soft) * 0.35 * opt_marks * shown);

    float2 head = lerp(from, to, saturate(amount));
    color = wx_over(color, opt_tint * 0.25, wx_fill(wx_segment(q, from, to) - 2.0, soft) * shown);
    color = wx_over(color, opt_tint, wx_fill(wx_segment(q, from, head) - 2.0, soft) * shown);
    color = wx_over(color, lerp(opt_tint, highlight, 0.4), wx_glow(length(q - head) - 2.0, 5.0) * 0.6 * inside * shown);
    return color;
}
