// Sticky note: frosted obsidian card with accent top edge strip, crisp
// header divider, and Edit pill opening WinEx's multiline Notes editor.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(296.0, 214.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 2.5, 16.0);
    float lit = wx_hover() * 0.28;
    color = wx_over(color, float3(0.022, 0.024, 0.034) + opt_tint * 0.04 * lit, wx_fill(card, soft) * opt_glass);

    // Subtle accent edge bar along the top header.
    float top_bar = wx_box(q, float2(size.x * 0.5, 4.0), float2(size.x * 0.5 - 24.0, 1.5), 1.5);
    color = wx_over(color, opt_tint, wx_fill(top_bar, soft) * 0.72 * wx_fill(card, soft));

    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.55) * (0.34 + lit * 0.75), wx_stroke(card, 1.3, soft));

    // Hairline header divider.
    float rule = wx_segment(q, float2(18.0, 42.0), float2(size.x - 18.0, 42.0)) - 0.5;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(rule, soft) * 0.14);

    // Edit button pill at (257, 24).
    float edit_pill = wx_box(q, float2(257.0, 24.0), float2(25.0, 12.0), 8.0);
    float e_h = min(hit_edit, 1.0);
    color = wx_over(color, opt_tint, wx_fill(edit_pill, soft) * (0.14 + 0.24 * e_h));
    color = wx_over(color, opt_tint, wx_stroke(edit_pill, 1.0, soft) * (0.35 + 0.45 * e_h));

    return color;
}
