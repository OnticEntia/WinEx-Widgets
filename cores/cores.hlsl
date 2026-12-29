// Processor cores: a glass card with a bar for each core, filled from the
// bottom as far as that core is busy. The numbers are text= lines in
// module.txt; this shader draws the card and the bars.
//
// What it knows comes from the cores= line in module.txt: wx_core(i), how
// busy core i is from 0 to 1, and wx_core_count(), how many there are. The
// bars share the width, so eight cores get eight wide bars and 64 get 64
// narrow ones.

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

    // How many bars: one until the cores are known.
    float bars = max(wx_core_count(), 1.0);

    // The room for them, to the right of the number.
    float2 room_at = float2(112.0, 40.0);
    float2 room = float2(168.0, 88.0);
    float pitch = room.x / bars;
    float gap = min(bars > 8.5 ? 2.5 : 4.0, pitch * 0.3);
    float place = floor((q.x - room_at.x) / pitch);
    if (place >= 0.0 && place < bars && q.y > room_at.y - 2.0 && q.y < room_at.y + room.y + 2.0)
    {
        float2 half_size = float2((pitch - gap) * 0.5, room.y * 0.5);
        float2 middle = float2(room_at.x + (place + 0.5) * pitch, room_at.y + room.y * 0.5);
        float radius = min(2.5, half_size.x);
        float slot = wx_box(q, middle, half_size, radius);
        color = wx_over(color, opt_tint, wx_fill(slot, soft) * 0.16);

        // The part that is busy, from the bottom; brighter the busier.
        float busy = wx_core(place);
        float top = room_at.y + room.y * (1.0 - busy);
        float filled = max(slot, top - q.y);
        color = wx_over(color, opt_tint, wx_fill(filled, soft) * (0.55 + 0.45 * busy) * step(0.004, busy));
    }
    return color;
}
