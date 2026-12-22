#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

[[visible]] void petalDrift(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float t = p.uniforms().custom_parameter().w;
    float wave = length(q.xz) * 2.5;
    float phase = t * 1.34 + dot(q.xz, float2(0.74, 1.75));
    float flex = 0.046 * sin(phase - wave) + 0.022 * cos(t * 0.57 + q.x);
    float3 delta = float3(-q.z * flex, 0.22 * cos(phase) + flex, q.x * flex);
    delta.xz += q.xz * (0.035 * cos(t * 1.45 - wave * 0.35));
    p.geometry().set_model_position_offset(delta);
}

[[visible]] void titleFilament(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float3 q = p.geometry().model_position();
    float r = length(q.xz);
    float t = ink.w;
    float core = exp(-24.0 * abs(uv.x - 0.50));
    float fringe = pow(saturate(cos(6.283185 * uv.x)), 8.0);
    float rib = core + 0.32 * fringe;
    float plume = pow(saturate(sin(16.0 * r - 3.2 * t + 2.1 * q.x)), 9.0);
    float arc = pow(saturate(cos(dot(q.xz, float2(cos(t*0.4),sin(t*0.4))) - t)), 4.0);
    float3 hue = mix(float3(0.075,0.15,0.44), ink.rgb, 0.35 + 0.55 * arc);
    float base = (0.43 + 0.57 * plume) * (0.09 + 0.44 * rib);
    float3 sparks = float3(0.48,0.89,0.91) * (core * plume * arc);
    float alpha = (0.22 + 0.43 * rib + 0.17 * arc) * (1.0 - smoothstep(3.35,4.59,r));
    p.surface().set_emissive_color(half3(hue * base + sparks));
    p.surface().set_opacity(half(saturate(alpha)));
}
