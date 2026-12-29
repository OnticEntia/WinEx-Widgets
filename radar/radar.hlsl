// Radar: a small map of the open windows on a glass card. Each window is
// an outline where it stands, the one in use is filled in its own colour,
// and the number at the top right is how many there are (WinEx passes on
// the 16 nearest the front).
//
// A widget is told where the windows are, measured from its own top-left
// corner, but not how large the desktop is. So the map shows the area the
// windows and this widget cover between them: with a window maximised, or
// the widget in a corner, that is the screen.

// A window's rectangle, x y width height, placed on the map.
float4 on_map(float4 rect, float2 low, float scale, float2 corner)
{
    return float4(corner + (rect.xy - low) * scale, rect.zw * scale);
}

// Distance to a rectangle given as x y width height, corners rounded.
float outline(float2 q, float4 rect, float radius)
{
    float2 half_size = max(rect.zw * 0.5, float2(1.0, 1.0));
    return wx_box(q, rect.xy + rect.zw * 0.5, half_size, min(radius, min(half_size.x, half_size.y)));
}

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 200.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // How many windows, at the top right.
    int count = (int)clamp(window_count, 0.0, 16.0);
    float digits = count > 9 ? 2.0 : 1.0;
    float wide = wx_number_width(13.0, digits);
    float number = wx_number(q, float2(280.0 - wide, 14.0), 13.0, (float)count, digits);
    color = wx_over(color, opt_focus, wx_fill(number - 0.8, soft));

    // The area to map: this widget, and every window, in screen pixels
    // measured from the widget's corner.
    float2 low = float2(0.0, 0.0);
    float2 high = resolution;
    for (int i = 0; i < 16; i++)
    {
        if (i < count && windows[i].z > 0.5)
        {
            low = min(low, windows[i].xy);
            high = max(high, windows[i].xy + windows[i].zw);
        }
    }

    // Fitted into the card under the title, keeping its proportions.
    float2 room_at = float2(18.0, 38.0);
    float2 room = float2(264.0, 144.0);
    float2 span = max(high - low, float2(1.0, 1.0));
    float scale = min(room.x / span.x, room.y / span.y);
    // With nothing open the widget is all there is: keep its mark small.
    scale = min(scale, room.x * 0.28 / max(resolution.x, 1.0));
    float2 corner = room_at + (room - span * scale) * 0.5;

    // The mapped area itself, faintly.
    float4 area = float4(corner, span * scale);
    color = wx_over(color, float3(1.0, 1.0, 1.0), wx_fill(outline(q, area, 4.0), soft) * 0.04);
    color = wx_over(color, opt_tint, wx_stroke(outline(q, area, 4.0), 0.8, soft) * 0.3);

    // This widget: a small filled mark.
    float4 me = on_map(float4(0.0, 0.0, resolution), low, scale, corner);
    color = wx_over(color, opt_tint, wx_fill(outline(q, me, 1.5), soft) * 0.45 * opt_here);

    // The windows, from the back to the front, so the nearer cover the
    // farther as they do on the screen.
    for (int k = 15; k >= 0; k--)
    {
        if (k < count && windows[k].z > 0.5)
        {
            float d = outline(q, on_map(windows[k], low, scale, corner), 2.5);
            color = wx_over(color, float3(0.05, 0.05, 0.07), wx_fill(d, soft) * 0.92);
            color = wx_over(color, opt_tint, wx_fill(d, soft) * 0.10);
            color = wx_over(color, opt_tint, wx_stroke(d, 1.1, soft) * 0.85);
        }
    }

    // The window in use, over the rest.
    if (focus_on > 0.5 && focus_rect.z > 0.5)
    {
        float d = outline(q, on_map(focus_rect, low, scale, corner), 2.5);
        color = wx_over(color, opt_focus, wx_fill(d, soft) * 0.30);
        color = wx_over(color, opt_focus, wx_stroke(d, 1.4, soft));
        color = wx_over(color, opt_focus, wx_glow(d, 5.0) * 0.14);
    }
    return color;
}
