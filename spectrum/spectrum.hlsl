// Spectrum: a glass card of bars for the sound that plays, low pitches on
// the left and high on the right. Each bar is as tall as the sound is loud
// at its pitch (wx_spectrum, 0 to 1), and turns to a second colour towards
// its loud end.
//
// While nothing is listened to for this widget (sound_on is 0: the user
// has not allowed it, or there is no output) every level is 0. The bars
// then rest as a row of dim studs, which is also what silence looks like,
// only lit.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(360.0, 170.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The room for the bars, and which bar this point is in.
    float2 room_at = float2(22.0, 22.0);
    float2 room = float2(316.0, 126.0);
    float count = opt_bars < 0.5 ? 16.0 : (opt_bars < 1.5 ? 32.0 : 64.0);
    float pitch = room.x / count;
    float place = floor((q.x - room_at.x) / pitch);
    if (place < 0.0 || place >= count) return color;

    float loud = saturate(wx_spectrum((place + 0.5) / count));
    float half_wide = pitch * (count > 40.0 ? 0.30 : 0.34);
    float middle_x = room_at.x + (place + 0.5) * pitch;
    bool mirrored = opt_style > 0.5;

    // A bar is never shorter than it is wide: at rest it is a stud.
    float tall = max(half_wide * 2.0, room.y * loud);
    float2 middle = mirrored
        ? float2(middle_x, room_at.y + room.y * 0.5)
        : float2(middle_x, room_at.y + room.y - tall * 0.5);
    float bar = wx_box(q, middle, float2(half_wide, tall * 0.5), min(half_wide, 2.5));

    // How far up its room this point is, 0 at the quiet end to 1 at the
    // loudest a bar can be: the colour goes by that, not by the bar.
    float up = mirrored
        ? abs(q.y - middle.y) / (room.y * 0.5)
        : (room_at.y + room.y - q.y) / room.y;
    float3 paint = lerp(opt_bar, opt_top, smoothstep(0.45, 1.0, up));
    float awake = lerp(0.50, 1.0, sound_on);
    color = wx_over(color, paint, wx_fill(bar, soft) * awake * (0.80 + 0.20 * loud));
    color = wx_over(color, paint, wx_glow(bar, 4.0) * 0.10 * loud * sound_on);
    return color;
}
