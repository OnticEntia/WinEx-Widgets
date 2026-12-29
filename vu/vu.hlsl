// Loudness needle: a glass card with a dial like an old tape deck's. The
// needle swings with how loud the sound is (sound.x, which follows the
// music: quiet music moves it as much as loud), over a scale whose last
// part is the loud end. The lamp at the top right lights while the sound
// itself is near as loud as sound can be (sound_peak, the true loudness).
// It shows no decibels: the levels it is given are not measured in them.
//
// While nothing is listened to for this widget (sound_on is 0) every
// level is 0: the needle lies at the quiet end and the dial is dimmed.

// The dial is a slice of a circle whose middle is under the card.
static const float2 PIVOT = float2(150.0, 196.0);
static const float REACH = 150.0;       // from the pivot to the scale
static const float SPREAD = 0.115;      // the scale runs this far each side of twelve, in turns

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 180.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float inside = wx_fill(card + 4.0, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    float awake = lerp(0.40, 1.0, sound_on);

    // Where this point is on the dial: 0 at the quiet end, 1 at the loud.
    float turn = wx_turn(q, PIVOT);
    float side = turn > 0.5 ? turn - 1.0 : turn;          // -0.5 to 0.5, 0 at twelve
    float along = (side + SPREAD) / (2.0 * SPREAD);
    float far = distance(q, PIVOT);
    float on_scale = step(0.0, along) * step(along, 1.0);

    // The scale: a thin arc, heavier and in its own colour at the loud end.
    float3 scale_paint = along > 0.75 ? opt_top : opt_tint;
    float arc = abs(far - REACH) - (along > 0.75 ? 2.2 : 0.9);
    color = wx_over(color, scale_paint, wx_fill(arc, soft) * on_scale * awake);

    // Ticks: twenty-one, every fifth one long.
    float tick_at = floor(along * 20.0 + 0.5);
    if (tick_at >= 0.0 && tick_at <= 20.0)
    {
        float tick_turn = (tick_at / 20.0) * 2.0 * SPREAD - SPREAD;
        float tall = fmod(tick_at, 5.0) < 0.5 ? 14.0 : 7.0;
        float tick = wx_segment(q, wx_hand(PIVOT, tick_turn, REACH - tall), wx_hand(PIVOT, tick_turn, REACH)) - 0.8;
        float3 tick_paint = tick_at > 14.5 ? opt_top : opt_tint;
        color = wx_over(color, tick_paint, wx_fill(tick, soft) * 0.85 * awake);
    }

    // The needle, from under the card's edge to just past the scale.
    float level = saturate(sound.x) * sound_on;
    float needle_turn = level * 2.0 * SPREAD - SPREAD;
    float needle = wx_segment(q, wx_hand(PIVOT, needle_turn, 40.0), wx_hand(PIVOT, needle_turn, REACH + 6.0)) - 1.1;
    color = wx_over(color, float3(0.0, 0.0, 0.0), wx_fill(needle - 2.0, soft) * 0.35 * inside);
    color = wx_over(color, opt_needle, wx_fill(needle, soft) * inside * lerp(0.55, 1.0, sound_on));

    // The cover the needle turns under.
    float cover = wx_circle(q, float2(150.0, 180.0), 30.0);
    color = wx_over(color, float3(0.05, 0.05, 0.07), wx_fill(cover, soft) * inside);
    color = wx_over(color, opt_tint, wx_stroke(cover, 1.2, soft) * 0.6 * inside);

    // The lamp: lit while the sound is near its loudest.
    float hot = smoothstep(0.85, 0.97, sound_peak) * sound_on;
    float lamp = wx_circle(q, float2(276.0, 20.0), 4.0);
    color = wx_over(color, opt_top, wx_fill(lamp, soft) * lerp(0.22, 1.0, hot));
    color = wx_over(color, opt_top, wx_glow(lamp, 8.0) * 0.5 * hot);
    return color;
}
