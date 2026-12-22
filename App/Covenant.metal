#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// A nerve is fixed at both ends. Its ripples travel up from the organ.
[[visible]] void neuralSweep(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float v = p.geometry().uv0().y;
    float t = p.uniforms().time() * 4.7 - 7.0 * v;
    float2 drift = float2(cos(t),sin(t)) * (0.092 * sin(3.141593 * v));
    float flare = 0.19 * cos(t) * smoothstep(0.65, 1.0, v);
    float2 motion = drift + q.xz * flare;
    p.geometry().set_model_position_offset(float3(motion.x,0.0,motion.y));
}

[[visible]] void neuralSkin(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float t = p.uniforms().time();
    float train = pow(saturate(cos(12.56 * uv.y - 7.8 * t)),4.0);
    float vein = pow(saturate(cos(6.28318 * uv.x)),4.0);
    float strength = ink.w < 0.0 ? 0.16 : (0.82 + ink.w * 0.34);
    float3 bloom = ink.xyz * (0.42 + train * 0.59 + vein * 0.39);
    bloom += float3(0.85, 0.54, 0.23) * smoothstep(0.78,1.0,uv.y) * train;
    p.surface().set_emissive_color(half3(strength * bloom));
}

[[visible]] void neuralBeacon(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 q = 2.0 * (p.geometry().uv0() - 0.5);
    float d = length(q);
    float t = p.uniforms().time();
    float a = atan2(q.y, q.x);
    float teeth = smoothstep(0.62, 0.89, cos(a * 3.0 - t * 1.7));
    float edge = 1.0 - smoothstep(0.022, 0.075, abs(d - 0.91));
    float arrows = teeth * smoothstep(0.55,0.84,d) * (1.0 - smoothstep(0.87,0.95,d));
    float progress = ink.w < 0.0 ? -1.0 - ink.w : ink.w;
    float sector = step((a + 3.141593) * 0.159155,progress);
    float halo = 0.29 * (1.0 - smoothstep(0.31,0.89,d));
    float alpha = saturate(edge * (0.34 + 0.6 * sector) + arrows + halo);
    float3 color = ink.w < 0.0 ? float3(0.14,0.33,0.54) : ink.xyz;
    p.surface().set_emissive_color(half3(color + 0.36 * sector * edge));
    p.surface().set_opacity(half(alpha));
}

// The inner edge is zero for a disc. A ring leaves a genuine safe centre.
// The two bright borders coincide with the distances tested in Covenant.covers.
[[visible]] void retort(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 q = 2.0 * (p.geometry().uv0() - 0.5);
    float d = length(q);
    float inner = ink.x;
    float t = ink.y;
    float contact = mix(1.0,inner,t);
    float mask = step(inner,d) * (1.0 - smoothstep(0.982,1.0,d));
    float rim = min(1.0 - d, inner > 0.0 ? d - inner : 2.0);
    float boundary = 1.0 - smoothstep(0.014,0.05,rim);
    float moving = 1.0 - smoothstep(0.01,0.071,abs(d - contact));
    float bands = smoothstep(0.45,0.68,cos((q.x + q.y) * 27.0));
    float alpha = mask * saturate(0.12 + 0.16 * bands + boundary * 0.66 + moving * 0.52 + t * 0.12);
    float3 light = float3(1.0,0.09,0.027) + float3(0.25,0.38,0.07) * moving;
    p.surface().set_emissive_color(half3(light));
    p.surface().set_opacity(half(alpha));
}

[[visible]] void relicSway(realitykit::geometry_parameters p) {
    float code = p.uniforms().custom_parameter().w;
    int species = int(code * 0.5);
    float action = code - float(species * 2);
    float3 q = p.geometry().model_position();
    float v = p.geometry().uv0().y;
    float t = p.uniforms().time();
    float phase = t * 2.6 - 4.6 * v + q.z;
    float3 offset = float3(0);
    if (species == 0) {
        offset.y = (0.14 + 0.10 * action) * cos(phase + q.z);
        offset.x = sign(q.x) * (0.06 * sin(phase) + 0.09 * action);
    } else if (species == 1) {
        float open = cos(phase + 2.1 * q.x) * 0.11 + 0.28 * action;
        offset.xz = float2(q.x, q.z - 0.33) * open;
        offset.y = -0.07 * sin(phase * 0.8);
    } else if (species == 2) {
        offset.x = sign(q.x) * (0.04 * sin(phase) - 0.24 * action);
        offset.z = -0.14 * action;
    } else {
        offset.z = sin(phase + q.x * 2.7) * 0.054 + 0.16 * action;
        offset.y = cos(phase) * 0.056 + 0.10 * action;
    }
    p.geometry().set_model_position_offset(offset * v * v);
}

[[visible]] void relicSkin(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float action = fmod(ink.w,2.0);
    float2 uv = p.geometry().uv0();
    float3 normal = normalize(p.geometry().normal());
    float rim = 1.0 - saturate(abs(dot(normal,normalize(p.geometry().view_direction()))));
    float fringe = pow(saturate(cos(6.28318 * uv.x)),5.0);
    float t = p.uniforms().time();
    float glint = pow(saturate(cos(8.7 * uv.y - 3.0 * t + 4.0 * uv.x)),7.0);
    float3 base = mix(float3(0.015,0.032,0.069), ink.xyz, 0.32 + 0.53 * uv.y);
    float3 col = base * (0.51 + 0.5 * rim + fringe * 0.56 + 0.82 * action);
    col += float3(0.41,0.8,0.88) * (glint + 0.47 * uv.y) * fringe;
    p.surface().set_emissive_color(half3(col));
}
