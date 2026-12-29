// Now playing: a glass card with the cover of what plays, a bar for how
// far in it is, and buttons to go back, play or pause, and skip. The
// title and the other words are text= lines in module.txt, and the buttons
// are its region= lines: this shader draws the card, the cover, the bar
// and the buttons where those lines put them.
//
// Not every app tells everything, and the card is made to look whole
// without what is missing:
//   - no cover (media_cover is 0): a tile with a record drawn on it;
//   - no length (sys_of.w is 0, as with most video): a hairline in place
//     of the bar;
//   - a button the app will not take (sys_next.w is 0, say): drawn faint,
//     and its region is not there to click;
//   - nothing playing, or not allowed (media_on is 0): the tile, the
//     hairline and no buttons.

// A triangle pointing right (way 1) or left (way -1), as a distance.
float arrow(float2 q, float2 centre, float size, float way)
{
    float2 d = (q - centre) * float2(way, 1.0);
    return max(-d.x - size * 0.45, d.x * 0.5 + abs(d.y) * 0.87 - size * 0.25);
}

// One button: a disc that lights under the mouse (hit 1) and more while
// pressed (hit 2), with its sign on it. `can` is 1 while the app takes it.
float4 button(float4 color, float2 q, float2 centre, float radius, float hit, float sign_at, float can, float solid, float soft)
{
    float disc = wx_circle(q, centre, radius);
    float under = min(hit, 1.0);
    float pressed = step(1.5, hit);
    // The play button is filled; the others show a disc only when touched.
    float fill = can * (solid * 0.85 + (1.0 - solid) * (0.16 * under + 0.14 * pressed));
    color = wx_over(color, opt_tint * (1.0 + 0.25 * under - 0.2 * pressed * solid), wx_fill(disc, soft) * fill);
    color = wx_over(color, opt_tint, wx_stroke(disc, 1.0, soft) * can * (1.0 - solid) * 0.35);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(sign_at, soft) * lerp(0.20, 0.95, can));
    return color;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(430.0, 132.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Where the words and the buttons start: beside the cover, or at the
    // card's edge when the cover is switched off.
    bool with_cover = opt_cover > 0.5;
    float left = with_cover ? 132.0 : 20.0;
    float right = 410.0;

    if (with_cover)
    {
        // The cover: a square with rounded corners, the picture cropped
        // to fill it.
        float2 corner = float2(16.0, 16.0);
        float side = 100.0;
        float tile = wx_box(q, corner + side * 0.5, float2(side, side) * 0.5, 12.0);
        float2 c = (q - corner) / side;
        if (media_cover > 0.5)
        {
            float2 fit = cover_size / max(min(cover_size.x, cover_size.y), 1.0);
            float3 art = cover.Sample(cover_sampler, (c - 0.5) / fit + 0.5).rgb;
            color = wx_over(color, art, wx_fill(tile, soft));
        }
        else
        {
            // No cover: a dark tile with a record on it, its label in the
            // rim's colour. Dimmer still while nothing plays.
            float wake = lerp(0.55, 1.0, media_on);
            color = wx_over(color, float3(0.07, 0.07, 0.09) + opt_tint * 0.04, wx_fill(tile, soft));
            float2 middle = float2(0.5, 0.5);
            float far = distance(c, middle);
            float edge = soft / side;
            color = wx_over(color, float3(0.015, 0.015, 0.02), wx_fill(wx_circle(c, middle, 0.36), edge));
            // Grooves.
            float groove = smoothstep(0.35, 1.0, abs(sin(far * 150.0))) * step(0.15, far) * step(far, 0.34);
            color = wx_over(color, float3(1.0, 1.0, 1.0), groove * 0.05);
            color = wx_over(color, opt_tint * wake, wx_fill(wx_circle(c, middle, 0.12), edge) * 0.9);
            color = wx_over(color, float3(0.015, 0.015, 0.02), wx_fill(wx_circle(c, middle, 0.022), edge));
        }
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_stroke(tile, 1.0, soft) * 0.10);
    }

    // How far in it is: a bar where the app says how long it is, and a
    // hairline where it does not.
    float2 from = float2(left + 2.0, 80.0);
    float2 to = float2(right - 2.0, 80.0);
    float timed = sys_of.w * media_on;
    float track = wx_segment(q, from, to);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(track - lerp(0.5, 2.0, timed), soft) * lerp(0.10, 0.14, timed));
    if (timed > 0.5)
    {
        float2 at = lerp(from, to, saturate(media_progress));
        float done = wx_segment(q, from, at) - 2.0;
        color = wx_over(color, opt_tint, wx_fill(done, soft));
        color = wx_over(color, opt_tint, wx_glow(done, 4.0) * 0.14);
        color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_circle(q, at, 3.6), soft));
    }

    // The buttons, only while something is there to play.
    if (media_on > 0.5)
    {
        float2 back = float2(left + 14.0, 104.0);
        float2 play = float2(left + 48.0, 104.0);
        float2 skip = float2(left + 82.0, 104.0);
        // hit_ of the regions that are there for this layout.
        float hit_b = with_cover ? hit_back : hit_back2;
        float hit_p = with_cover ? hit_play : hit_play2;
        float hit_s = with_cover ? hit_skip : hit_skip2;

        float previous = min(arrow(q, back + float2(1.5, 0.0), 10.0, -1.0), wx_box(q, back - float2(4.5, 0.0), float2(1.0, 4.6), 0.5));
        float next = min(arrow(q, skip - float2(1.5, 0.0), 10.0, 1.0), wx_box(q, skip + float2(4.5, 0.0), float2(1.0, 4.6), 0.5));
        float go = arrow(q, play + float2(1.0, 0.0), 12.0, 1.0);
        float pause = min(wx_box(q, play - float2(3.2, 0.0), float2(1.5, 5.0), 0.5), wx_box(q, play + float2(3.2, 0.0), float2(1.5, 5.0), 0.5));
        float play_sign = media_playing > 0.5 ? pause : go;

        color = button(color, q, back, 13.0, hit_b, previous, sys_prev.w, 0.0, soft);
        color = button(color, q, play, 14.0, hit_p, play_sign, sys_toggle.w, 1.0, soft);
        color = button(color, q, skip, 13.0, hit_s, next, sys_next.w, 0.0, soft);
    }
    return color;
}
