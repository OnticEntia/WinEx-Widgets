// Gauge: processor use on a dial that runs three quarters of a turn, from
// half past seven round to half past four, as a row of segments that light
// up. Memory use is a thin arc inside it. The numbers are text= lines in
// module.txt. stats = (processor 0..1, memory 0..1, ...).

static const float DIAL_START = 0.625;   // of a turn: half past seven
static const float DIAL_SPAN = 0.75;

// How far along the dial a point is: 0 at its start, 1 at its end, and
// more than 1 in the gap at the bottom.
float dial_place(float2 q, float2 centre)
{
    return frac(wx_turn(q, centre) - DIAL_START + 1.0) / DIAL_SPAN;
}

// The point `along` the dial (0..1) at `radius`.
float2 dial_point(float2 centre, float along, float radius)
{
    return wx_hand(centre, DIAL_START + DIAL_SPAN * along, radius);
}

// Distance to the dial's arc at `radius`, from its start to `amount`.
float dial_arc(float2 q, float2 centre, float radius, float amount)
{
    if (dial_place(q, centre) <= amount)
    {
        return abs(length(q - centre) - radius);
    }
    return min(length(q - dial_point(centre, 0.0, radius)), length(q - dial_point(centre, amount, radius)));
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(220.0, 204.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float2 centre = float2(110.0, 112.0);
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 26.0);
    float inside = wx_fill(card, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float load = saturate(stats.x);
    float place = dial_place(q, centre);
    if (opt_dial < 0.5)
    {
        // Thirty-six segments; a pixel in the gap belongs to the nearer end.
        const float count = 36.0;
        float index = place > 1.0 ? (place < 1.0 + 0.5 * (1.0 / DIAL_SPAN - 1.0) ? count - 1.0 : 0.0)
                                  : min(floor(place * count), count - 1.0);
        float along = (index + 0.5) / count;
        float segment = wx_segment(q, dial_point(centre, along, 71.0), dial_point(centre, along, 86.0)) - 1.7;
        // The segment being reached now is part lit; the last quarter of
        // the dial shades towards the highlight colour.
        float on = saturate(load * count - index);
        float3 hot = lerp(opt_tint, highlight, smoothstep(0.7, 1.0, along) * 0.7);
        color = wx_over(color, lerp(opt_tint * 0.24, hot, on), wx_fill(segment, soft));
        color = wx_over(color, hot, wx_glow(segment, 4.0) * 0.2 * on * inside * opt_glow);
    }
    else
    {
        float band = dial_arc(q, centre, 78.5, load) - 6.5;
        color = wx_over(color, opt_tint * 0.24, wx_fill(dial_arc(q, centre, 78.5, 1.0) - 6.5, soft));
        color = wx_over(color, opt_tint, wx_fill(band, soft));
        color = wx_over(color, opt_tint, wx_glow(band, 5.0) * 0.22 * inside * opt_glow);
    }

    // Memory: a thin arc inside the dial.
    float3 soft_tint = lerp(opt_tint, highlight, 0.5);
    color = wx_over(color, soft_tint * 0.22, wx_fill(dial_arc(q, centre, 62.0, 1.0) - 1.5, soft) * opt_memory);
    color = wx_over(color, soft_tint, wx_fill(dial_arc(q, centre, 62.0, saturate(stats.y)) - 1.5, soft) * opt_memory);
    return color;
}
