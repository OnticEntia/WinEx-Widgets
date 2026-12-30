// Recycle bin: frosted obsidian card with a procedural trash can icon
// filling proportionally with item count, plus a dedicated Empty pill.

float bin_icon(float2 d)
{
    // Lid handle + lid bar.
    float handle = wx_box(d, float2(0.0, -13.5), float2(3.8, 1.5), 0.7);
    float lid = wx_box(d, float2(0.0, -10.5), float2(10.5, 1.3), 0.6);
    // Tapered body outline using a rounded box slightly narrower at bottom.
    float2 bd = d - float2(0.0, 2.5);
    float taper = lerp(8.8, 7.2, saturate((bd.y + 10.0) / 20.0));
    float body = abs(wx_box(bd, float2(0.0, 0.0), float2(taper, 10.0), 2.0)) - 0.9;
    float r1 = wx_segment(d, float2(-3.2, -3.5), float2(-2.6, 8.2)) - 0.75;
    float r2 = wx_segment(d, float2(0.0, -3.5), float2(0.0, 8.2)) - 0.75;
    float r3 = wx_segment(d, float2(3.2, -3.5), float2(2.6, 8.2)) - 0.75;
    return min(min(min(handle, lid), body), min(min(r1, r2), r3));
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(228.0, 88.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float count = max(sys_items.x, 0.0);
    float has_items = step(0.5, count);
    float dim_k = (opt_dim_empty > 0.5 && has_items < 0.5 && wx_hover() < 0.5) ? 0.42 : 1.0;

    float card = wx_box(q, size * 0.5, size * 0.5 - 2.5, 16.0);
    float lit = wx_hover() * 0.32;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass * dim_k);
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.65) * (0.36 + lit * 0.8), wx_stroke(card, 1.4, soft) * dim_k);

    // Subtle hover wash on the left open region.
    float open_box = wx_box(q, float2(82.0, 44.0), float2(70.0, 32.0), 12.0);
    color = wx_over(color, opt_tint, wx_fill(open_box, soft) * 0.09 * min(hit_open, 1.0) * dim_k);

    // Recycle Bin icon at (36, 44).
    float2 ic = float2(36.0, 44.0);
    float fill_lvl = saturate(count / 40.0) * has_items;
    if (fill_lvl > 0.01)
    {
        float2 bd = (q - ic) - float2(0.0, 2.5);
        float inner = wx_box(bd, float2(0.0, 0.0), float2(6.6, 8.6), 1.4);
        float liquid = step(lerp(8.6, -8.2, fill_lvl), bd.y);
        color = wx_over(color, opt_tint, wx_fill(inner, soft) * liquid * 0.34 * dim_k);
    }
    float icon_d = bin_icon(q - ic);
    color = wx_over(color, opt_tint, wx_glow(icon_d, 6.0) * (0.14 * has_items + 0.16 * min(hit_open, 1.0)) * dim_k);
    color = wx_over(color, lerp(float3(0.68, 0.70, 0.74), opt_ink, has_items), wx_fill(icon_d, soft) * lerp(0.55, 0.96, has_items) * dim_k);

    // Right-hand Empty button pill at (188, 44).
    float empty_pill = wx_box(q, float2(188.0, 44.0), float2(28.0, 20.0), 10.0);
    float e_hover = min(hit_empty, 1.0);
    float e_str = lerp(0.32, 1.0, has_items);
    color = wx_over(color, opt_tint, wx_fill(empty_pill, soft) * (0.14 + 0.28 * e_hover + 0.16 * max(hit_empty - 1.0, 0.0)) * e_str * dim_k);
    color = wx_over(color, lerp(float3(1.0, 1.0, 1.0), opt_tint, 0.7), wx_stroke(empty_pill, 1.1, soft) * (0.28 + 0.45 * e_hover) * e_str * dim_k);

    return color;
}
