// World clock: a glass card with a row for each place: a small dial, light
// by day and dark by night there, and beside it the text= lines of
// module.txt with its name, its day and its time.
//
// zone_a to zone_d are the clocks of the zones module.txt names: hours,
// minutes and seconds with their fractions. zone_a_more.w is 0 for a zone
// that Windows does not have. The card is as tall as there are places:
// wx_units.xy is its size as it is now.

// One dial, 32 across: how light it is there, the hands, and a dot at 12.
float4 dial(float4 color, float2 q, float2 centre, float4 at, float known, float soft)
{
    float disc = wx_circle(q, centre, 15.0);
    // Dawn is from 5 to 8, dusk from 17 to 20.
    float day = smoothstep(5.0, 8.0, at.x) * (1.0 - smoothstep(17.0, 20.0, at.x)) * known;
    float3 sky = lerp(float3(0.03, 0.03, 0.06), float3(0.86, 0.88, 0.92), day);
    float3 hands = lerp(float3(0.92, 0.92, 0.95), float3(0.05, 0.05, 0.08), day);
    color = wx_over(color, sky, wx_fill(disc, soft));
    color = wx_over(color, opt_tint, wx_stroke(disc, 1.4, soft) * lerp(0.35, 0.9, known));
    color = wx_over(color, hands, wx_fill(wx_circle(q, centre - float2(0.0, 12.0), 0.9), soft) * 0.6);
    float hour = wx_segment(q, centre, wx_hand(centre, frac(at.x / 12.0), 7.0)) - 1.0;
    float minute = wx_segment(q, centre, wx_hand(centre, at.y / 60.0, 11.0)) - 0.7;
    color = wx_over(color, hands, wx_fill(min(hour, minute), soft) * known);
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = wx_units.xy;
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float4 at[4] = { zone_a, zone_b, zone_c, zone_d };
    float known[4] = { zone_a_more.w, zone_b_more.w, zone_c_more.w, zone_d_more.w };
    int places = (int)opt_count + 1;
    for (int i = 0; i < places; i++)
    {
        float middle = 33.0 + 46.0 * i;
        color = dial(color, q, float2(36.0, middle), at[i], known[i], soft);
        // A hairline between two places.
        if (i > 0)
            color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_segment(q, float2(62.0, middle - 23.0), float2(280.0, middle - 23.0)) - 0.4, soft) * 0.10);
    }
    return color;
}
