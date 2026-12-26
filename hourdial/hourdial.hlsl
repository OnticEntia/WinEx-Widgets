// Hour dial: one turn of the dial is one hour (or a half hour or a
// quarter: opt_cycle). A hand stands at the minute and the band from the
// hand round to the top is the time that is left; the number of minutes
// left is in the middle. With "work and break" a turn is half an hour:
// twenty-five minutes of work, then five of break in the highlight colour.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(180.0, 180.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float2 centre = size * 0.5;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float face = wx_circle(q, centre, 86.0);
    float inside = wx_fill(face, soft);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, inside * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(face, 1.6, soft));

    // opt_cycle is the place of the choice: 0 an hour, 1 a half hour, 2 a
    // quarter, 3 work and break. `minutes` is how long one turn takes.
    bool spells = opt_cycle > 2.5;
    float minutes = opt_cycle < 0.5 ? 60.0 : (opt_cycle > 1.5 && opt_cycle < 2.5 ? 15.0 : 30.0);
    float at = clock.y / minutes;
    at -= floor(at);                              // 0..1 round the dial
    // Where the spell we are in ends: the top, or the start of the break.
    float work_end = 25.0 / 30.0;
    bool resting = spells && at >= work_end;
    float end = spells && !resting ? work_end : 1.0;

    // A mark for every minute, a longer one every five.
    float turn = wx_turn(q, centre);
    float slot = floor(turn * minutes + 0.5);
    float fifth = abs(slot - 5.0 * floor(slot / 5.0 + 0.001)) < 0.5 ? 1.0 : 0.0;
    float mark = wx_segment(q, wx_hand(centre, slot / minutes, lerp(78.0, 74.5, fifth)), wx_hand(centre, slot / minutes, 81.0));
    color = wx_over(color, highlight, wx_fill(mark - lerp(0.45, 0.75, fifth), soft) * lerp(0.3, 0.6, fifth) * opt_ticks);

    // The band: faint all the way round, lit from the hand to the end of
    // the spell. Its two straight ends are smoothed by hand.
    float reach = length(q - centre);
    float band = wx_stroke(wx_circle(q, centre, 56.0), 22.0, soft);
    float around = WX_TAU * reach / max(soft, 1e-5);
    float within = saturate((turn - at) * around + 0.5) * saturate((end - turn) * around + 0.5);
    float3 fill = resting ? highlight * 0.85 : opt_tint;
    color = wx_over(color, opt_tint * 0.16, band);
    if (spells && !resting)
    {
        // The break still to come, shown faintly in its own colour.
        color = wx_over(color, highlight * 0.3, band * saturate((turn - work_end) * around + 0.5));
    }
    color = wx_over(color, fill, band * within);

    // The hand at the minute, with a little light on it.
    float hand = wx_segment(q, wx_hand(centre, at, 41.0), wx_hand(centre, at, 71.0));
    color = wx_over(color, fill, wx_glow(hand, 5.0) * 0.35 * inside * opt_glow);
    color = wx_over(color, highlight, wx_fill(hand - 1.3, soft));

    // Whole minutes left in the spell, counted up so that it reads 1 until
    // the very end.
    float left = clamp(ceil((end - at) * minutes - 0.001), 1.0, 60.0);
    int digits = left >= 9.5 ? 2 : 1;
    float height = 30.0;
    float2 corner = float2(centre.x - wx_number_width(height, digits) * 0.5, 67.0);
    color = wx_over(color, highlight, wx_fill(wx_number(q, corner, height, left, digits) - 1.5, soft) * opt_number);
    return color;
}
