// Weather: a glass card with a picture of the sky, and rain, snow, fog and
// storms across the desktop behind it. The numbers and words on the card
// come from the text= lines in module.txt; this shader draws the pictures.
//
// What it knows comes from the values module.txt reads from Open-Meteo:
// net_code (the WMO weather code), net_day (1 by day) and net_wind (km/h).
// Until those are known (net_has_code is 0) it draws the outline of a cloud
// and nothing over the desktop. The "Try a sky" option stands in for them.

static const float3 SUN = float3(1.0, 0.78, 0.26);
static const float3 MOON = float3(0.86, 0.89, 1.0);
static const float3 CLOUD = float3(0.90, 0.92, 0.96);
static const float3 DROP = float3(0.45, 0.72, 1.0);
static const float3 WATER = float3(0.74, 0.82, 0.93);
static const float3 ICE = float3(0.80, 0.94, 1.0);
static const float3 SNOW = float3(0.96, 0.97, 1.00);
static const float3 MIST = float3(0.72, 0.75, 0.80);
static const float3 GLOOM = float3(0.02, 0.03, 0.06);

// The sky as a kind and a strength (0 to 1: how hard it falls, or how thick
// the cloud is). Kinds: 0 unknown, 1 clear, 2 cloud, 3 fog, 4 drizzle,
// 5 rain, 6 freezing rain, 7 snow, 8 storm, 9 hail.
float2 sky_now()
{
    // opt_sky is the place of the choice: live, rain, snow, fog, storm, hail.
    if (opt_sky > 4.5) return float2(9.0, 0.9);
    if (opt_sky > 3.5) return float2(8.0, 0.9);
    if (opt_sky > 2.5) return float2(3.0, 0.8);
    if (opt_sky > 1.5) return float2(7.0, 0.7);
    if (opt_sky > 0.5) return float2(5.0, 0.7);
    if (net_has_code < 0.5) return float2(0.0, 0.0);
    float c = net_code;
    if (c < 1.5) return float2(1.0, 0.0);
    if (c < 2.5) return float2(2.0, 0.45);
    if (c < 3.5) return float2(2.0, 1.0);
    if (c < 50.0) return float2(3.0, 0.8);
    if (c < 55.5) return float2(4.0, 0.3 + 0.175 * (c - 51.0));
    if (c < 57.5) return float2(6.0, 0.5);
    if (c < 65.5) return float2(5.0, 0.35 + 0.1625 * (c - 61.0));
    if (c < 67.5) return float2(6.0, c < 66.5 ? 0.6 : 1.0);
    if (c < 75.5) return float2(7.0, 0.35 + 0.1625 * (c - 71.0));
    if (c < 78.0) return float2(7.0, 0.35);
    if (c < 82.5) return float2(5.0, 0.35 + 0.325 * (c - 80.0));
    if (c < 86.5) return float2(7.0, c < 85.5 ? 0.65 : 1.0);
    if (c < 95.5) return float2(8.0, 0.7);
    if (c < 96.5) return float2(9.0, 0.6);
    if (c < 97.5) return float2(8.0, 1.0);
    return float2(9.0, 1.0);
}

bool day_now()
{
    return opt_sky > 0.5 || net_has_day < 0.5 || net_day > 0.5;
}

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

    float2 now = sky_now();
    float kind = now.x;
    bool day = day_now();
    float2 c = float2(0.40, 0.40);

    if (kind < 0.5)
    {
        // No reading: the outline of a cloud, waiting.
        color = wx_over(color, CLOUD, wx_stroke(cloud_shape(p, c, 1.25), 0.010, soft) * 0.35);
        return color;
    }

    // The sun or the moon: alone in a clear sky, behind the cloud in a
    // partly cloudy one.
    bool partly = kind > 1.5 && kind < 2.5 && now.y < 0.7;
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
        float3 drop = kind > 5.5 ? ICE : DROP;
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

// One layer of falling streaks. `cell` is a streak's lane width in pixels,
// `tall` how many lane widths a streak's cell is high, `share` the part of
// the cells that hold a drop.
float streaks(float2 px, float cell, float tall, float speed, float slant, float share, float seed)
{
    float2 p = px / cell;
    p.x += p.y * slant;
    float lane = floor(p.x);
    float shift = hash(float2(lane, seed));
    float y = p.y / tall - time * speed * (0.75 + 0.5 * shift) + shift * 43.0;
    float row = floor(y);
    float t = frac(y);
    float there = step(hash(float2(lane + seed * 7.0, row)), share);
    float side = (frac(p.x) - 0.5) + (hash(float2(row, lane + seed)) - 0.5) * 0.6;
    float thin = exp(-sq(side / 0.07));
    // Bright at the head (the lower end), fading up the tail.
    float along = t * t * smoothstep(1.0, 0.93, t);
    return there * thin * along;
}

// One layer of drifting flakes (or, small and fast, hailstones).
float flakes(float2 px, float cell, float speed, float sway, float size, float share, float seed)
{
    float2 p = px / cell;
    p.y -= time * speed;
    p.x += sin(time * 0.6 + floor(p.y) * 1.7 + seed) * sway + seed * 3.1;
    float2 id = floor(p);
    float2 f = frac(p) - 0.5;
    float2 off = float2(hash(id + seed), hash(id.yx + seed * 2.0 + 5.0)) - 0.5;
    float there = step(hash(id * 1.3 + seed * 11.0), share);
    float d = length(f - off * 0.6);
    float r = size * (0.6 + 0.8 * hash(id + 31.0 + seed));
    return there * smoothstep(r, r * 0.35, d);
}

void lay(inout float4 sum, float3 color, float amount)
{
    amount = saturate(amount);
    sum.rgb += color * amount;
    sum.a += amount;
}

// Across the whole desktop, over the background and under the widgets.
float4 desktop(float2 uv, float2 px)
{
    float2 now = sky_now();
    float kind = now.x;
    float strength = saturate(now.y);
    if (opt_falling < 0.5 || kind < 2.5)
    {
        return float4(0.0, 0.0, 0.0, 0.0);
    }
    float wind = net_has_wind > 0.5 ? net_wind : 14.0;
    float unit = max(resolution.y, 1.0) / 1080.0;
    // Wind leans whatever falls: about 25 degrees in a gale.
    float lean = 0.06 + min(wind, 70.0) / 150.0;
    // The user's say over the effect: its colours, how much falls, how
    // dark the sky goes and how strongly it all shows.
    float3 rain = opt_rain;
    float3 frozen = lerp(opt_rain, ICE, 0.6);
    float3 snow = opt_snow;
    float amount = opt_amount;
    float dim = opt_dim;
    float4 sum = 0.0;

    if (kind > 2.5 && kind < 3.5)
    {
        // Fog: a slow veil, thicker towards the ground.
        float2 q = px / (420.0 * unit);
        float veil = fbm(q + float2(time * 0.015, 0.0)) * 0.6 + fbm(q * 2.3 - float2(time * 0.02, 0.01 * time)) * 0.4;
        lay(sum, MIST, strength * (0.16 + 0.34 * veil) * (0.65 + 0.35 * uv.y));
    }
    else if (kind > 3.5 && kind < 4.5)
    {
        // Drizzle: fine and short.
        float fall = streaks(px, 15.0 * unit, 5.0, 1.5, lean, saturate((0.20 + 0.25 * strength) * amount), 1.0)
                   + streaks(px, 22.0 * unit, 5.0, 1.2, lean, saturate((0.15 + 0.20 * strength) * amount), 2.0) * 0.7;
        lay(sum, rain, fall * (0.16 + 0.10 * strength));
        lay(sum, MIST, 0.05 * strength);
    }
    else if (kind > 4.5 && kind < 6.5)
    {
        // Rain, and freezing rain in a colder colour with a glint.
        bool freezing = kind > 5.5;
        float3 color = freezing ? frozen : rain;
        float share = saturate((0.22 + 0.38 * strength) * amount);
        float fall = streaks(px, 20.0 * unit, 9.0, 1.9, lean, share, 1.0)
                   + streaks(px, 30.0 * unit, 9.0, 1.5, lean, share, 2.0) * 0.75
                   + streaks(px, 46.0 * unit, 9.0, 1.2, lean, share * 0.8, 3.0) * 0.5;
        lay(sum, color, fall * (0.20 + 0.18 * strength));
        lay(sum, GLOOM, (0.06 + 0.10 * strength) * dim);
        if (freezing)
        {
            float glint = flakes(px, 60.0 * unit, 0.0, 0.0, 0.05, 0.25, 9.0) * (0.5 + 0.5 * sin(time * 3.0 + px.x * 0.05));
            lay(sum, ICE, glint * 0.35);
        }
    }
    else if (kind > 6.5 && kind < 7.5)
    {
        // Snow: three depths, the near flakes larger and faster.
        float share = saturate((0.25 + 0.5 * strength) * amount);
        float sway = 0.25 + min(wind, 60.0) / 120.0;
        float fall = flakes(px, 34.0 * unit, 0.9, sway, 0.11, share, 1.0) * 0.55
                   + flakes(px, 58.0 * unit, 0.75, sway, 0.10, share, 2.0) * 0.8
                   + flakes(px, 96.0 * unit, 0.6, sway, 0.09, share * 0.8, 3.0);
        lay(sum, snow, fall * (0.55 + 0.25 * strength));
        lay(sum, MIST, 0.04 + 0.06 * strength);
    }
    else if (kind > 7.5)
    {
        // Thunderstorm: hard rain under a dark sky, lit now and then.
        float fall = streaks(px, 20.0 * unit, 10.0, 2.3, lean + 0.08, saturate(0.6 * amount), 1.0)
                   + streaks(px, 30.0 * unit, 10.0, 1.9, lean + 0.08, saturate(0.6 * amount), 2.0) * 0.75
                   + streaks(px, 46.0 * unit, 10.0, 1.5, lean + 0.08, saturate(0.5 * amount), 3.0) * 0.5;
        lay(sum, rain, fall * 0.34);
        lay(sum, GLOOM, (0.16 + 0.14 * strength) * dim);
        if (kind > 8.5)
        {
            // Hail: small, bright and quick.
            float stones = flakes(px, 44.0 * unit, 4.5, 0.05, 0.07, saturate((0.18 + 0.25 * strength) * amount), 5.0)
                         + flakes(px, 70.0 * unit, 3.6, 0.05, 0.06, saturate((0.18 + 0.25 * strength) * amount), 6.0);
            lay(sum, ICE, stones * 0.8);
        }
        // One flash in each stretch of nine seconds, at a time of its own,
        // with a flicker; brighter towards the top of the screen.
        float stretch = floor(time / 9.0);
        float into = time - stretch * 9.0;
        float at = 1.0 + hash(float2(stretch, 3.0)) * 6.0;
        float since = into - at;
        float flash = since > 0.0 ? exp(-since * 5.0) * (0.55 + 0.45 * sin(since * 55.0)) : 0.0;
        lay(sum, float3(0.86, 0.90, 1.0), flash * strength * (0.30 - 0.18 * uv.y));
    }

    return float4(sum.rgb / max(sum.a, 0.0001), saturate(sum.a * opt_strength));
}
