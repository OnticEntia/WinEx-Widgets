// Top bar: sleek floating Droptop-inspired status pill with miniature
// Prism Aperture home button, Library 4-dot icon, CPU/MEM micro-bars,
// centered time + date, inline media controls (wide mode), and volume.

float arrow(float2 q, float2 centre, float size, float way)
{
    float2 d = (q - centre) * float2(way, 1.0);
    return max(-d.x - size * 0.45, d.x * 0.5 + abs(d.y) * 0.87 - size * 0.25);
}

float speaker(float2 d, float level, float muted)
{
    float body = min(wx_box(d, float2(-3.8, 0.0), float2(1.4, 2.0), 0.35), max(abs(d.y) - 1.6 - (d.x + 2.8) * 0.85, abs(d.x + 1.4) - 1.5));
    float far = length(d - float2(0.2, 0.0));
    float wedge = (abs(d.y) - (d.x - 0.2) * 1.1) * 0.7;
    float w1 = max(abs(far - 2.9) - 0.55, wedge);
    float w2 = max(abs(far - 5.2) - 0.55, wedge);
    float waves = min(level > 0.005 ? w1 : 100.0, level > 0.5 ? w2 : 100.0);
    float cross_ = min(wx_segment(d, float2(1.8, -2.1), float2(5.8, 2.1)), wx_segment(d, float2(1.8, 2.1), float2(5.8, -2.1))) - 0.6;
    return min(body, muted > 0.5 ? cross_ : waves);
}

float4 widget(float2 uv, float2 px)
{
    bool compact = opt_compact > 0.5;
    float2 size = float2(compact ? 560.0 : 860.0, 44.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // Floating frosted glass pill.
    float pill = wx_box(q, size * 0.5, size * 0.5 - 2.0, 20.0);
    float lit = wx_hover() * 0.28;
    color = wx_over(color, float3(0.024, 0.026, 0.036) + opt_tint * 0.04 * lit, wx_fill(pill, soft) * opt_glass);
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.52) * (0.42 + lit), wx_stroke(pill, 1.3, soft));

    // Top specular glass highlight inside the pill rim.
    float top_line = wx_segment(q, float2(26.0, 3.0), float2(size.x - 26.0, 3.0)) - 0.45;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(top_line, soft) * 0.14);

    // Home button: miniature Prism Aperture mark -> Personalize.
    float2 home_c = float2(24.0, 22.0);
    float h_under = min(hit_home, 1.0);
    float h_disc = wx_circle(q, home_c, 12.0);
    color = wx_over(color, opt_tint, wx_fill(h_disc, soft) * (0.08 + 0.18 * h_under));
    float2 hd = q - home_c;
    float hr = length(hd);
    float ring_d = abs(hr - 6.8) - 1.3;
    float gap_d = abs(abs(hd.x) - abs(hd.y)) * 0.70710678 - 1.05;
    float ap_ring = max(ring_d, -gap_d);
    color = wx_over(color, opt_tint, wx_fill(ap_ring, soft) * (0.85 + 0.15 * h_under));
    float2 hq = float2(hd.x + hd.y, hd.y - hd.x) * 0.70710678;
    float core_d = wx_box(hq, float2(0.0, 0.0), float2(2.1, 2.1), 0.5);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(core_d, soft) * 0.96);

    // Library button: crisp 4-dot grid -> Library.
    float2 lib_c = float2(56.0, 22.0);
    float l_under = min(hit_lib, 1.0);
    color = wx_over(color, opt_tint, wx_fill(wx_circle(q, lib_c, 12.0), soft) * (0.14 * l_under));
    float grid_d = min(
        min(wx_box(q, lib_c + float2(-3.2, -3.2), float2(2.0, 2.0), 0.7), wx_box(q, lib_c + float2(3.2, -3.2), float2(2.0, 2.0), 0.7)),
        min(wx_box(q, lib_c + float2(-3.2,  3.2), float2(2.0, 2.0), 0.7), wx_box(q, lib_c + float2(3.2,  3.2), float2(2.0, 2.0), 0.7))
    );
    color = wx_over(color, lerp(float3(0.86, 0.88, 0.92), opt_tint, l_under), wx_fill(grid_d, soft));

    // Hairline dividers.
    float div_l = wx_segment(q, float2(76.0, 11.0), float2(76.0, 33.0)) - 0.5;
    float div_m = wx_segment(q, float2(230.0, 11.0), float2(230.0, 33.0)) - 0.5;
    float div_x_r = compact ? 424.0 : 714.0;
    float div_r = wx_segment(q, float2(div_x_r, 11.0), float2(div_x_r, 33.0)) - 0.5;
    float divs = min(min(div_l, div_m), div_r);
    if (!compact && opt_media > 0.5)
    {
        float div_med = wx_segment(q, float2(530.0, 11.0), float2(530.0, 33.0)) - 0.5;
        divs = min(divs, div_med);
    }
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(divs, soft) * 0.14);

    // Compact CPU & MEM micro-bars underneath their labels.
    float cpu_track = wx_segment(q, float2(86.0, 30.0), float2(144.0, 30.0)) - 1.8;
    float cpu_fill = wx_segment(q, float2(86.0, 30.0), lerp(float2(86.0, 30.0), float2(144.0, 30.0), saturate(stats.x))) - 1.8;
    float mem_track = wx_segment(q, float2(160.0, 30.0), float2(218.0, 30.0)) - 1.8;
    float mem_fill = wx_segment(q, float2(160.0, 30.0), lerp(float2(160.0, 30.0), float2(218.0, 30.0), saturate(stats.y))) - 1.8;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(min(cpu_track, mem_track), soft) * 0.12);
    color = wx_over(color, opt_tint, wx_fill(cpu_fill, soft));
    color = wx_over(color, lerp(opt_tint, opt_ink, 0.35), wx_fill(mem_fill, soft));

    // Inline media controls (wide mode only).
    if (!compact && opt_media > 0.5 && media_on > 0.5)
    {
        float2 p_c = float2(550.0, 22.0);
        float2 n_c = float2(574.0, 22.0);
        float p_disc = wx_circle(q, p_c, 10.5);
        float n_disc = wx_circle(q, n_c, 10.0);
        color = wx_over(color, opt_tint, wx_fill(p_disc, soft) * sys_toggle.w * (0.72 + 0.22 * min(hit_play, 1.0)));
        color = wx_over(color, opt_tint, wx_fill(n_disc, soft) * sys_next.w * (0.16 * min(hit_next, 1.0)));
        float go_s = arrow(q, p_c + float2(0.8, 0.0), 8.5, 1.0);
        float pause_s = min(wx_box(q, p_c - float2(2.2, 0.0), float2(1.1, 3.6), 0.35), wx_box(q, p_c + float2(2.2, 0.0), float2(1.1, 3.6), 0.35));
        float next_s = min(arrow(q, n_c - float2(1.0, 0.0), 7.5, 1.0), wx_box(q, n_c + float2(3.2, 0.0), float2(0.8, 3.4), 0.35));
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(media_playing > 0.5 ? pause_s : go_s, soft) * lerp(0.25, 0.96, sys_toggle.w));
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(next_s, soft) * lerp(0.22, 0.92, sys_next.w));
    }

    // Volume icon + horizontal slider.
    float there = sys_level.w;
    float muted = sys_muted.x;
    float strong = there * lerp(1.0, 0.35, muted);
    float2 m_c = float2(compact ? 442.0 : 736.0, 22.0);
    float m_hit = compact ? hit_mute_c : hit_mute;
    float v_hit = compact ? hit_vol_c : hit_vol;
    float2 v_from = float2(compact ? 460.0 : 754.0, 22.0);
    float2 v_to = float2(compact ? 510.0 : 808.0, 22.0);

    float m_disc = wx_circle(q, m_c, 11.0);
    color = wx_over(color, opt_tint, wx_fill(m_disc, soft) * there * (0.06 + 0.16 * min(m_hit, 1.0) + 0.18 * muted));
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(speaker(q - m_c, sys_level.y, muted), soft) * lerp(0.25, 0.95, there));

    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_segment(q, v_from, v_to) - 2.0, soft) * lerp(0.08, 0.15, there));
    if (there > 0.5)
    {
        float2 at = lerp(v_from, v_to, saturate(sys_level.y));
        float done = wx_segment(q, v_from, at) - 2.0;
        color = wx_over(color, opt_tint, wx_fill(done, soft) * strong);
        float knob = wx_circle(q, at, 4.4 + 0.9 * v_hit);
        color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), float3(0.65, 0.65, 0.68), muted), wx_fill(knob, soft));
    }

    // Subtle accent hover pill behind the clickable volume readout (switches output device).
    float o_hit = compact ? min(hit_out_c, 1.0) : min(hit_out, 1.0);
    float2 o_c = float2(compact ? 533.0 : 832.0, 22.0);
    float o_pill = wx_box(q, o_c, float2(compact ? 19.0 : 20.0, 11.0), 8.0);
    color = wx_over(color, opt_tint, wx_fill(o_pill, soft) * there * (0.18 * o_hit));

    return color;
}
