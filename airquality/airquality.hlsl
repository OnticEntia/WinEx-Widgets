// Air Quality: a glass card with an arc in six steps, from good air to
// hazardous, lit as far as the reading goes. The numbers and words on the
// card are text= lines in module.txt; this shader draws the card and the arc.
//
// What it knows comes from the values module.txt reads from Open-Meteo:
// net_us (the US index, 0 to 500) and net_eu (the European one, 0 to a
// little over 100). opt_scale says which is shown: 0 the US one. Until a
// reading is known the arc is drawn dim.

static const float3 STEPS[6] = {
    float3(0.30, 0.80, 0.36),   // good
    float3(0.96, 0.82, 0.22),   // moderate, or fair
    float3(1.00, 0.56, 0.16),   // unhealthy for sensitive groups, or moderate
    float3(0.94, 0.26, 0.22),   // unhealthy, or poor
    float3(0.62, 0.32, 0.72),   // very unhealthy, or very poor
    float3(0.55, 0.12, 0.24)    // hazardous, or extremely poor
};

// How far along the six steps a reading is, 0 to 6.
float steps_reached()
{
    if (opt_scale > 0.5)
    {
        // European: five steps of 20, then everything over 100.
        return net_eu <= 100.0 ? net_eu / 20.0 : 5.0 + saturate((net_eu - 100.0) / 50.0);
    }
    // US: four steps of 50, one of 100, then 300 to 500.
    if (net_us <= 200.0) return net_us / 50.0;
    if (net_us <= 300.0) return 4.0 + (net_us - 200.0) / 100.0;
    return 5.0 + saturate((net_us - 300.0) / 200.0);
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(320.0, 160.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // The card. Its rim takes the alert's colour while one holds.
    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    float3 rim = lerp(opt_tint, wx_alert.rgb, wx_alert.w);
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, rim * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The arc: three quarters of a turn, open at the bottom.
    float2 centre = float2(70.0, 80.0);
    float radius = 50.0;
    float known = opt_scale > 0.5 ? net_has_eu : net_has_us;
    float reached = known > 0.5 ? steps_reached() : 0.0;
    float along = frac(wx_turn(q, centre) + 0.375) / 0.75 * 6.0;   // 0 to 6 on the arc
    float ring = abs(wx_circle(q, centre, radius)) - 3.0;
    if (along < 6.0)
    {
        int step_at = (int)min(floor(along), 5.0);
        float within = along - step_at;
        // A small gap between the steps.
        float gap = smoothstep(0.03, 0.07, within) * smoothstep(0.97, 0.93, within);
        float on = step(along, reached);
        float3 paint = STEPS[step_at];
        color = wx_over(color, paint * lerp(0.34, 1.0, on), wx_fill(ring, soft) * gap * lerp(0.75, 1.0, on));
        color = wx_over(color, paint, wx_glow(ring, 5.0) * 0.14 * on);
    }

    // A dot where the reading stands.
    if (known > 0.5)
    {
        float turn = frac(0.625 + min(reached, 6.0) / 6.0 * 0.75);
        float dot = wx_circle(q, wx_hand(centre, turn, radius), 5.5);
        color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(dot - 1.5, soft));
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(dot, soft));
    }

    // A hairline between the arc and the readings.
    float rule = wx_segment(q, float2(128.0, 100.0), float2(300.0, 100.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.3);
    return color;
}
