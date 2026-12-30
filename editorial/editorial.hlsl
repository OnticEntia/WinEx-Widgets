// Editorial clock: borderless minimalist hero clock. Draws no hard card
// box — only a soft elliptical readability scrim, an optional ambient
// halo, a tapered accent divider with a glowing center diamond, and a
// whisper-thin hover frame so the wallpaper breathes around the type.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(520.0, 196.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // Ultra-soft feathered elliptical scrim for legibility over bright wallpapers.
    float2 ep = (q - float2(260.0, 98.0)) / float2(248.0, 88.0);
    float ed = length(ep);
    float scrim = smoothstep(1.05, 0.08, ed);
    color = wx_over(color, float3(0.01, 0.01, 0.02), scrim * scrim * opt_shadow);

    // Optional ambient accent halo behind the weekday/time block.
    if (opt_style > 0.5)
    {
        float breath = 0.5 + 0.5 * sin(time * 0.65);
        float halo = exp(-dot(ep * float2(1.0, 1.35), ep * float2(1.0, 1.35)) * 2.2);
        color = wx_over(color, opt_tint, halo * (0.20 + 0.06 * breath));
    }

    // Crisp tapered horizontal accent rule with a tiny glowing center diamond.
    if (opt_rule > 0.5)
    {
        float rule_y = 110.0;
        float half_w = 118.0;
        float t = saturate(1.0 - abs(q.x - 260.0) / half_w);
        float taper = t * t;
        float rule_line = wx_fill(abs(q.y - rule_y) - 0.55, soft) * taper;
        float glow = exp(-abs(q.y - rule_y) * 0.24) * taper * 0.26;
        color = wx_over(color, opt_tint, rule_line * 0.72 + glow);

        float2 dp = q - float2(260.0, rule_y);
        float2 rq = float2(dp.x + dp.y, dp.y - dp.x) * 0.70710678;
        float diamond = wx_box(rq, float2(0.0, 0.0), float2(2.6, 2.6), 0.4);
        color = wx_over(color, opt_tint, wx_glow(diamond, 5.0) * 0.28);
        color = wx_over(color, lerp(opt_tint, float3(1.0, 1.0, 1.0), 0.45), wx_fill(diamond, soft) * 0.95);
    }

    // Subtle hover frame so dragging or Ctrl+clicking feels grounded.
    float lit = wx_hover();
    if (lit > 0.01)
    {
        float frame = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
        color = wx_over(color, opt_tint, wx_stroke(frame, 1.2, soft) * lit * 0.28);
    }
    return color;
}
