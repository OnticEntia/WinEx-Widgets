// Volume: a glass card with a mute button and a bar for how loud Windows
// plays. The name of the device and the level are text= lines in
// module.txt, and its region= lines say what is pressed: this shader draws
// the card, the button and the bar where those lines put them.
//
// sys_level.y is the level, 0 to 1, and .w is 0 with nothing to play
// through; sys_muted.x is 1 while muted. hit_bar is 2 for as long as the
// bar is held, also when the mouse has left it.

// A loudspeaker about 14 across, its waves by how loud it is, or a cross.
float speaker(float2 d, float level, float muted)
{
    float body = min(wx_box(d, float2(-4.6, 0.0), float2(1.8, 2.4), 0.4), max(abs(d.y) - 2.0 - (d.x + 3.5) * 0.9, abs(d.x + 1.6) - 1.8));
    float far = length(d - float2(0.2, 0.0));
    // Only to the right, in a wedge.
    float wedge = (abs(d.y) - (d.x - 0.2) * 1.1) * 0.7;
    float first = max(abs(far - 3.4) - 0.6, wedge);
    float second = max(abs(far - 6.2) - 0.6, wedge);
    float waves = min(level > 0.005 ? first : 100.0, level > 0.5 ? second : 100.0);
    float cross_ = min(wx_segment(d, float2(2.2, -2.4), float2(7.0, 2.4)), wx_segment(d, float2(2.2, 2.4), float2(7.0, -2.4))) - 0.7;
    return min(body, muted > 0.5 ? cross_ : waves);
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 92.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float there = sys_level.w;
    float muted = sys_muted.x;
    // Muted, the bar still says how loud it will be, but faintly.
    float strong = there * lerp(1.0, 0.35, muted);

    // Clickable device header: subtle pill on hover + tiny output-swap arrows.
    if (there > 0.5)
    {
        float s_h = min(hit_switch, 1.0);
        float s_pill = wx_box(q, float2(118.0, 22.0), float2(102.0, 12.0), 8.0);
        color = wx_over(color, opt_tint, wx_fill(s_pill, soft) * (0.12 * s_h));
        float2 ac = float2(208.0, 22.0);
        float top_arr = min(wx_segment(q, ac + float2(-4.5, -2.5), ac + float2(4.5, -2.5)), min(wx_segment(q, ac + float2(4.5, -2.5), ac + float2(2.0, -4.6)), wx_segment(q, ac + float2(4.5, -2.5), ac + float2(2.0, -0.4)))) - 0.65;
        float bot_arr = min(wx_segment(q, ac + float2(4.5, 2.5), ac + float2(-4.5, 2.5)), min(wx_segment(q, ac + float2(-4.5, 2.5), ac + float2(-2.0, 0.4)), wx_segment(q, ac + float2(-4.5, 2.5), ac + float2(-2.0, 4.6)))) - 0.65;
        color = wx_over(color, opt_tint, wx_fill(min(top_arr, bot_arr), soft) * (0.45 + 0.5 * s_h));
    }

    // The button: a disc that lights under the mouse, more while pressed.
    float2 button = float2(32.0, 60.0);
    float disc = wx_circle(q, button, 14.0);
    color = wx_over(color, opt_tint, wx_fill(disc, soft) * there * (0.10 + 0.14 * hit_mute + 0.20 * muted));
    color = wx_over(color, opt_tint, wx_stroke(disc, 1.0, soft) * there * 0.35);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(speaker(q - button, sys_level.y, muted), soft) * lerp(0.2, 0.95, there));

    // The bar, along the whole of its region, and a knob that grows a
    // little under the mouse and more while it is held.
    float2 from = float2(62.0, 60.0);
    float2 to = float2(276.0, 60.0);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_segment(q, from, to) - 2.5, soft) * lerp(0.07, 0.14, there));
    if (there > 0.5)
    {
        float2 at = lerp(from, to, saturate(sys_level.y));
        float done = wx_segment(q, from, at) - 2.5;
        color = wx_over(color, opt_tint, wx_glow(done, 5.0) * 0.16 * strong);
        color = wx_over(color, opt_tint, wx_fill(done, soft) * strong);
        float knob = wx_circle(q, at, 5.5 + 1.2 * hit_bar);
        color = wx_over(color, opt_tint, wx_glow(knob, 6.0) * 0.2 * hit_bar);
        color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), float3(0.62, 0.62, 0.65), muted), wx_fill(knob, soft));
    }
    return color;
}
