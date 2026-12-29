// Network: a glass card with two lines, one for what comes in and one for
// what goes out. The speeds are text= lines in module.txt; this shader
// draws the card, an arrow for each line, and under each a track with
// dashes running along it: the busier the line, the more of the track is
// lit and the faster the dashes run.
//
// What it knows comes from the readings module.txt names: sys_down and
// sys_up, each with .x the speed in MB/s and .w 1 once it is known. A track
// is lit by the speed itself on a fixed scale, a step for each tenfold from
// 10 KB/s to 1 GB/s, so the same speed always lights it as far. It shows this moment only: a
// shader keeps nothing of what went before.

// An arrow in a box about 12 across, pointing down (way 1) or up (way -1).
float arrow(float2 q, float2 at, float way)
{
    float2 a = q - at;
    a.y *= way;
    float stem = wx_segment(a, float2(0.0, -5.0), float2(0.0, 3.0)) - 1.0;
    float head = min(wx_segment(a, float2(-4.0, 0.5), float2(0.0, 5.0)), wx_segment(a, float2(4.0, 0.5), float2(0.0, 5.0))) - 1.0;
    return min(stem, head);
}

// One line's track, from `from` to `to`, lit for `share` of its length.
// Dashes run along the lit part, towards `to` when way is 1.
float4 flow(float4 color, float2 q, float2 from, float2 to, float share, float way, float3 paint, float soft)
{
    float track = wx_segment(q, from, to) - 2.0;
    color = wx_over(color, paint, wx_fill(track, soft) * 0.18);
    if (share > 0.004)
    {
        float2 end = lerp(from, to, share);
        float lit = wx_segment(q, from, end) - 2.0;
        // Dashes 14 units apart; they cross the card in about a second
        // on a line at its fastest, and creep on a quiet one.
        float run = (q.x - from.x) * way - time * (10.0 + 220.0 * share);
        float dash = 0.55 + 0.45 * sin(run * WX_TAU / 14.0);
        color = wx_over(color, paint, wx_fill(lit, soft) * dash);
        color = wx_over(color, paint, wx_glow(lit, 5.0) * 0.16 * share);
        color = wx_over(color, paint, wx_fill(wx_circle(q, end, 3.2), soft));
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

    // 0.01 MB/s is the empty end and 1000 MB/s the full one.
    float down = saturate((log10(max(sys_down.x, 0.01)) + 2.0) / 5.0) * sys_down.w;
    float up = saturate((log10(max(sys_up.x, 0.01)) + 2.0) / 5.0) * sys_up.w;

    // What comes in: its dashes run towards the arrow. What goes out:
    // away from it.
    color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 46.0), 1.0), soft) * (0.45 + 0.55 * sys_down.w));
    color = flow(color, q, float2(44.0, 64.0), float2(278.0, 64.0), down, -1.0, opt_tint, soft);
    color = wx_over(color, opt_tint, wx_fill(arrow(q, float2(28.0, 90.0), -1.0), soft) * (0.45 + 0.55 * sys_up.w));
    color = flow(color, q, float2(44.0, 108.0), float2(278.0, 108.0), up, 1.0, opt_tint, soft);
    return color;
}
