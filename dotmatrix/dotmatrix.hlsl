// Dot matrix: Nothing OS-inspired modular LED clock with procedural 5x7
// circular dot-matrix digits, obsidian or chalk outer shell (dark inner
// glass bezel keeps labels crisp on both), and a clickable lower strip
// flipping between CPU/MEM dot meters and calendar day-progress.

float row_bits(int digit, int row)
{
    // 5-bit rows, bit 4 (16) leftmost to bit 0 (1) rightmost.
    if (digit == 0)
    {
        float r[7] = { 14, 17, 19, 21, 25, 17, 14 };
        return r[row];
    }
    if (digit == 1)
    {
        float r[7] = { 4, 12, 4, 4, 4, 4, 14 };
        return r[row];
    }
    if (digit == 2)
    {
        float r[7] = { 14, 17, 1, 6, 8, 16, 31 };
        return r[row];
    }
    if (digit == 3)
    {
        float r[7] = { 14, 17, 1, 6, 1, 17, 14 };
        return r[row];
    }
    if (digit == 4)
    {
        float r[7] = { 2, 6, 10, 18, 31, 2, 2 };
        return r[row];
    }
    if (digit == 5)
    {
        float r[7] = { 31, 16, 30, 1, 1, 17, 14 };
        return r[row];
    }
    if (digit == 6)
    {
        float r[7] = { 6, 8, 16, 30, 17, 17, 14 };
        return r[row];
    }
    if (digit == 7)
    {
        float r[7] = { 31, 1, 2, 4, 8, 8, 8 };
        return r[row];
    }
    if (digit == 8)
    {
        float r[7] = { 14, 17, 17, 14, 17, 17, 14 };
        return r[row];
    }
    float r9[7] = { 14, 17, 17, 15, 1, 2, 12 };
    return r9[row];
}

float bit_on(float bits, float col)
{
    return fmod(floor(bits / exp2(4.0 - col)), 2.0);
}

float4 draw_led_digit(float4 color, float2 q, float2 origin, int digit, float pitch, float r_dot, float3 lit_col, float3 off_col, float soft)
{
    float2 local = q - origin;
    if (local.x < -2.0 || local.y < -2.0 || local.x > pitch * 5.0 + 2.0 || local.y > pitch * 7.0 + 2.0)
        return color;

    float col_f = floor(local.x / pitch);
    float row_f = floor(local.y / pitch);
    if (col_f < 0.0 || col_f >= 5.0 || row_f < 0.0 || row_f >= 7.0)
        return color;

    float2 c = origin + float2((col_f + 0.5) * pitch, (row_f + 0.5) * pitch);
    float d = wx_circle(q, c, r_dot);
    float on = bit_on(row_bits(digit, (int)row_f), col_f);
    if (on > 0.5)
    {
        color = wx_over(color, lit_col, wx_glow(d, 1.35) * 0.28);
        color = wx_over(color, lit_col, wx_fill(d, soft) * 0.96);
    }
    else
    {
        color = wx_over(color, off_col, wx_fill(d, soft) * 0.34);
    }
    return color;
}

float4 draw_dot_bar(float4 color, float2 q, float x0, float x1, float y, float count, float share, float r_dot, float soft)
{
    float span = x1 - x0;
    float pitch = span / count;
    float idx = floor((q.x - x0) / pitch);
    if (idx < 0.0 || idx >= count || abs(q.y - y) > r_dot + 6.0)
        return color;

    float2 c = float2(x0 + (idx + 0.5) * pitch, y);
    float d = wx_circle(q, c, r_dot);
    float thresh = (idx + 0.5) / count;
    if (share >= thresh)
    {
        color = wx_over(color, opt_tint, wx_glow(d, 1.35) * 0.26);
        color = wx_over(color, lerp(opt_tint, opt_ink, 0.18 * thresh), wx_fill(d, soft));
    }
    else
    {
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(d, soft) * 0.12);
    }
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(320.0, 168.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    bool chalk = opt_theme > 0.5;
    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 20.0);
    float lit = wx_hover() * 0.30;

    if (chalk)
    {
        // Light chalk ceramic outer shell with dark recessed LED module glass.
        color = wx_over(color, float3(0.84, 0.85, 0.87), wx_fill(card, soft) * opt_glass);
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_stroke(card, 1.4, soft) * 0.65);
        float bezel = wx_box(q, size * 0.5, size * 0.5 - 9.0, 14.0);
        color = wx_over(color, float3(0.045, 0.048, 0.058), wx_fill(bezel, soft));
        color = wx_over(color, opt_tint, wx_stroke(bezel, 1.0, soft) * (0.28 + lit));
    }
    else
    {
        color = wx_over(color, float3(0.032, 0.034, 0.042) + opt_tint * 0.03 * lit, wx_fill(card, soft) * opt_glass);
        color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.45) * (0.38 + lit), wx_stroke(card, 1.5, soft));
    }

    // Subtle micro-dot surface grain inside the inner cavity.
    float2 cell = frac(q / 10.0) - 0.5;
    float grain = smoothstep(0.11, 0.04, length(cell));
    float inner_mask = wx_fill(wx_box(q, size * 0.5, size * 0.5 - 10.0, 13.0), soft);
    color = wx_over(color, float3(1.0, 1.0, 1.0), grain * inner_mask * 0.025);

    // Signature pulsing accent status indicator dot (top-right).
    float pulse = 0.55 + 0.45 * sin(clock.z * 3.14159265);
    float2 ind = float2(293.0, 21.0);
    float ind_d = wx_circle(q, ind, 3.6);
    color = wx_over(color, opt_tint, wx_glow(ind_d, 6.0) * 0.36 * pulse);
    color = wx_over(color, opt_tint, wx_fill(ind_d, soft) * (0.68 + 0.32 * pulse));

    // 5x7 LED dot-matrix time digits.
    int hour24 = (int)floor(clock.x) % 24;
    int minute = (int)floor(clock.y) % 60;
    int h_show = opt_hours > 0.5 ? (((hour24 + 11) % 12) + 1) : hour24;
    int h1 = h_show / 10;
    int h2 = h_show % 10;
    int m1 = minute / 10;
    int m2 = minute % 10;

    float pitch = 9.0;
    float r_dot = 3.05;
    float y0 = 36.0;
    float3 off_col = float3(0.32, 0.34, 0.40);
    // In 12h mode, blank leading zero for crisp natural look.
    if (!(opt_hours > 0.5 && h1 == 0))
    {
        color = draw_led_digit(color, q, float2(43.0, y0), h1, pitch, r_dot, opt_ink, off_col, soft);
    }
    else
    {
        color = draw_led_digit(color, q, float2(43.0, y0), 0, pitch, r_dot, off_col * 0.34, off_col, soft);
    }
    color = draw_led_digit(color, q, float2(100.0, y0), h2, pitch, r_dot, opt_ink, off_col, soft);
    color = draw_led_digit(color, q, float2(175.0, y0), m1, pitch, r_dot, opt_ink, off_col, soft);
    color = draw_led_digit(color, q, float2(232.0, y0), m2, pitch, r_dot, opt_ink, off_col, soft);

    // Pulsing accent LED colon between hours and minutes.
    float colon_on = 0.72 + 0.28 * step(0.5, frac(clock.z));
    float c1 = wx_circle(q, float2(160.0, y0 + pitch * 2.1), 3.1);
    float c2 = wx_circle(q, float2(160.0, y0 + pitch * 4.9), 3.1);
    float colon_d = min(c1, c2);
    color = wx_over(color, opt_tint, wx_glow(colon_d, 4.5) * 0.25 * colon_on);
    color = wx_over(color, opt_tint, wx_fill(colon_d, soft) * colon_on);

    // Subtle hairline divider above the interactive bottom strip.
    float div = wx_segment(q, float2(20.0, 108.0), float2(300.0, 108.0)) - 0.5;
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(div, soft) * 0.11);

    // Hover affordance on clickable bottom module.
    float under = min(hit_flip, 1.0);
    if (under > 0.01)
    {
        float f_box = wx_box(q, float2(160.0, 135.0), float2(142.0, 21.0), 10.0);
        color = wx_over(color, opt_tint, wx_fill(f_box, soft) * 0.07 * under);
        color = wx_over(color, opt_tint, wx_stroke(f_box, 1.0, soft) * 0.28 * under);
    }

    if (opt_page < 0.5)
    {
        // System page: CPU and MEM 10-dot LED bars.
        color = draw_dot_bar(color, q, 22.0, 148.0, 142.0, 10.0, saturate(stats.x), 3.0, soft);
        color = draw_dot_bar(color, q, 172.0, 298.0, 142.0, 10.0, saturate(stats.y), 3.0, soft);
    }
    else
    {
        // Calendar page: 24-dot day progress bar.
        float day_share = saturate((clock.x + clock.y / 60.0) / 24.0);
        color = draw_dot_bar(color, q, 22.0, 298.0, 144.0, 24.0, day_share, 2.5, soft);
    }

    return color;
}
