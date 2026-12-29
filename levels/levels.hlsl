// Levels: a glass card with one long meter for how loud the sound is, a
// mark on it where the sound last peaked, and three short meters for the
// bass, the middle and the treble. The words are text= lines in
// module.txt; this shader draws the card and the meters.
//
// The long meter and the three short ones follow the music (sound.x, and
// sound.y, .z, .w): quiet music moves them as much as loud. The mark is
// sound_peak, the true loudness, which jumps up and sinks back over about
// a second. While nothing is listened to for this widget (sound_on is 0)
// all of it is 0, and the meters rest as rows of dim cells.

// A meter of `cells` cells from `at` rightwards, `wide` long and `tall`
// high, lit as far as `level` (0 to 1). Its last fifth is the loud end.
float4 meter(float4 color, float2 q, float2 at, float wide, float tall, float cells, float level, float soft)
{
    float pitch = wide / cells;
    float place = floor((q.x - at.x) / pitch);
    if (place < 0.0 || place >= cells) return color;
    float2 middle = float2(at.x + (place + 0.5) * pitch, at.y + tall * 0.5);
    float cell = wx_box(q, middle, float2(pitch * 0.5 - 1.2, tall * 0.5), 1.5);
    float here = (place + 0.5) / cells;
    float3 paint = here > 0.8 ? opt_top : opt_bar;
    float on = step(here, level) * sound_on;
    color = wx_over(color, paint, wx_fill(cell, soft) * lerp(0.16, 1.0, on));
    color = wx_over(color, paint, wx_glow(cell, 3.0) * 0.10 * on);
    return color;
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

    // How loud, overall.
    float2 at = float2(20.0, 38.0);
    float wide = 260.0;
    float tall = 22.0;
    color = meter(color, q, at, wide, tall, 26.0, saturate(sound.x), soft);

    // Where it last peaked: a thin upright mark, a little taller than the
    // meter. It is left out while there is nothing to mark.
    float peak = saturate(sound_peak);
    if (peak > 0.01 && sound_on > 0.5)
    {
        float x = at.x + wide * peak;
        float mark = wx_segment(q, float2(x, at.y - 4.0), float2(x, at.y + tall + 4.0)) - 1.0;
        color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(mark - 1.5, soft) * 0.8);
        color = wx_over(color, opt_top, wx_fill(mark, soft));
    }

    // Bass, middle and treble.
    color = meter(color, q, float2(20.0, 84.0), 72.0, 12.0, 9.0, saturate(sound.y), soft);
    color = meter(color, q, float2(114.0, 84.0), 72.0, 12.0, 9.0, saturate(sound.z), soft);
    color = meter(color, q, float2(208.0, 84.0), 72.0, 12.0, 9.0, saturate(sound.w), soft);
    return color;
}
