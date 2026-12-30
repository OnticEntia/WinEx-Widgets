// Checklist: frosted-glass to-do list with live completion bar, pencil
// edit button, row hover feedback, rounded checkboxes with checkmarks,
// and subtle strikethrough on completed items.

float4 draw_row(float4 color, float2 q, float y_mid, float filled, float done, float hit, float soft)
{
    if (filled < 0.5) return color;

    float under = min(hit, 1.0);
    float row_box = wx_box(q, float2(150.0, y_mid), float2(134.0, 14.5), 8.0);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(row_box, soft) * (0.03 + 0.06 * under));
    color = wx_over(color, opt_tint, wx_stroke(row_box, 1.0, soft) * 0.22 * under);

    float2 cb = float2(34.0, y_mid);
    float box = wx_box(q, cb, float2(7.5, 7.5), 4.0);
    if (done > 0.5)
    {
        color = wx_over(color, opt_tint, wx_glow(box, 5.0) * 0.16);
        color = wx_over(color, opt_tint, wx_fill(box, soft) * 0.92);
        float c1 = wx_segment(q, cb + float2(-3.4, 0.3), cb + float2(-1.0, 2.8));
        float c2 = wx_segment(q, cb + float2(-1.0, 2.8), cb + float2(3.6, -2.7));
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(min(c1, c2) - 1.05, soft));
    }
    else
    {
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(box, soft) * (0.04 + 0.05 * under));
        color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.45 + 0.45 * under), wx_stroke(box, 1.35, soft) * (0.42 + 0.45 * under));
    }
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 268.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.04 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Edit pencil button in top-right corner.
    float2 ec = float2(270.0, 26.0);
    float e_disc = wx_circle(q, ec, 12.0);
    float e_under = min(hit_edit, 1.0);
    color = wx_over(color, opt_tint, wx_fill(e_disc, soft) * (0.08 + 0.16 * e_under));
    color = wx_over(color, opt_tint, wx_stroke(e_disc, 1.0, soft) * (0.28 + 0.35 * e_under));
    float pen_body = wx_segment(q, ec + float2(-3.2, 3.2), ec + float2(3.4, -3.4)) - 1.15;
    float pen_tip = wx_circle(q, ec + float2(-4.1, 4.1), 0.9);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(min(pen_body, pen_tip), soft) * (0.62 + 0.32 * e_under));

    // Header completion progress bar.
    float total = opt_item1 + opt_item2 + opt_item3 + opt_item4 + opt_item5 + opt_item6;
    float done_sum =
        opt_item1 * opt_done1 +
        opt_item2 * opt_done2 +
        opt_item3 * opt_done3 +
        opt_item4 * opt_done4 +
        opt_item5 * opt_done5 +
        opt_item6 * opt_done6;
    float share = total > 0.5 ? saturate(done_sum / total) : 0.0;

    float2 bar_a = float2(20.0, 47.0);
    float2 bar_b = float2(280.0, 47.0);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_segment(q, bar_a, bar_b) - 1.4, soft) * 0.12);
    if (share > 0.001)
    {
        float2 bar_end = lerp(bar_a, bar_b, share);
        float done_bar = wx_segment(q, bar_a, bar_end) - 1.4;
        color = wx_over(color, opt_tint, wx_glow(done_bar, 4.0) * 0.20);
        color = wx_over(color, opt_tint, wx_fill(done_bar, soft));
    }

    // Six interactive checklist rows.
    color = draw_row(color, q, 74.0,  opt_item1, opt_done1, hit_r1, soft);
    color = draw_row(color, q, 107.0, opt_item2, opt_done2, hit_r2, soft);
    color = draw_row(color, q, 140.0, opt_item3, opt_done3, hit_r3, soft);
    color = draw_row(color, q, 173.0, opt_item4, opt_done4, hit_r4, soft);
    color = draw_row(color, q, 206.0, opt_item5, opt_done5, hit_r5, soft);
    color = draw_row(color, q, 239.0, opt_item6, opt_done6, hit_r6, soft);

    return color;
}
