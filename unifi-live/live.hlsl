// UniFi Live: the camera's video fills the card. Each picture of the stream
// arrives as `wallpaper` while net_picture is 1.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(400.0, 250.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(card, soft) * opt_glass);

    // The picture's place: 376 by 211.5, sixteen to nine, above the label.
    float2 centre = float2(200.0, 110.0);
    float2 half_size = float2(188.0, 98.0);
    float frame = wx_box(q, centre, half_size, 10.0);
    float inside = wx_fill(frame, soft);
    color = wx_over(color, float3(0.0, 0.0, 0.0), inside);

    if (net_picture > 0.5)
    {
        float2 scale = half_size * 2.0 / max(wallpaper_size, 1.0);
        float fitted = opt_fit > 0.5 ? min(scale.x, scale.y) : max(scale.x, scale.y);
        float2 shown = wallpaper_size * fitted;
        float2 at = (q - centre) / shown + 0.5;
        float within = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
        float3 seen = wallpaper.SampleLevel(wallpaper_sampler, saturate(at), 0).rgb;
        color = wx_over(color, seen, inside * within);
    }
    else
    {
        // Nothing playing (yet): a lens, breathing slowly.
        float beat = 0.45 + 0.25 * sin(time * 1.6);
        float lens = abs(wx_circle(q, centre, 22.0)) - 1.5;
        color = wx_over(color, opt_tint, wx_fill(lens, soft) * beat * inside);
        color = wx_over(color, opt_tint, wx_fill(wx_circle(q, centre, 8.0), soft) * beat * inside);
    }

    // A dot by the state: steady while pictures come, slow blink while not.
    float blink = net_picture > 0.5 ? 1.0 : 0.3 + 0.3 * sin(time * 2.0);
    float dot = wx_circle(q, float2(388.0, 229.0), 3.0);
    color = wx_over(color, net_picture > 0.5 ? float3(1.0, 0.25, 0.2) : opt_tint, wx_fill(dot, soft) * blink);

    color = wx_over(color, opt_tint * (0.45 + lit), wx_stroke(frame, 1.0, soft) * 0.6);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
