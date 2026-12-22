#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Taper each tidal stroke at the base of its sepal. A double pulse travels
// around the shell rather than inflating all the eggs in sync.
[[visible]] void cradleBeat(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float t = p.uniforms().time() * 2.45 + dot(p.uniforms().custom_parameter().rgb, float3(2, 4, 6));
    float phase = t + 2.15 * q.z + 1.4 * q.x;
    float pulse = 0.029 * sin(phase) + 0.011 * cos(2.0 * phase);
    float3 drift = float3(q.x * pulse, pulse * 1.85, q.z * pulse);
    p.geometry().set_model_position_offset(drift * smoothstep(-0.88, 0.38, q.y));
}

[[visible]] void eggFilm(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float3 n = normalize(p.geometry().normal());
    float3 eye = normalize(p.geometry().view_direction());
    float edge = 1.0 - saturate(abs(dot(n, eye)));
    float t = p.uniforms().time();
    float rib = pow(saturate(cos(50.2655 * uv.x + 1.5 * cos(3.14159 * uv.y))), 15.0);
    float speck = pow(saturate(sin(72.0 * uv.y + 1.7 * t)), 18.0);
    float shine = pow(saturate(dot(n, normalize(float3(-0.41, 0.83, -0.37)))), 26.0);
    float lum = 0.15 + 0.6 * edge + rib * (0.28 + 0.82 * speck) + ink.w * 0.24;
    float3 color = ink.rgb * lum + float3(0.55,0.87,1.0) * (shine + 0.35 * edge);
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(saturate(0.052 + 0.62*edge*edge + 0.1*rib + 0.36*shine)));
}

[[visible]] void cradleVein(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float t = p.uniforms().time();
    float wave = pow(saturate(cos(12.56637 * uv.y + t * 3.2)), 8.0);
    float vein = pow(saturate(cos(12.56637 * uv.x)), 6.0);
    float3 n = normalize(p.geometry().normal());
    float rim = pow(1.0 - saturate(abs(dot(n,normalize(p.geometry().view_direction())))), 2.0);
    float lum = 0.065 + 0.19 * rim + 0.24 * vein + (0.19 + 0.45 * vein) * wave;
    float3 color = ink.rgb * lum * (0.40 + 0.75 * ink.w);
    p.surface().set_emissive_color(half3(color + float3(0.004,0.012,0.029)));
}
