// Day ring: one turn of the ring is one day, midnight at the top. The
// number is the share of the day that has passed.

// Distance to a whole number of one or two digits, `origin` its top-left
// corner. The digits are worked out here with floor() alone, because
// fmod() can land a hair under a whole number on the graphics card.
float small_number(float2 q, float2 origin, float height, float value, int digits)
{
    float cell = height * 0.5;
    float tens = floor(value / 10.0 + 0.001);
    float ones = floor(value - tens * 10.0 + 0.5);
    float2 at = (q - origin) / cell;
    if (digits < 2)
    {
        return wx_digit(at, (int)ones) * cell;
    }
    return min(wx_digit(at, (int)tens), wx_digit(at - float2(1.3, 0.0), (int)ones)) * cell;
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(200.0, 200.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float2 centre = size * 0.5;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float face = wx_circle(q, centre, 95.0);
    float inside = wx_fill(face, soft);
    color = wx_over(color, float3(0.02, 0.02, 0.03), inside * 0.74);
    color = wx_over(color, accent * 0.55, wx_stroke(face, 1.6, soft));

    // Twenty-four hour marks; every sixth is longer.
    float slot = floor(wx_turn(q, centre) * 24.0 + 0.5);
    float inner = fmod(slot, 6.0) < 0.5 ? 79.0 : 83.0;
    float mark = wx_segment(q, wx_hand(centre, slot / 24.0, inner), wx_hand(centre, slot / 24.0, 87.0));
    color = wx_over(color, highlight, wx_fill(mark - 0.7, soft) * 0.5);

    // The ring, a knob at its end and a little light around the knob.
    float amount = saturate(clock.x / 24.0);
    const float radius = 68.0;
    color = wx_over(color, accent * 0.22, wx_stroke(wx_circle(q, centre, radius), 7.0, soft));
    float arc = wx_arc(q, centre, radius, amount);
    color = wx_over(color, accent, wx_fill(arc - 3.5, soft));
    float knob = wx_circle(q, wx_hand(centre, amount, radius), 6.0);
    color = wx_over(color, accent, wx_glow(knob, 6.0) * 0.4 * inside);
    color = wx_over(color, highlight, wx_fill(knob, soft));

    // The share of the day gone, 0 to 99.
    float percent = min(floor(amount * 100.0), 99.0);
    float height = 40.0;
    float2 corner = float2(centre.x - wx_number_width(height, 2) * 0.5, 74.0);
    color = wx_over(color, highlight, wx_fill(small_number(q, corner, height, percent, 2) - 1.8, soft));
    return color;
}
