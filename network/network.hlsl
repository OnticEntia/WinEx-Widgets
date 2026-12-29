// Network: a glass card with two graphs, one for what comes in and one for
// what goes out, over the last two minutes. The speeds are text= lines in
// module.txt; this shader draws the card, an arrow for each line, and
// behind each speed its graph, the present at the right.
//
// What it knows comes from the readings module.txt names: sys_down and
// sys_up, each with .x the speed in MB/s and .w 1 once it is known; and from
// its history lines, past_down and past_up. A graph is drawn where its
// history is known: it grows in from the right after a start, and has a gap
// where the machine slept.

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
    float2 size = float2(300.0, 130.0);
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

    color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 46.0), 1.0), soft) * (0.45 + 0.55 * sys_down.w));
    color = past(color, q, float4(134.0, 36.0, 108.0, 32.0), past_down, down, tens, opt_tint, soft);
    color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 90.0), -1.0), soft) * (0.45 + 0.55 * sys_up.w));
    color = past(color, q, float4(134.0, 80.0, 108.0, 32.0), past_up, up, tens, opt_tint, soft);
    return color;
}
