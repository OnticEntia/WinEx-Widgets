// Binary clock: hours, minutes and seconds, two columns each (tens and
// ones). A column reads from the bottom: 1, 2, 4, 8. Lit dots add up to
// the digit. The digits underneath are text= lines in module.txt.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(236.0, 152.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float inside = wx_fill(card, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Which pair (hours, minutes, seconds), which column of it, which row.
    float pair = clamp(floor((q.x - 13.0) / 70.0), 0.0, 2.0);
    float pair_x = 48.0 + pair * 70.0;
    float ones = q.x > pair_x ? 1.0 : 0.0;
    // Without the digits underneath, the dots sit in the middle of the card.
    float base = opt_digits > 0.5 ? 106.0 : 115.0;
    float bit = clamp(floor((base - q.y) / 26.0 + 0.5), 0.0, 3.0);
    float2 centre = float2(pair_x - 14.0 + 28.0 * ones, base - bit * 26.0);

    float hour_val = floor(clock.x);
    if (opt_hours > 0.5)
    {
        hour_val = fmod(hour_val, 12.0);
        if (hour_val < 0.5) hour_val = 12.0;
    }
    float value = pair < 0.5 ? hour_val : floor(pair < 1.5 ? clock.y : clock.z);
    // floor() and not fmod(), which can land a hair under a whole number.
    float tens = floor(value / 10.0 + 0.001);
    float digit = ones > 0.5 ? value - tens * 10.0 : tens;
    // The tens of the hours never pass 2 (or 1 in 12-hour mode) and those of
    // minutes and seconds never pass 5, so their columns are shorter.
    float hour_tens_rows = opt_hours > 0.5 ? 1.0 : 2.0;
    float rows = ones > 0.5 ? 4.0 : (pair < 0.5 ? hour_tens_rows : 3.0);
    float exists = bit < rows - 0.5 ? 1.0 : 0.0;
    float shifted = floor(digit / exp2(bit) + 0.001);
    float on = (shifted - 2.0 * floor(shifted * 0.5 + 0.001)) * exists;

    float3 tint = lerp(opt_tint, highlight, pair * 0.25);
    // opt_shape is the place of the choice: 0 round dots, 1 squares.
    float dot_ = opt_shape < 0.5 ? wx_circle(q, centre, 8.0) : wx_box(q, centre, float2(7.5, 7.5), 2.5);
    color = wx_over(color, highlight, wx_stroke(dot_, 1.2, soft) * 0.22 * exists * (1.0 - on) * opt_empty);
    color = wx_over(color, tint, sq(saturate(1.0 - dot_ / 5.0)) * 0.45 * on * inside * opt_glow);
    color = wx_over(color, tint, wx_fill(dot_, soft) * on);
    return color;
}
