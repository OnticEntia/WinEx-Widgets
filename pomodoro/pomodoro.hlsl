// Focus timer: interactive Pomodoro / Break / Stopwatch widget with a
// glowing progress ring, mode switcher pill, and Start/Pause/Reset buttons.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(220.0, 252.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 2.5, 18.0);
    float lit = wx_hover() * 0.30;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.62) * (0.36 + lit * 0.8), wx_stroke(card, 1.4, soft));

    float running = sys_state.x;
    float paused = sys_state.y;
    float done = sys_state.z;
    float active = saturate(running + paused + done);

    // Top mode switcher pill.
    float mode_pill = wx_box(q, float2(110.0, 26.0), float2(55.0, 12.0), 12.0);
    float m_h = min(hit_mode, 1.0);
    color = wx_over(color, opt_tint, wx_fill(mode_pill, soft) * (0.12 + 0.16 * m_h));
    color = wx_over(color, opt_tint, wx_stroke(mode_pill, 1.0, soft) * (0.35 + 0.4 * m_h));

    // Center progress ring.
    float2 rc = float2(110.0, 120.0);
    float radius = 60.0;
    float track = abs(length(q - rc) - radius) - 2.5;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(track, soft) * 0.11);

    // 12 subtle dial ticks around the outer bezel.
    float2 d = q - rc;
    float dr = length(d);
    float tick_rad = abs(dr - 70.0) - 2.0;
    float ang = atan2(d.y, d.x);
    float tick = smoothstep(0.96, 0.99, abs(cos(ang * 6.0))) * wx_fill(tick_rad, soft);
    color = wx_over(color, float3(1.0, 1.0, 1.0), tick * 0.16);

    float ring_share = (active > 0.5) ? saturate(sys_left.y) : 1.0;
    float pulse = (done > 0.5) ? (0.55 + 0.45 * sin(time * 5.0)) : 1.0;
    if (ring_share > 0.002)
    {
        float arc = wx_arc(q, rc, radius, ring_share) - 2.8;
        float3 ring_col = lerp(opt_tint, opt_ink, 0.18 * running);
        color = wx_over(color, ring_col, wx_glow(arc, 9.0) * (0.24 + 0.14 * running) * pulse);
        color = wx_over(color, ring_col, wx_fill(arc, soft) * lerp(0.75, 1.0, active) * pulse);
    }

    // Subtle hover wash inside the ring when ready to click/toggle.
    color = wx_over(color, opt_tint, wx_fill(wx_circle(q, rc, 52.0), soft) * 0.06 * min(hit_ring, 1.0));

    // Bottom Start / Pause pill.
    float play_pill = wx_box(q, float2(76.0, 222.0), float2(56.0, 16.0), 10.0);
    float p_h = min(hit_play, 1.0);
    color = wx_over(color, opt_tint, wx_fill(play_pill, soft) * lerp(0.45 + 0.28 * p_h, 0.85 + 0.15 * p_h, running));
    color = wx_over(color, lerp(opt_tint, opt_ink, 0.25), wx_stroke(play_pill, 1.1, soft) * (0.55 + 0.35 * p_h));

    // Bottom Reset pill.
    float reset_pill = wx_box(q, float2(170.0, 222.0), float2(30.0, 16.0), 10.0);
    float r_h = min(hit_reset, 1.0);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(reset_pill, soft) * (0.08 + 0.12 * r_h));
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, r_h), wx_stroke(reset_pill, 1.0, soft) * (0.20 + 0.32 * r_h));

    return color;
}
