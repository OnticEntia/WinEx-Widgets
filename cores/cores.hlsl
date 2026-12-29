// Processor cores: a glass card with a bar for each core, filled from the
// bottom as far as that core is busy. The numbers are text= lines in
// module.txt; this shader draws the card and the bars.
//
// What it knows comes from the readings module.txt names: sys_c1 to
// sys_c16, one a core, each with .y from 0 to 1 and .w 1 once it is known,
// and sys_count, how many cores there are. The bars there are share the
// width, so four cores get four wide bars and sixteen get sixteen narrow
// ones. A machine with more than sixteen shows its first sixteen.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 150.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float4 core[16] = {
        sys_c1, sys_c2, sys_c3, sys_c4, sys_c5, sys_c6, sys_c7, sys_c8,
        sys_c9, sys_c10, sys_c11, sys_c12, sys_c13, sys_c14, sys_c15, sys_c16
    };

    // How many bars: the cores there are, sixteen at most. Until the
    // count is known, as many as have a reading.
    float known = 0.0;
    for (int i = 0; i < 16; i++) known += core[i].w;
    float bars = clamp(sys_count.w > 0.5 ? sys_count.x : known, 1.0, 16.0);

    // The room for them, to the right of the number.
    float2 room_at = float2(112.0, 40.0);
    float2 room = float2(168.0, 88.0);
    float pitch = room.x / bars;
    float gap = bars > 8.5 ? 2.5 : 4.0;
    float place = floor((q.x - room_at.x) / pitch);
    if (place >= 0.0 && place < bars && q.y > room_at.y - 2.0 && q.y < room_at.y + room.y + 2.0)
    {
        float4 one = core[(int)place];
        float2 half_size = float2((pitch - gap) * 0.5, room.y * 0.5);
        float2 middle = float2(room_at.x + (place + 0.5) * pitch, room_at.y + room.y * 0.5);
        float radius = min(2.5, half_size.x);
        float slot = wx_box(q, middle, half_size, radius);
        color = wx_over(color, opt_tint, wx_fill(slot, soft) * 0.16);

        // The part that is busy, from the bottom; brighter the busier.
        float busy = saturate(one.y) * one.w;
        float top = room_at.y + room.y * (1.0 - busy);
        float filled = max(slot, top - q.y);
        color = wx_over(color, opt_tint, wx_fill(filled, soft) * (0.55 + 0.45 * busy) * step(0.004, busy));
    }
    return color;
}
