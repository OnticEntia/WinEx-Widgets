// Network: a glass card showing download and upload speeds in either
// two-minute sparkline graphs (300x130) or UniFi WAN-matched horizontal
// bars (320x168). Readings come from sys_down/sys_up (.x in MB/s, .w known)
// and past_down/past_up histories.

// An arrow in a box about 12 across, pointing down (way 1) or up (way -1).
float arrow(float2 q, float2 at, float way)
{
    float2 a = q - at;
    a.y *= way;
    float stem = wx_segment(a, float2(0.0, -5.0), float2(0.0, 3.0)) - 1.0;
    float head = min(wx_segment(a, float2(-4.0, 0.5), float2(0.0, 5.0)), wx_segment(a, float2(4.0, 0.5), float2(0.0, 5.0))) - 1.0;
    return min(stem, head);
}

// One line's graph with the foot it stands on, and a dot at the present.
float4 past(float4 color, float2 q, float4 box, float which, float2 range, float tens, float3 paint, float soft)
{
    float foot = wx_segment(q, float2(box.x, box.y + box.w), box.xy + box.zw) - 0.5;
    color = wx_over(color, paint, wx_fill(foot, soft) * 0.22);
    color = wx_graph(color, q, box, which, range, tens, paint, soft);
    if (wx_past_known(which, 1.0) > 0.5)
    {
        float share = wx_graph_share(wx_past(which, 1.0), range.x, range.y, tens);
        float dot_ = wx_circle(q, box.xy + float2(box.z, box.w * (1.0 - share)), 2.4);
        color = wx_over(color, paint, wx_glow(dot_, 3.0) * 0.3);
        color = wx_over(color, paint, wx_fill(dot_, soft));
    }
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = wx_units.xy;
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Each graph goes by its own highest value, since most lines send far
    // less than they receive, and never by less than 0.1 MB/s, so that a
    // quiet line stays low; or both by a step for each tenfold from 0.01
    // to 1000 MB/s.
    float tens = opt_scale;
    float2 fixed_ = float2(0.01, 1000.0);
    float2 down = tens > 0.5 ? fixed_ : float2(0.0, max(0.1, wx_past_high(past_down) * 1.05));
    float2 up = tens > 0.5 ? fixed_ : float2(0.0, max(0.1, wx_past_high(past_up) * 1.05));

    if (opt_style < 0.5)
    {
        color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 46.0), 1.0), soft) * (0.45 + 0.55 * sys_down.w));
        color = past(color, q, float4(134.0, 36.0, 108.0, 32.0), past_down, down, tens, opt_tint, soft);
        color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 90.0), -1.0), soft) * (0.45 + 0.55 * sys_up.w));
        color = past(color, q, float4(134.0, 80.0, 108.0, 32.0), past_up, up, tens, opt_tint, soft);
    }
    else
    {
        // Live dot matched to UniFi WAN's bars layout.
        float live = sys_down.w;
        float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
        float dot = wx_circle(q, float2(302.0, 20.5), 3.5);
        color = wx_over(color, opt_tint * (live > 0.5 ? 1.0 : 0.65), wx_fill(dot, soft) * beat);

        // Header and footer dividers.
        float top_rule = wx_segment(q, float2(18.0, 45.0), float2(302.0, 45.0));
        float bot_rule = wx_segment(q, float2(18.0, 127.0), float2(302.0, 127.0));
        color = wx_over(color, opt_tint, wx_fill(top_rule - 0.5, soft) * 0.30);
        color = wx_over(color, opt_tint, wx_fill(bot_rule - 0.5, soft) * 0.30);

        float bar_x = 18.0;
        float bar_w = 284.0;
        float bar_h = 6.5;
        float bar_r = 3.25;

        float down_share = sys_down.w * saturate(wx_graph_share(sys_down.x, down.x, down.y, tens));
        float down_track = wx_box(q, float2(bar_x + bar_w * 0.5, 74.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
        color = wx_over(color, opt_tint * 0.22, wx_fill(down_track, soft));
        float down_w = max(bar_w * down_share, bar_h);
        float down_fill = wx_box(q, float2(bar_x + down_w * 0.5, 74.5), float2(down_w * 0.5, bar_h * 0.5), bar_r);
        float down_on = step(0.004, down_share);
        color = wx_over(color, opt_tint, wx_fill(down_fill, soft) * down_on);
        color = wx_over(color, opt_tint, wx_glow(down_fill, 5.0) * 0.16 * down_on);

        float up_share = sys_up.w * saturate(wx_graph_share(sys_up.x, up.x, up.y, tens));
        float up_track = wx_box(q, float2(bar_x + bar_w * 0.5, 111.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
        color = wx_over(color, opt_tint * 0.22, wx_fill(up_track, soft));
        float up_w = max(bar_w * up_share, bar_h);
        float up_fill = wx_box(q, float2(bar_x + up_w * 0.5, 111.5), float2(up_w * 0.5, bar_h * 0.5), bar_r);
        float3 up_col = lerp(opt_tint, highlight, 0.50);
        float up_on = step(0.004, up_share);
        color = wx_over(color, up_col, wx_fill(up_fill, soft) * up_on);
        color = wx_over(color, up_col, wx_glow(up_fill, 5.0) * 0.14 * up_on);
    }

    return color;
}
