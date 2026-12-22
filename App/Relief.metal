#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Static geometry is evaluated once in Swift. Only the light moves over it.
[[visible]] void reefStill(realitykit::geometry_parameters p) {
    p.geometry().set_model_position_offset(float3(0));
}

[[visible]] void reefFace(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float t = p.uniforms().time() * 0.22;
    float2 caustic = q.xz * 0.56 + q.y * 0.073;
    caustic += 0.78 * sin(caustic.yx + float2(t, -t));
    caustic += 0.42 * sin(2.1 * caustic.yx + float2(-t, t) + 2.0);
    float bands = sin(caustic.x - caustic.y);
    float light = 1.0 - smoothstep(0.0, 0.28, abs(bands));
    float pool = 0.5 + 0.5 * cos(caustic.x * 0.76 + caustic.y);
    float3 deep = float3(0.002, 0.005, 0.018);
    float top = smoothstep(-11.8, -3.4, q.y);
    float scatter = 1.0 - 0.55 * ink.w;
    float3 col = deep + ink.xyz * scatter * (0.008 + 0.022 * pool + light * 0.013);
    if (q.y > -12.00) {
        float3 n = normalize(p.geometry().normal());
        float facing = abs(dot(n, normalize(float3(-0.49, 0.78, 0.36))));
        float strata = q.y * 1.7 + 0.30 * sin(2.2 * q.z + q.x) + 0.11 * sin(6.6 * q.x);
        float3 mineral = mix(ink.xyz, float3(0.24, 0.39, 0.65), 0.24);
        float streak = 1.0 - smoothstep(0.0, 0.16, abs(sin(4.0 * strata)));
        float ridges = 0.5 + 0.5 * cos(6.2 * strata);
        float fissure = 1.0 - smoothstep(0.0, 0.08, abs(cos(strata + 0.5 * sin(q.z))));
        float sparks = 0.5 + 0.5 * cos(4.0 * q.z + q.x + 2.0 * t);
        float veins = streak * 0.022 + fissure * sparks * sparks * 0.066;
        float3 roof = mineral * (0.011 + 0.021 * ridges + 0.039 * facing + 0.037 * light);
        roof += mix(mineral, float3(0.84, 0.53, 0.42), 0.53) * veins;
        col = mix(col, deep + roof * scatter, top);
    }
    col *= 1.0 - 0.60 * smoothstep(21.3, 25.0, length(q.xz));
    p.surface().set_emissive_color(half3(col));
}

[[visible]] void reefBoundary(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 pos = p.geometry().world_position().xz;
    float edge = exp(-12.0 * abs(length(pos) - 22.0));
    float wave = 0.8 + 0.18 * cos(7.0 * pos.y - p.uniforms().time() * 1.3);
    p.surface().set_emissive_color(half3(ink.xyz * 0.41));
    p.surface().set_opacity(half(edge * wave));
}

[[visible]] void vaultSkin(realitykit::surface_parameters p) {
    float4 eye = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float3 n = normalize(p.geometry().normal());
    float2 uv = p.geometry().uv0();
    float t = p.uniforms().time();
    float2 offset = q.xz - eye.xy - eye.zw * q.y;
    float distanceFromHero = length(offset);
    float opening = smoothstep(1.95, 4.65, distanceFromHero);
    float rim = 1.0 - saturate(abs(dot(n, normalize(p.geometry().view_direction()))));
    float nacre = 0.5 + 0.5 * sin(19.0 * uv.y + 3.2 * q.x + 6.0 * rim);
    float flutes = abs(sin(25.13274 * uv.x + 0.4 * cos(11.0 * uv.y)));
    float veins = 1.0 - smoothstep(0.0, 0.28, flutes);
    float arc = pow(saturate(cos(4.0 * q.x + 1.5 * q.y - 1.4 * t)), 7.0);
    float signal = pow(saturate(cos(2.8 * distanceFromHero - 3.6 * t)), 5.0);
    float3 base = mix(float3(0.065, 0.18, 0.26), float3(0.16, 0.08, 0.26), nacre);
    float3 shell = base * (0.32 + rim * rim * 1.36 + veins * 0.67);
    shell += float3(0.27, 0.63, 0.64) * (0.13 + arc * 0.78 + 0.58 * signal) * veins;
    float shade = smoothstep(-5.3, 1.5, q.y);
    shell *= 0.28 + 0.72 * shade;
    float opacity = (0.52 + 0.29 * rim + 0.18 * veins) * opening;
    p.surface().set_emissive_color(half3(shell));
    p.surface().set_opacity(half(opacity));
}

// A slow pressure wave propagates from the trunk to each pectoral tip. The
// tactile train trails by a quarter cycle and flexes independently of the wings.
[[visible]] void pilgrimStroke(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float t = p.uniforms().time();
    float wing = smoothstep(1.02, 4.1, abs(q.x));
    float tail = smoothstep(0.85, 6.82, q.z);
    float stroke = t * 1.32 - 0.70 * abs(q.x) - q.z * 0.66;
    float3 shift = float3(0.0);
    shift.y = 1.27 * wing * cos(stroke) + 0.37 * tail * sin(1.8 * t - q.z);
    shift.x = 0.61 * tail * sin(t * 1.35 - q.z * 1.2) - 0.108 * wing * q.x * cos(stroke);
    shift.z = 0.20 * wing * sin(stroke) - 0.11 * sin(1.5 * t) * smoothstep(2.7, 3.9, -q.z);
    p.geometry().set_model_position_offset(shift);
}

[[visible]] void pilgrimSkin(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float t = p.uniforms().time();
    float2 uv = p.geometry().uv0();
    float3 n = normalize(p.geometry().normal());
    float rim = 1.0 - saturate(abs(dot(n, normalize(p.geometry().view_direction()))));
    float wave = 0.5 + 0.5 * cos(6.28318 * uv.y + 1.2 * t);
    float bars = pow(saturate(cos(50.26548 * uv.x + 3.50 * uv.y)), 9.0);
    float edge = pow(saturate(1.0 - 9.0 * min(uv.x, 1.0 - uv.x)), 2.0);
    float3 blue = mix(ink.xyz, float3(0.13, 0.33, 0.55), 0.44);
    float flash = pow(saturate(cos(18.84954 * uv.y - 2.8 * t)), 15.0);
    float3 light = blue * (0.007 + 0.021 * wave + 0.028 * bars + 0.048 * rim * rim);
    light += float3(0.22, 0.61, 0.84) * (edge * 0.112 + bars * flash * 0.27);
    p.surface().set_emissive_color(half3(float3(0.001, 0.005, 0.018) + light * (1.0 - 0.45 * ink.w)));
}
