// Soundstage: unified media player + live audio spectrum card with
// two layouts controlled by opt_style:
//   - strip (440x154): cover art left, controls right, spectrum bottom
//   - tile  (220x286): square cover art top with overlay spectrum, controls below

float arrow(float2 q, float2 centre, float size, float way)
{
    float2 d = (q - centre) * float2(way, 1.0);
    return max(-d.x - size * 0.45, d.x * 0.5 + abs(d.y) * 0.87 - size * 0.25);
}

float4 media_btn(float4 color, float2 q, float2 centre, float radius, float hit, float sign_at, float can, float solid, float soft)
{
    float disc = wx_circle(q, centre, radius);
    float under = min(hit, 1.0);
    float pressed = step(1.5, hit);
    float fill = can * (solid * 0.88 + (1.0 - solid) * (0.16 * under + 0.14 * pressed));
    color = wx_over(color, opt_tint * (1.0 + 0.25 * under - 0.2 * pressed * solid), wx_fill(disc, soft) * fill);
    color = wx_over(color, opt_tint, wx_stroke(disc, 1.0, soft) * can * (1.0 - solid) * 0.35);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(sign_at, soft) * lerp(0.22, 0.96, can));
    return color;
}

float4 draw_cover(float4 color, float2 q, float2 corner, float side, float radius, float soft)
{
    float tile = wx_box(q, corner + side * 0.5, float2(side, side) * 0.5, radius);
    float2 c = (q - corner) / side;
    if (media_cover > 0.5)
    {
        float2 fit = cover_size / max(min(cover_size.x, cover_size.y), 1.0);
        float3 art = cover.Sample(cover_sampler, (c - 0.5) / fit + 0.5).rgb;
        color = wx_over(color, art, wx_fill(tile, soft));
    }
    else
    {
        float wake = lerp(0.55, 1.0, media_on);
        color = wx_over(color, float3(0.07, 0.07, 0.09) + opt_tint * 0.04, wx_fill(tile, soft));
        float2 mid = float2(0.5, 0.5);
        float far = distance(c, mid);
        float edge = soft / side;
        color = wx_over(color, float3(0.015, 0.015, 0.02), wx_fill(wx_circle(c, mid, 0.36), edge));
        float groove = smoothstep(0.35, 1.0, abs(sin(far * 145.0))) * step(0.15, far) * step(far, 0.34);
        color = wx_over(color, float3(1.0, 1.0, 1.0), groove * 0.05);
        color = wx_over(color, opt_tint * wake, wx_fill(wx_circle(c, mid, 0.12), edge) * 0.9);
        color = wx_over(color, float3(0.015, 0.015, 0.02), wx_fill(wx_circle(c, mid, 0.022), edge));
    }
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_stroke(tile, 1.0, soft) * 0.10);
    return color;
}

float4 draw_spectrum(float4 color, float2 q, float2 room_at, float2 room, float soft)
{
    float count = opt_bars < 0.5 ? 16.0 : (opt_bars < 1.5 ? 24.0 : 36.0);
    float pitch = room.x / count;
    float place = floor((q.x - room_at.x) / pitch);
    if (place < 0.0 || place >= count) return color;

    float peak_b = 0.0;
    [unroll]
    for (int s = 0; s < 16; s++)
    {
        peak_b = max(peak_b, wx_spectrum(((float)s + 0.5) / 16.0));
    }
    float raw = saturate(wx_spectrum((place + 0.5) / count));
    float norm = saturate(raw / (peak_b * 0.65 + 0.20));
    float loud = pow(norm, 0.90) * smoothstep(0.005, 0.025, peak_b);
    float half_w = pitch * (count > 30.0 ? 0.30 : 0.33);
    float mid_x = room_at.x + (place + 0.5) * pitch;
    float min_h = min(half_w * 1.15, 3.2);
    float tall = lerp(min_h, room.y, loud);
    float2 mid = float2(mid_x, room_at.y + room.y - tall * 0.5);
    float bar = wx_box(q, mid, float2(half_w, tall * 0.5), min(half_w, min(tall * 0.5, 2.2)));
    float up = saturate((room_at.y + room.y - q.y) / max(room.y, 1.0));
    float3 paint = lerp(opt_tint, opt_top, smoothstep(0.35, 1.0, up));
    float awake = lerp(0.45, 1.0, sound_on);
    color = wx_over(color, paint, wx_fill(bar, soft) * awake * (0.78 + 0.22 * loud));
    color = wx_over(color, paint, wx_glow(bar, 4.0) * 0.14 * loud * sound_on);
    return color;
}

float4 widget(float2 uv, float2 px)
{
    bool tile_mode = opt_style > 0.5;
    float2 size = tile_mode ? float2(220.0, 286.0) : float2(440.0, 154.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float2 from, to, b_prev, b_play, b_next;
    float hit_b, hit_p, hit_s;

    if (tile_mode)
    {
        color = draw_cover(color, q, float2(14.0, 14.0), 192.0, 12.0, soft);
        // Dark vignette over bottom of cover art so floating spectrum bars pop.
        float art_mask = wx_fill(wx_box(q, float2(110.0, 110.0), float2(96.0, 96.0), 12.0), soft);
        float vig = smoothstep(130.0, 206.0, q.y) * art_mask;
        color = wx_over(color, float3(0.01, 0.01, 0.02), vig * 0.72);
        color = draw_spectrum(color, q, float2(24.0, 158.0), float2(172.0, 40.0), soft);

        from = float2(20.0, 250.0);
        to = float2(200.0, 250.0);
        b_prev = float2(78.0, 268.0);
        b_play = float2(110.0, 268.0);
        b_next = float2(142.0, 268.0);
        hit_b = hit_t_prev;
        hit_p = hit_t_play;
        hit_s = hit_t_next;
    }
    else
    {
        color = draw_cover(color, q, float2(14.0, 14.0), 84.0, 11.0, soft);
        color = draw_spectrum(color, q, float2(14.0, 110.0), float2(412.0, 31.0), soft);

        from = float2(112.0, 74.0);
        to = float2(424.0, 74.0);
        b_prev = float2(126.0, 94.0);
        b_play = float2(158.0, 94.0);
        b_next = float2(190.0, 94.0);
        hit_b = hit_s_prev;
        hit_p = hit_s_play;
        hit_s = hit_s_next;
    }

    // Progress bar.
    float timed = sys_of.w * media_on;
    float track = wx_segment(q, from, to);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(track - lerp(0.5, 1.8, timed), soft) * lerp(0.10, 0.14, timed));
    if (timed > 0.5)
    {
        float2 at = lerp(from, to, saturate(media_progress));
        float done = wx_segment(q, from, at) - 1.8;
        color = wx_over(color, opt_tint, wx_fill(done, soft));
        color = wx_over(color, opt_tint, wx_glow(done, 4.0) * 0.16);
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_circle(q, at, 3.2), soft));
    }

    // Transport buttons while something is playing.
    if (media_on > 0.5)
    {
        float prev_s = min(arrow(q, b_prev + float2(1.2, 0.0), 8.5, -1.0), wx_box(q, b_prev - float2(3.8, 0.0), float2(0.9, 4.0), 0.4));
        float next_s = min(arrow(q, b_next - float2(1.2, 0.0), 8.5, 1.0), wx_box(q, b_next + float2(3.8, 0.0), float2(0.9, 4.0), 0.4));
        float go_s = arrow(q, b_play + float2(0.9, 0.0), 10.0, 1.0);
        float pause_s = min(wx_box(q, b_play - float2(2.6, 0.0), float2(1.3, 4.2), 0.4), wx_box(q, b_play + float2(2.6, 0.0), float2(1.3, 4.2), 0.4));

        color = media_btn(color, q, b_prev, 11.5, hit_b, prev_s, sys_prev.w, 0.0, soft);
        color = media_btn(color, q, b_play, 12.0, hit_p, media_playing > 0.5 ? pause_s : go_s, sys_toggle.w, 1.0, soft);
        color = media_btn(color, q, b_next, 11.5, hit_s, next_s, sys_next.w, 0.0, soft);
    }

    return color;
}
