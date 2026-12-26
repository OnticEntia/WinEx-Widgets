// UniFi Network: a ring that fills with the share of devices online, and
// the number of clients beside it. The numbers themselves are text= lines
// in module.txt; they come from the console (net_up, net_devices,
// net_clients). Before they are known the ring is an empty outline.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(300.0, 150.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, opt_tint * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // The ring: how many of the devices are online.
    float2 centre = float2(62.0, 86.0);
    float known = net_has_up * net_has_devices * step(0.5, net_devices);
    float share = known > 0.5 ? saturate(net_up / max(net_devices, 1.0)) : 0.0;
    bool trouble = known > 0.5 && net_up < net_devices - 0.5;
    float3 ring = trouble ? opt_alert : opt_tint;
    float track = abs(wx_circle(q, centre, 38.0)) - 2.5;
    color = wx_over(color, ring * 0.22, wx_fill(track, soft));
    float filled = wx_arc(q, centre, 38.0, share) - 2.5;
    color = wx_over(color, ring, wx_fill(filled, soft) * known);
    color = wx_over(color, ring, wx_glow(filled, 5.0) * 0.16 * known);

    // A dot by the title: steady while the reading is live, slow blink while
    // it is not, in the alert colour when a device is offline.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(280.0, 20.0), 3.5);
    color = wx_over(color, trouble || live < 0.5 ? opt_alert : opt_tint, wx_fill(dot, soft) * beat);

    // A hairline between the ring and the clients.
    float rule = wx_segment(q, float2(116.0, 44.0), float2(116.0, 128.0));
    color = wx_over(color, opt_tint, wx_fill(rule - 0.5, soft) * 0.35);
    return color;
}
