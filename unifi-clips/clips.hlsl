// UniFi Clips: the camera live while an event that fits is going on, then
// the event's clip, looping. Either arrives as `wallpaper` while
// net_picture is 1. With no
// event that fits there is a quiet waiting screen.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(400.0, 250.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(card, soft) * opt_glass);

    // The picture fills the card; the labels are written over it.
    float2 centre = size * 0.5;
    float2 half_size = size * 0.5 - 6.0;
    float frame = wx_box(q, centre, half_size, 15.0);
    float inside = wx_fill(frame, soft);
    color = wx_over(color, float3(0.0, 0.0, 0.0), inside);

    if (net_picture > 0.5)
    {
        float2 scale = half_size * 2.0 / max(wallpaper_size, 1.0);
        float2 shown = wallpaper_size * max(scale.x, scale.y);
        float2 at = (q - centre) / shown + 0.5;
        float3 seen = wallpaper.SampleLevel(wallpaper_sampler, saturate(at), 0).rgb;
        // Shaded along the bottom, and along the top while live, so the
        // labels stay readable on any picture.
        seen *= 1.0 - 0.6 * smoothstep(196.0, 240.0, q.y);
        seen *= 1.0 - 0.5 * net_has_livecam * smoothstep(46.0, 8.0, q.y);
        color = wx_over(color, seen, inside);
    }
    else
    {
        // Waiting: slow rings widening from the middle, like a radar at rest.
        float away = length(q - float2(200.0, 112.0));
        for (int i = 0; i < 3; i++)
        {
            float phase = frac(time * 0.18 + i / 3.0);
            float ring = abs(away - (10.0 + phase * 62.0)) - 0.8;
            color = wx_over(color, opt_tint, wx_fill(ring, soft) * (1.0 - phase) * 0.55 * inside);
        }
        color = wx_over(color, opt_tint, wx_fill(wx_circle(q, float2(200.0, 112.0), 4.0), soft) * 0.8 * inside);
    }

    // Live: a red dot at the corner of the picture, pulsing.
    if (net_has_livecam > 0.5)
    {
        float dot = wx_circle(q, float2(25.0, 25.0), 4.0);
        color = wx_over(color, float3(1.0, 0.2, 0.15), wx_fill(dot, soft) * (0.65 + 0.35 * sin(time * 4.0)));
    }

    color = wx_over(color, opt_tint * (0.45 + lit), wx_stroke(frame, 1.0, soft) * 0.6);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
