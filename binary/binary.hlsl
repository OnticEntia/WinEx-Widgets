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
    color = wx_over(color, float3(0.02, 0.02, 0.03), inside * 0.74);
    color = wx_over(color, accent * 0.55, wx_stroke(card, 1.6, soft));

    // Which pair (hours, minutes, seconds), which column of it, which row.
    float pair = clamp(floor((q.x - 13.0) / 70.0), 0.0, 2.0);
    float pair_x = 48.0 + pair * 70.0;
    float ones = q.x > pair_x ? 1.0 : 0.0;
    float bit = clamp(floor((106.0 - q.y) / 26.0 + 0.5), 0.0, 3.0);
    float2 centre = float2(pair_x - 14.0 + 28.0 * ones, 106.0 - bit * 26.0);

    float value = floor(pair < 0.5 ? clock.x : (pair < 1.5 ? clock.y : clock.z));
    // floor() and not fmod(), which can land a hair under a whole number.
    float tens = floor(value / 10.0 + 0.001);
    float digit = ones > 0.5 ? value - tens * 10.0 : tens;
    // The tens of the hours never pass 2 and those of minutes and seconds
    // never pass 5, so their columns are shorter.
    float rows = ones > 0.5 ? 4.0 : (pair < 0.5 ? 2.0 : 3.0);
    float exists = bit < rows - 0.5 ? 1.0 : 0.0;
    float shifted = floor(digit / exp2(bit) + 0.001);
    float on = (shifted - 2.0 * floor(shifted * 0.5 + 0.001)) * exists;

    float3 tint = lerp(accent, highlight, pair * 0.25);
    float dot_ = wx_circle(q, centre, 8.0);
    color = wx_over(color, highlight, wx_stroke(dot_, 1.2, soft) * 0.22 * exists * (1.0 - on));
    color = wx_over(color, tint, sq(saturate(1.0 - dot_ / 5.0)) * 0.45 * on * inside);
    color = wx_over(color, tint, wx_fill(dot_, soft) * on);
    return color;
}
