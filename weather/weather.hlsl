// Weather: a glass card with a picture of the sky. The numbers and words
// come from the text= lines in module.txt; this shader draws the card and
// the picture, from the `weather` and `sky` readings:
//
//   weather.x  0 none, 1 clear, 2 cloud, 3 fog, 4 drizzle, 5 rain,
//              6 freezing rain, 7 snow, 8 storm, 9 hail
//   weather.y  how hard, or how thick the cloud: 0 to 1
//   sky.x      1 by day, 0 by night

static const float3 SUN = float3(1.0, 0.78, 0.26);
static const float3 MOON = float3(0.86, 0.89, 1.0);
static const float3 CLOUD = float3(0.90, 0.92, 0.96);
static const float3 WATER = float3(0.45, 0.72, 1.0);
static const float3 ICE = float3(0.80, 0.94, 1.0);

float cloud_shape(float2 p, float2 c, float s)
{
    float d = wx_circle(p, c + float2(-0.075, 0.025) * s, 0.065 * s);
    d = min(d, wx_circle(p, c + float2(0.0, -0.025) * s, 0.09 * s));
    d = min(d, wx_circle(p, c + float2(0.085, 0.03) * s, 0.06 * s));
    d = min(d, wx_box(p, c + float2(0.005, 0.05) * s, float2(0.085, 0.04) * s, 0.038 * s));
    return d;
}

float4 widget(float2 uv, float2 px)
{
    // p runs 0..1 down the card and 0..aspect across it, so shapes stay
    // round whatever the card's proportions.
    float aspect = resolution.x / max(resolution.y, 1.0);
    float2 p = float2(uv.x * aspect, uv.y);
    float soft = 1.5 / resolution.y;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(p, float2(aspect * 0.5, 0.5), float2(aspect * 0.5 - 0.03, 0.47), 0.09);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 0.008, soft));

    float kind = weather.x;
    bool day = sky.x > 0.5;
    float2 c = float2(0.40, 0.40);

    if (kind < 0.5)
    {
        // No reading: the outline of a cloud, waiting.
        color = wx_over(color, CLOUD, wx_stroke(cloud_shape(p, c, 1.25), 0.010, soft) * 0.35);
        return color;
    }

    // The sun or the moon: alone in a clear sky, behind the cloud in a
    // partly cloudy one.
    bool partly = kind > 1.5 && kind < 2.5 && weather.y < 0.7;
    if (kind < 1.5 || partly)
    {
        float2 at = partly ? c + float2(0.08, -0.07) : c;
        float size = partly ? 0.75 : 1.0;
        if (day)
        {
            color = wx_over(color, SUN, wx_fill(wx_circle(p, at, 0.105 * size), soft));
            for (int i = 0; i < 8; i++)
            {
                float turn = (i + frac(time * 0.01)) / 8.0;
                float ray = wx_segment(p, wx_hand(at, turn, 0.15 * size), wx_hand(at, turn, 0.195 * size));
                color = wx_over(color, SUN, wx_fill(ray - 0.011 * size, soft));
            }
        }
        else
        {
            float moon = max(wx_circle(p, at, 0.125 * size), -wx_circle(p, at + float2(0.06, -0.045) * size, 0.105 * size));
            color = wx_over(color, MOON, wx_fill(moon, soft));
        }
    }

    if (kind > 2.5 && kind < 3.5)
    {
        // Fog: bars of mist.
        for (int i = 0; i < 4; i++)
        {
            float y = c.y - 0.12 + i * 0.085;
            float inset = (i % 2) * 0.04 + 0.01 * sin(time * 0.4 + i);
            float bar = wx_segment(p, float2(c.x - 0.15 + inset, y), float2(c.x + 0.13 + inset, y));
            color = wx_over(color, CLOUD, wx_fill(bar - 0.016, soft) * (0.85 - i * 0.12));
        }
        return color;
    }

    if (kind > 1.5)
    {
        float2 at = kind > 3.5 ? c + float2(0.0, -0.07) : c;
        float3 shade = kind > 7.5 ? CLOUD * 0.62 : CLOUD;
        color = wx_over(color, shade, wx_fill(cloud_shape(p, at, kind > 3.5 ? 1.2 : 1.35), soft));
    }

    // What falls out of the cloud.
    float top = c.y + 0.075;
    if (kind > 7.5)
    {
        // A bolt, and hailstones beside it when there is hail.
        float bolt = wx_segment(p, float2(c.x + 0.035, top - 0.01), float2(c.x - 0.03, top + 0.10));
        bolt = min(bolt, wx_segment(p, float2(c.x - 0.03, top + 0.10), float2(c.x + 0.03, top + 0.10)));
        bolt = min(bolt, wx_segment(p, float2(c.x + 0.03, top + 0.10), float2(c.x - 0.02, top + 0.22)));
        color = wx_over(color, SUN, wx_fill(bolt - 0.013, soft));
        if (kind > 8.5)
        {
            for (int i = 0; i < 2; i++)
            {
                float2 stone = float2(c.x - 0.11 + i * 0.21, top + 0.05 + 0.12 * frac(time * 0.9 + i * 0.5));
                color = wx_over(color, ICE, wx_fill(wx_circle(p, stone, 0.02), soft));
            }
        }
    }
    else if (kind > 6.5)
    {
        // Snow: flakes drifting down.
        for (int i = 0; i < 3; i++)
        {
            float fall = frac(time * 0.25 + i * 0.37);
            float2 flake = float2(c.x - 0.085 + i * 0.085 + 0.012 * sin(time + i * 2.0), top + 0.03 + 0.15 * fall);
            float fade = smoothstep(0.0, 0.15, fall) * smoothstep(1.0, 0.75, fall);
            color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(wx_circle(p, flake, 0.021), soft) * fade);
        }
    }
    else if (kind > 3.5)
    {
        // Drizzle, rain and freezing rain: slanted drops, more of them and
        // longer the harder it rains.
        float3 drop = kind > 5.5 ? ICE : WATER;
        float reach = kind < 4.5 ? 0.035 : 0.06;
        for (int i = 0; i < 4; i++)
        {
            float fall = frac(time * 0.7 + i * 0.29);
            float2 head = float2(c.x - 0.10 + i * 0.07 - 0.03 * fall, top + 0.03 + 0.13 * fall);
            float line_ = wx_segment(p, head, head + float2(0.35, -1.0) * reach);
            float fade = smoothstep(0.0, 0.2, fall) * smoothstep(1.0, 0.7, fall);
            color = wx_over(color, drop, wx_fill(line_ - 0.011, soft) * fade);
        }
    }
    return color;
}
