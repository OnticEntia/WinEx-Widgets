// UniFi Events: the picture of the latest event on the left (it arrives as
// `wallpaper` while net_picture is 1), and what, where and when on the
// right, as text= lines in module.txt.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(420.0, 150.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);

    // The picture's place: 224 by 126, sixteen to nine.
    float2 centre = float2(124.0, 75.0);
    float2 half_size = float2(112.0, 63.0);
    float frame = wx_box(q, centre, half_size, 10.0);
    float inside = wx_fill(frame, soft);
    color = wx_over(color, float3(0.0, 0.0, 0.0), inside);

    if (net_picture > 0.5)
    {
        float2 scale = half_size * 2.0 / max(wallpaper_size, 1.0);
        float2 shown = wallpaper_size * max(scale.x, scale.y);
        float2 at = (q - centre) / shown + 0.5;
        float3 seen = wallpaper.SampleLevel(wallpaper_sampler, saturate(at), 0).rgb;
        color = wx_over(color, seen, inside);
    }
    else
    {
        // No picture (yet): a lens, breathing slowly.
        float beat = 0.45 + 0.25 * sin(time * 1.6);
        float lens = abs(wx_circle(q, centre, 20.0)) - 1.5;
        color = wx_over(color, opt_tint, wx_fill(lens, soft) * beat * inside);
        color = wx_over(color, opt_tint, wx_fill(wx_circle(q, centre, 7.0), soft) * beat * inside);
    }

    // A dot by the title: steady while the reading is live, blinking while not.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float blink = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(400.0, 20.0), 3.5);
    color = wx_over(color, opt_tint, wx_fill(dot, soft) * blink);

    // A hairline above the earlier event.
    float rule = wx_segment(q, float2(250.0, 122.0), float2(404.0, 122.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.3);

    color = wx_over(color, opt_tint * (0.45 + lit), wx_stroke(frame, 1.0, soft) * 0.6);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
