// System card: one glass card with four pages. The tabs along the top are
// regions in module.txt that set the option `page`; the words of a page
// are text= lines there that wait on it. This shader draws the card, a
// line under the open tab, and the graph of the page.
//
// opt_page is 0 to 3, and opt_page_since how many seconds ago it changed:
// the graph of the new page fades in.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 160.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The tabs: lit under the mouse, a line under the open one.
    int page = (int)opt_page;
    float hits[4] = { hit_tab1, hit_tab2, hit_tab3, hit_tab4 };
    for (int i = 0; i < 4; i++)
    {
        float2 centre = float2(48.0 + 68.0 * i, 23.0);
        color = wx_over(color, opt_tint, wx_fill(wx_box(q, centre, float2(32.0, 11.0), 7.0), soft) * 0.12 * hits[i]);
        if (i == page)
            color = wx_over(color, opt_tint, wx_fill(wx_segment(q, centre + float2(-14.0, 13.0), centre + float2(14.0, 13.0)) - 0.8, soft));
    }

    // The graph of the page: shares go from 0 to 100, the network by the
    // highest it has been in the time shown, never less than 0.1 MB/s.
    float pasts[4] = { past_cpu, past_share, past_down, past_gpu };
    float which = pasts[page];
    float2 range = float2(0.0, page == 2 ? max(0.1, wx_past_high(which) * 1.05) : 100.0);
    float4 box = float4(20.0, 92.0, 260.0, 50.0);
    float shown = smoothstep(0.0, 0.25, opt_page_since);
    float foot = wx_segment(q, float2(box.x, box.y + box.w), box.xy + box.zw) - 0.5;
    color = wx_over(color, opt_tint, wx_fill(foot, soft) * 0.22);
    float4 with = wx_graph(color, q, box, which, range, 0.0, opt_tint, soft);
    if (wx_past_known(which, 1.0) > 0.5)
    {
        float share = wx_graph_share(wx_past(which, 1.0), range.x, range.y, 0.0);
        float dot_ = wx_circle(q, box.xy + float2(box.z, box.w * (1.0 - share)), 2.4);
        with = wx_over(with, opt_tint, wx_glow(dot_, 3.0) * 0.3);
        with = wx_over(with, opt_tint, wx_fill(dot_, soft));
    }
    return lerp(color, with, shown);
}
