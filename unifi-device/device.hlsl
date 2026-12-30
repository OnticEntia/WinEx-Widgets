// UniFi Device: rounded glass card showing CPU and memory bars for a single
// UniFi Network device, plus status dot and rules framing header and uplink.

float4 widget(float2 uv, float2 px)
{
    float2 size = float2(260.0, 168.0);
    float2 q = uv * size;
    float soft = 1.5 * size.x / resolution.x;
    float4 color = float4(0.0, 0.0, 0.0, 0.0);

    float card = wx_box(q, size * 0.5, size * 0.5 - 3.0, 18.0);
    float lit = wx_hover() * 0.35;
    float3 rim_col = lerp(opt_tint, wx_alert.rgb, wx_alert.w);
    color = wx_over(color, float3(0.02, 0.02, 0.03) + opt_tint * 0.05 * lit, wx_fill(card, soft) * opt_glass);
    color = wx_over(color, rim_col * (0.55 + lit), wx_stroke(card, 1.6, soft));

    // Status dot: steady while live, pulsing otherwise, alert colour on trouble.
    float live = step(1.5, net_state) * step(net_state, 2.5);
    float beat = live > 0.5 ? 1.0 : 0.35 + 0.35 * sin(time * 2.0);
    float dot = wx_circle(q, float2(240.0, 21.0), 3.5);
    color = wx_over(color, (wx_alert.w > 0.5 || live < 0.5) ? opt_alert : opt_tint, wx_fill(dot, soft) * beat);

    // Header and footer hairlines.
    float top_rule = wx_segment(q, float2(18.0, 50.0), float2(242.0, 50.0));
    float bot_rule = wx_segment(q, float2(18.0, 127.0), float2(242.0, 127.0));
    color = wx_over(color, opt_tint, wx_fill(top_rule - 0.5, soft) * 0.30);
    color = wx_over(color, opt_tint, wx_fill(bot_rule - 0.5, soft) * 0.30);

    // Rounded horizontal bars for CPU and memory utilization.
    float bar_x = 18.0;
    float bar_w = 224.0;
    float bar_h = 7.0;
    float bar_r = 3.5;

    float cpu_track = wx_box(q, float2(bar_x + bar_w * 0.5, 79.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
    color = wx_over(color, opt_tint * 0.22, wx_fill(cpu_track, soft));
    float cpu_share = net_has_cpu * saturate(net_cpu / 100.0);
    float cpu_w = max(bar_w * cpu_share, bar_h);
    float cpu_fill = wx_box(q, float2(bar_x + cpu_w * 0.5, 79.5), float2(cpu_w * 0.5, bar_h * 0.5), bar_r);
    float3 cpu_col = cpu_share > 0.85 ? opt_alert : opt_tint;
    float cpu_on = step(0.005, cpu_share);
    color = wx_over(color, cpu_col, wx_fill(cpu_fill, soft) * cpu_on);
    color = wx_over(color, cpu_col, wx_glow(cpu_fill, 5.0) * 0.16 * cpu_on);

    float mem_track = wx_box(q, float2(bar_x + bar_w * 0.5, 110.5), float2(bar_w * 0.5, bar_h * 0.5), bar_r);
    color = wx_over(color, opt_tint * 0.22, wx_fill(mem_track, soft));
    float mem_share = net_has_mem * saturate(net_mem / 100.0);
    float mem_w = max(bar_w * mem_share, bar_h);
    float mem_fill = wx_box(q, float2(bar_x + mem_w * 0.5, 110.5), float2(mem_w * 0.5, bar_h * 0.5), bar_r);
    float3 mem_col = mem_share > 0.85 ? opt_alert : lerp(opt_tint, highlight, 0.45);
    float mem_on = step(0.005, mem_share);
    color = wx_over(color, mem_col, wx_fill(mem_fill, soft) * mem_on);
    color = wx_over(color, mem_col, wx_glow(mem_fill, 5.0) * 0.16 * mem_on);

    return color;
}
