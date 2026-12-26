// Square clock: an analogue clock on a square card. The hour marks sit
// along the square's edges, and the seconds are a dot that runs round the
// rim, lighting it behind itself from twelve o'clock.

static const float HALF = 95.0;      // half the card's side
static const float CORNER = 26.0;    // the radius of its corners

// The point at `turn` round the clock on a square of half-side `half_side`
// (so twelve, three, six and nine are at the middles of its edges).
float2 on_square(float2 centre, float turn, float half_side)
{
    float a = turn * WX_TAU;
    float2 direction = float2(sin(a), -cos(a));
    return centre + direction * (half_side / max(abs(direction.x), abs(direction.y)));
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(200.0, 200.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float2 centre = size * 0.5;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, centre, float2(HALF, HALF), CORNER);
    float inside = wx_fill(card, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);

    // opt_seconds is the place of the choice: 0 the rim fills and a dot
    // leads it, 1 the dot alone, 2 neither.
    float second = (opt_sweep > 0.5 ? clock.z : floor(clock.z)) / 60.0;
    float turn = wx_turn(q, centre);
    float rim = wx_stroke(card, 1.6, soft);
    float filling = opt_seconds < 0.5 ? 1.0 : 0.0;
    float behind = turn <= second ? 1.0 : 0.0;
    color = wx_over(color, opt_tint * (lerp(0.55, 0.3, filling) + lit), rim);
    color = wx_over(color, opt_tint, wx_stroke(card, 2.6, soft) * behind * filling);

    // The dot: start outside the card in its direction and step in to the
    // rim, so that it follows the rounded corners.
    if (opt_seconds < 1.5)
    {
        float a = second * WX_TAU;
        float2 inward = -float2(sin(a), -cos(a));
        float2 dot_at = on_square(centre, second, HALF);
        for (int i = 0; i < 4; i++)
        {
            dot_at += inward * wx_box(dot_at, centre, float2(HALF, HALF), CORNER);
        }
        float dot_ = wx_circle(q, dot_at, 3.6);
        color = wx_over(color, opt_tint, wx_glow(dot_, 5.0) * 0.5);
        color = wx_over(color, lerp(opt_tint, highlight, 0.75), wx_fill(dot_, soft));
    }

    // Twelve marks along the edges; the quarters are longer and heavier.
    // opt_marks is the place of the choice: 0 all, 1 quarters only, 2 none.
    float slot = floor(turn * 12.0 + 0.5);
    float quarter = abs(slot - 3.0 * floor(slot / 3.0 + 0.001)) < 0.5 ? 1.0 : 0.0;
    float mark = wx_segment(q, on_square(centre, slot / 12.0, lerp(77.0, 72.0, quarter)), on_square(centre, slot / 12.0, 84.0));
    float shown = opt_marks < 0.5 ? 1.0 : (opt_marks < 1.5 ? quarter : 0.0);
    color = wx_over(color, highlight, wx_fill(mark - lerp(0.9, 1.6, quarter), soft) * lerp(0.55, 0.9, quarter) * shown);

    // Hands: each a slim bar with a short tail behind the centre.
    float hours = wx_segment(q, wx_hand(centre, clock.x / 12.0, -9.0), wx_hand(centre, clock.x / 12.0, 40.0));
    float minutes = wx_segment(q, wx_hand(centre, clock.y / 60.0, -11.0), wx_hand(centre, clock.y / 60.0, 63.0));
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(min(hours - 4.6, minutes - 3.4), soft) * 0.6);
    color = wx_over(color, opt_hands, wx_fill(hours - 3.2, soft));
    color = wx_over(color, opt_hands, wx_fill(minutes - 2.0, soft));
    color = wx_over(color, opt_tint, wx_fill(wx_circle(q, centre, 4.2), soft));
    color = wx_over(color, float3(0.02, 0.02, 0.03), wx_fill(wx_circle(q, centre, 1.6), soft));
    return color;
}
