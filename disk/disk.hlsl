// Disk: a glass card with what the disk reads and writes a second, and a
// ring that fills with how busy it is. The numbers are text= lines in
// module.txt; this shader draws the card, a short bar beside each speed
// and the ring.
//
// What it knows comes from the readings module.txt names: sys_read and
// sys_write (.x is the speed in MB/s; a bar goes by the speed itself on a
// fixed scale, a step for each tenfold from 100 KB/s to 10 GB/s, so the
// same speed always fills it as far) and sys_busy (.y is the share of the time the disk is at work); .w is 1
// once a reading is known. Before that the bars and the ring are empty.

// An upright bar at `at` (its foot), `tall` high, filled for `share`.
float4 level(float4 color, float2 q, float2 at, float tall, float share, float3 paint, float soft)
{
    float2 head = at - float2(0.0, tall);
    color = wx_over(color, paint, wx_fill(wx_segment(q, at, head) - 2.0, soft) * 0.18);
    if (share > 0.004)
    {
        float part = wx_segment(q, at, lerp(at, head, share)) - 2.0;
        color = wx_over(color, paint, wx_fill(part, soft));
        color = wx_over(color, paint, wx_glow(part, 4.0) * 0.16);
    }
    return color;
}

// How far a speed fills its bar: 0.1 MB/s is the empty end and 10000 MB/s
// the full one.
float filled_by(float4 speed)
{
    return saturate((log10(max(speed.x, 0.1)) + 1.0) / 5.0) * speed.w;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 130.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // A bar to the right of each speed.
    color = level(color, q, float2(150.0, 72.0), 32.0, filled_by(sys_read), opt_tint, soft);
    color = level(color, q, float2(150.0, 116.0), 32.0, filled_by(sys_write), opt_tint, soft);

    // A hairline between the speeds and the ring.
    float rule = wx_segment(q, float2(172.0, 36.0), float2(172.0, 112.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.35);

    // The ring: how busy the disk is.
    float2 centre = float2(238.0, 72.0);
    float busy = saturate(sys_busy.y) * sys_busy.w;
    float track = abs(wx_circle(q, centre, 38.0)) - 2.5;
    color = wx_over(color, opt_tint * 0.22, wx_fill(track, soft));
    float filled = wx_arc(q, centre, 38.0, busy) - 2.5;
    color = wx_over(color, opt_tint, wx_fill(filled, soft) * sys_busy.w);
    color = wx_over(color, opt_tint, wx_glow(filled, 5.0) * 0.16 * sys_busy.w);
    return color;
}
