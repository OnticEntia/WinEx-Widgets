// Sound ring: a round glass face, like the clock's, with the sound that
// plays set round a ring as rays. The lowest pitches are at the top and
// the highest at the bottom, the same on both sides, and the ring swells a
// little with the bass.
//
// While nothing is listened to for this widget (sound_on is 0: the user
// has not allowed it, or there is no output) every level is 0. The rays
// then rest as a circle of short dim marks round a still ring.

static const float RAYS = 72.0;

float4 widget(float2 uv, float2 px)
{
    // Units of widget width: the face is round whatever the widget's shape.
    float2 p = px / resolution.x;
    float soft = 1.5 / resolution.x;
    float2 centre = float2(0.5, 0.5);
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    // The face.
    float face = wx_circle(p, centre, 0.47);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(face, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(face, 0.007, soft));

    // The ring the rays stand on. It swells with the bass.
    float swell = 0.022 * saturate(sound.y) * opt_pulse;
    float inner = 0.17 + swell;
    float ring = abs(wx_circle(p, centre, inner - 0.016)) - 0.004;
    color = wx_over(color, opt_tint, wx_fill(ring, soft) * lerp(0.35, 0.9, sound_on));
    color = wx_over(color, opt_tint, wx_glow(ring, 0.03) * 0.30 * saturate(sound.y) * wx_fill(face, soft));

    // Which ray this point is nearest to, and the pitch it stands for:
    // 0 at twelve o'clock, down both sides to 1 at six.
    float turn = wx_turn(p, centre);
    float slot = floor(turn * RAYS) + 0.5;
    float ray_turn = slot / RAYS;
    float pitch = 1.0 - abs(ray_turn * 2.0 - 1.0);
    float loud = saturate(wx_spectrum(pitch));

    // The ray: from the ring outwards, never shorter than a small mark.
    float longest = 0.44 - inner;
    float reach = inner + max(0.014, longest * loud);
    float ray = wx_segment(p, wx_hand(centre, ray_turn, inner), wx_hand(centre, ray_turn, reach)) - 0.0048;

    // Its colour goes by how far out a point is, not by the ray.
    float out_far = saturate((distance(p, centre) - inner) / longest);
    float3 paint = lerp(opt_ray, opt_top, smoothstep(0.45, 1.0, out_far));
    float awake = lerp(0.50, 1.0, sound_on);
    color = wx_over(color, paint, wx_fill(ray, soft) * awake * (0.80 + 0.20 * loud));
    color = wx_over(color, paint, wx_glow(ray, 0.012) * 0.10 * loud * sound_on * wx_fill(face, soft));
    return color;
}
