// Dock: a glass bar of buttons that open things. The module knows how
// many buttons there are, which are filled, their icons and (in its text
// lines) their names. It does not know what any of them opens.
//
// The bar is as long as it is filled: the buttons in use, counted from
// the first, and one more with a plus on it. The widget itself is always
// twelve buttons long; what is past the bar is left clear.
//
// A button lifts and lights under the mouse and sinks while pressed
// (hit_b1 to hit_b12, from the region= lines: 1 under the mouse, 2
// pressed). One whose target is gone is drawn grey.

static const float PITCH = 64.0;     // from one button to the next
static const float EDGE = 14.0;      // from the bar's end to the first button
static const float ICON = 40.0;      // an icon's side
static const float ROW = 38.0;       // the icons' middle, from the top

// How many buttons the bar shows: those filled from the first without a
// gap, and the one after them.
float shown_buttons()
{
    float run = 0.0;
    float open_run = 1.0;
    for (int n = 1; n <= 12; n++)
    {
        open_run *= launch_filled(n);
        run += open_run;
    }
    return min(run + 1.0, 12.0);
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(796.0, 92.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float shown = shown_buttons();
    // The bar: as long as the buttons shown, and shorter without names.
    float2 bar = float2(EDGE * 2.0 + PITCH * shown, opt_names > 0.5 ? 92.0 : 76.0);
    float card = wx_box(q, bar * 0.5, bar * 0.5 - 3.0, 18.0);
    // Lit while the mouse is over the bar itself, not the clear part.
    float2 m = mouse / resolution * size;
    float over = step(m.x, bar.x) * step(m.y, bar.y) * step(0.0, m.x) * step(0.0, m.y);
    float lit = over * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass * opt_frame);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft) * opt_frame);

    // Which button this point belongs to.
    float place = floor((q.x - EDGE) / PITCH);
    if (place < 0.0 || place >= shown) return color;
    int n = (int)place + 1;
    float hits[12] = { hit_b1, hit_b2, hit_b3, hit_b4, hit_b5, hit_b6, hit_b7, hit_b8, hit_b9, hit_b10, hit_b11, hit_b12 };
    float hit = hits[(int)place];
    float under = step(0.5, hit);
    float pressed = step(1.5, hit);
    float filled = launch_filled(n);
    float broken = launch_broken(n);

    // The light under a button the mouse is on; stronger while pressed.
    float2 centre = float2(EDGE + PITCH * (place + 0.5), ROW);
    float plate_tall = opt_names > 0.5 ? 38.0 : 30.0;
    float plate = wx_box(q, float2(centre.x, 8.0 + plate_tall), float2(PITCH * 0.5 - 3.0, plate_tall), 12.0);
    color = wx_over(color, opt_tint, wx_fill(plate, soft) * under * (0.14 + 0.12 * pressed));

    // The icon: a little larger and higher under the mouse, a little
    // smaller and lower while pressed.
    float side = ICON * (pressed > 0.5 ? 0.92 : (under > 0.5 ? 1.10 : 1.0));
    float2 at = centre + float2(0.0, pressed > 0.5 ? 1.0 : -2.0 * under);
    float4 icon = launch_icon(n, (q - at) / side + 0.5) * filled;
    // One whose target is gone: grey and faint.
    float grey = dot(icon.rgb, float3(0.3, 0.6, 0.1));
    icon = lerp(icon, float4(grey, grey, grey, icon.a) * 0.45, broken);
    // A filled button with no picture to show: a plain tile.
    float bare = filled * (1.0 - step(0.01, launch_icon(n, float2(0.5, 0.5)).a));
    color = wx_over(color, float3(0.32, 0.32, 0.35), wx_fill(wx_box(q, at, float2(side, side) * 0.42, 8.0), soft) * bare * 0.6);
    // The icon's colour is already multiplied by its alpha: lay it over.
    color = float4(icon.rgb + color.rgb * (1.0 - icon.a), icon.a + color.a * (1.0 - icon.a));

    // An empty button: a quiet dashed square with a plus in it, in the
    // rim's colour under the mouse.
    if (filled < 0.5)
    {
        float2 d = q - centre;
        float ring = abs(wx_box(d, float2(0.0, 0.0), float2(17.0, 17.0), 7.0)) - 0.7;
        float dash = step(0.5, frac((abs(d.x) > abs(d.y) ? d.y : d.x) / 7.0 + 0.25));
        float plus = min(wx_box(d, float2(0.0, 0.0), float2(6.0, 0.8), 0.4), wx_box(d, float2(0.0, 0.0), float2(0.8, 6.0), 0.4));
        float3 ink = lerp(float3(0.62, 0.62, 0.66), opt_tint, under);
        float strength = lerp(0.45, 1.0, under);
        color = wx_over(color, ink, wx_fill(ring, soft) * dash * strength);
        color = wx_over(color, ink, wx_fill(plus, soft) * strength);
    }
    return color;
}
