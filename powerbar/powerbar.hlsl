// Power controls: sleek 4-button dock for Lock (Obsidian Glass Vault doors),
// Sleep, Restart, and Shut down. Restart/Shut down confirm on second click.

float icon_lock(float2 d)
{
    float body = wx_box(d, float2(0.0, 3.0), float2(7.0, 5.2), 1.8);
    float arch = max(abs(length(d - float2(0.0, -2.6)) - 4.4) - 1.15, d.y + 1.8);
    float hole = wx_circle(d, float2(0.0, 2.8), 1.45);
    return min(max(body, -hole), arch);
}

float icon_sleep(float2 d)
{
    float outer = wx_circle(d, float2(0.0, 0.0), 8.2);
    float cut = wx_circle(d, float2(3.6, -2.8), 7.2);
    return max(outer, -cut);
}

float icon_restart(float2 d)
{
    float a = atan2(d.y, d.x);
    // Gap around upper-right (-0.95..-0.15 rad).
    float gap = (a > -0.95 && a < -0.15) ? 100.0 : -1.0;
    float ring = max(abs(length(d) - 7.4) - 1.15, gap);
    // Arrowhead pointing clockwise near top-right.
    float2 tip = float2(4.4, -6.2);
    float arm1 = wx_segment(d, tip, tip + float2(-4.4, -0.4)) - 1.05;
    float arm2 = wx_segment(d, tip, tip + float2(-0.5, 4.3)) - 1.05;
    return min(ring, min(arm1, arm2));
}

float icon_shutdown(float2 d)
{
    float a = atan2(d.x, -d.y); // 0 at top
    float gap = (abs(a) < 0.58) ? 100.0 : -1.0;
    float ring = max(abs(length(d - float2(0.0, 0.8)) - 7.4) - 1.2, gap);
    float stem = wx_segment(d, float2(0.0, -8.0), float2(0.0, 0.2)) - 1.25;
    return min(ring, stem);
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(268.0, 76.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 2.5, 18.0);
    float lit = wx_hover() * 0.28;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.04 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.55) * (0.34 + lit * 0.8), wx_stroke(card, 1.3, soft));

    float iy = (opt_labels > 0.5) ? 29.0 : 38.0;
    float xs[4] = { 39.0, 103.0, 167.0, 229.0 };
    float hits[4] = { hit_lock, hit_sleep, hit_restart, hit_shutdown };
    float3 danger = float3(0.95, 0.24, 0.28);

    for (int i = 0; i < 4; i++)
    {
        float h = min(hits[i], 1.0);
        float press = max(hits[i] - 1.0, 0.0);
        float2 bc = float2(xs[i], 38.0);
        float pill = wx_box(q, bc, float2(29.0, 28.0), 12.0);
        float3 col = (i == 3) ? lerp(opt_tint, danger, 0.65) : opt_tint;
        color = wx_over(color, col, wx_fill(pill, soft) * (0.05 + 0.20 * h + 0.16 * press));
        color = wx_over(color, col, wx_stroke(pill, 1.0, soft) * (0.12 + 0.45 * h));

        float2 d = q - float2(xs[i], iy);
        float sd = 100.0;
        if (i == 0) sd = icon_lock(d);
        else if (i == 1) sd = icon_sleep(d);
        else if (i == 2) sd = icon_restart(d);
        else sd = icon_shutdown(d);

        float3 icon_col = lerp(opt_ink, col, h * 0.72);
        color = wx_over(color, col, wx_glow(sd, 4.5) * 0.22 * h);
        color = wx_over(color, icon_col, wx_fill(sd, soft) * (0.86 + 0.14 * h));
    }

    return color;
}
