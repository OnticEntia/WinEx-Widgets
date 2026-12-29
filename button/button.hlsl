// Button: one glass tile that opens a thing. The module knows whether its
// button is filled, its icon and (in its text line) its name. It does not
// know what it opens.
//
// The tile lights and its icon grows under the mouse, and sinks while
// pressed (hit_b1, from the region= line: 1 under the mouse, 2 pressed).
// Empty, it is a quiet dashed outline with a plus; with its target gone,
// the icon is grey. It is drawn with few and heavy lines, to stay clear
// when the widget is made small.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(88.0, 106.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float under = step(0.5, hit_b1);
    float pressed = step(1.5, hit_b1);
    float filled = launch_filled(1);
    float broken = launch_broken(1);

    // The tile: a rounded square, or a circle.
    float2 centre = float2(44.0, 44.0);
    float tile = opt_shape > 0.5 ? wx_circle(q, centre, 40.0) : wx_box(q, centre, float2(40.0, 40.0), 18.0);
    float lit = under * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * (0.05 * lit + 0.10 * pressed), wx_fill(tile, soft) * opt_glass * opt_frame);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(tile, 2.0, soft) * opt_frame);
    // Without the frame, a soft light under the icon while the mouse is on it.
    color = wx_over(color, opt_tint, wx_fill(tile + 6.0, soft) * under * (0.14 + 0.12 * pressed) * (1.0 - opt_frame));

    // The icon: a little larger under the mouse, a little smaller while
    // pressed.
    float side = 48.0 * (pressed > 0.5 ? 0.92 : (under > 0.5 ? 1.08 : 1.0));
    float4 icon = launch_icon(1, (q - centre) / side + 0.5) * filled;
    // Its target gone: grey and faint.
    float grey = dot(icon.rgb, float3(0.3, 0.6, 0.1));
    icon = lerp(icon, float4(grey, grey, grey, icon.a) * 0.45, broken);
    // Filled, with no picture to show: a plain tile.
    float bare = filled * (1.0 - step(0.01, launch_icon(1, float2(0.5, 0.5)).a));
    color = wx_over(color, float3(0.32, 0.32, 0.35), wx_fill(wx_box(q, centre, float2(side, side) * 0.42, 9.0), soft) * bare * 0.6);
    // The icon's colour is already multiplied by its alpha: lay it over.
    color = float4(icon.rgb + color.rgb * (1.0 - icon.a), icon.a + color.a * (1.0 - icon.a));

    // Empty: a dashed outline and a plus, in the rim's colour under the mouse.
    if (filled < 0.5)
    {
        float2 d = q - centre;
        float ring = abs(wx_box(d, float2(0.0, 0.0), float2(21.0, 21.0), 8.0)) - 1.0;
        float dash = step(0.5, frac((abs(d.x) > abs(d.y) ? d.y : d.x) / 8.8 + 0.75));
        float plus = min(wx_box(d, float2(0.0, 0.0), float2(8.0, 1.1), 0.5), wx_box(d, float2(0.0, 0.0), float2(1.1, 8.0), 0.5));
        float3 ink = lerp(float3(0.62, 0.62, 0.66), opt_tint, under);
        float strength = lerp(0.5, 1.0, under);
        // Inside a frame the dashes would be a second outline: the plus is enough.
        color = wx_over(color, ink, wx_fill(ring, soft) * dash * strength * (1.0 - opt_frame));
        color = wx_over(color, ink, wx_fill(plus, soft) * strength);
    }
    return color;
}
