// UniFi Camera: the picture the module fetched from one camera, in a glass
// frame. The picture arrives as `wallpaper` while net_picture is 1; the
// camera's name and the status are text= lines in module.txt.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(400.0, 262.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);

    // The picture's place: 384 by 216, sixteen to nine.
    float2 centre = float2(200.0, 116.0);
    float2 half_size = float2(192.0, 108.0);
    float frame = wx_box(q, centre, half_size, 12.0);
    float inside = wx_fill(frame, soft);
    color = wx_over(color, float3(0.0, 0.0, 0.0), inside);

    if (net_picture > 0.5)
    {
        // Fill the frame (cutting what does not fit) or show all of it.
        float2 box = half_size * 2.0;
        float2 scale = box / max(wallpaper_size, 1.0);
        float s = opt_fit < 0.5 ? max(scale.x, scale.y) : min(scale.x, scale.y);
        float2 shown = wallpaper_size * s;
        float2 at = (q - centre) / shown + 0.5;
        float within = step(0.0, at.x) * step(at.x, 1.0) * step(0.0, at.y) * step(at.y, 1.0);
        float3 seen = wallpaper.SampleLevel(wallpaper_sampler, saturate(at), 0).rgb;
        color = wx_over(color, seen, inside * within);
    }
    else
    {
        // No picture yet: a lens, breathing slowly.
        float beat = 0.45 + 0.25 * sin(time * 1.6);
        float lens = abs(wx_circle(q, centre, 26.0)) - 1.5;
        color = wx_over(color, opt_tint, wx_fill(lens, soft) * beat * inside);
        color = wx_over(color, opt_tint, wx_fill(wx_circle(q, centre, 9.0), soft) * beat * inside);
    }

    // A dot in the picture's corner: steady while live, blinking while not.
    float live = step(1.5, net_state) * step(net_state, 2.5) * net_picture;
    float blink = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(376.0, 24.0), 4.0);
    color = wx_over(color, float3(0.0, 0.0, 0.0), wx_fill(dot - 2.0, soft) * 0.45 * live);
    color = wx_over(color, live > 0.5 ? float3(0.95, 0.15, 0.15) : opt_tint, wx_fill(dot, soft) * blink);

    color = wx_over(color, opt_tint * (0.45 + lit), wx_stroke(frame, 1.0, soft) * 0.6);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));
    return color;
}
