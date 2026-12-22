#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

#include "Chromatophore.h"

[[visible]] void chromatophore(realitykit::surface_parameters p) {
    auto g = p.geometry();
    half4 sampleValue = mantleSample(p.uniforms().custom_parameter(), float2(g.uv0()),
        float2(g.uv1()), float3(g.normal()), float3(g.view_direction()),
        g.world_position().y, p.uniforms().time());
    p.surface().set_emissive_color(sampleValue.xyz);
    p.surface().set_opacity(sampleValue.w);
}
[[visible]] void trench(realitykit::surface_parameters p) {
    float2 q = p.geometry().world_position().xz;
    float time = p.uniforms().time()*0.22;
    float2 v = q*0.62;
    for (int i=1;i<=4;i++) {
        v += 0.52*sin(v.yx*float(i)+float2(time,-time)+float(i));
    }
    float haze = 0.5+0.5*sin(v.x*0.64+v.y);
    float foam = pow(1.-abs(sin(v.y-v.x)),6.);
    float beam = pow(saturate(cos(0.9*q.x+0.38*q.y+time)),8.);
    float3 col = mix(float3(0.002,0.008,0.034),float3(0.006,0.085,0.12),haze);
    col += float3(0.006,0.045,0.062)*(foam+beam);
    col += float3(0.04,0.55,0.6)*exp(-9.*abs(length(q)-22.));
    p.surface().set_emissive_color(half3(col));
}
[[visible]] void halo(realitykit::surface_parameters p) {
    float d = length(p.geometry().uv0()-0.5)*2.;
    float4 ink = p.uniforms().custom_parameter();
    float r = 0.78+0.11*sin(p.uniforms().time()*3.);
    float a = saturate(1.-d);
    float ring = exp(-48.*abs(d-r));
    if (ink.w > 1.5) {
        float2 delta = p.geometry().uv0()-0.5;
        float heading = atan2(delta.y,delta.x);
        float phase = p.uniforms().time()*19.;
        float arc = r+0.048*sin(heading*17.+phase)+0.029*sin(heading*39.-phase);
        ring = max(ring,exp(-72.*abs(d-arc)));
    }
    p.surface().set_emissive_color(half3(ink.xyz));
    float intensity = ink.w < 0.0 ? 0.58*ring : a*a*1.3+ring*ink.w;
    p.surface().set_opacity(half(saturate(intensity)));
}

// The fixed outer ridge, at UV radius .4, is the actual damage boundary.
// Only the inner rings travel. Their speed does not affect the safe radius.
[[visible]] void thermalSpring(realitykit::surface_parameters p) {
    float2 q = (p.geometry().uv0() - 0.5) * 2.5;
    float d = length(q);
    float t = p.uniforms().time();
    float angle = atan2(q.y, q.x);
    float ripple = sin(21.0*d - 4.0*t + 0.65*sin(6.0*angle + t));
    float inner = 1.0 - smoothstep(0.06, 0.98, d);
    float rim = exp(-66.0 * abs(d - 1.0));
    float ember = smoothstep(0.74, 1.0, sin(12.0*angle - 0.8*t)) * exp(-20.0*abs(d-0.91));
    float3 color = mix(float3(0.93,0.015,0.095), float3(1.0,0.46,0.07),
                       saturate(rim*0.52 + ember + inner*inner));
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(saturate(0.94*rim + ember*0.65 + inner*(0.62+0.22*ripple))));
}

// Twin rows of amber chevrons follow the local flanks of the selected swimmer.
[[visible]] void spineSignal(realitykit::surface_parameters p) {
    float2 q = abs(p.geometry().uv0() - 0.5) * 3.2;
    float pulse = 0.5 + 0.5*sin(6.0*p.uniforms().time());
    float lane = abs(fract(q.y / 0.37 + 0.5) - 0.5);
    float edge = abs(q.x + 0.34*lane - 1.23 - 0.07*pulse);
    float shape = (1.0-smoothstep(0.023,0.062,edge)) * (1.0-smoothstep(0.36,0.5,lane));
    float glow = 0.4*exp(-10.0*edge);
    float a = saturate(shape + glow) * (1.0-smoothstep(0.50,0.57,q.y));
    p.surface().set_emissive_color(half3(1.0,0.53+0.23*pulse,0.09));
    p.surface().set_opacity(half(a));
}

// The radius is derived from the scaled plane, the direction from world space.
// The moving internal front counts down to release, never beyond the outer edge.
[[visible]] void dischargeSignal(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 delta = p.geometry().world_position().xz - ink.xy;
    float2 direction = float2(cos(ink.z), sin(ink.z));
    float heading = dot(delta, direction) / max(length(delta), 0.0001);
    float d = length(p.geometry().uv0() - 0.5) * 2.2;
    float arc = smoothstep(0.988, 0.992, heading);
    float range = 1.0 - smoothstep(0.99, 1.01, d);
    float seam = exp(-330.0*abs(heading-0.99)) * range;
    float rim = exp(-90.0*abs(d-1.0)) * arc;
    float wave = exp(-43.0*abs(d - (0.20 + ink.w*0.80))) * range * arc;
    float cap = 0.13 + 0.13 * ink.w;
    float3 color = mix(float3(0.65,0.22,1.0),float3(1.,0.22,0.40),ink.w);
    color += float3(0.42,0.56,0.3)*wave;
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(saturate((seam + rim)*0.93 + arc*range*cap + wave*0.68)));
}

// Three inward-facing leaf tips. The original seed remains visible at the centre.
[[visible]] void seedPetals(realitykit::surface_parameters p) {
    float2 q = 2.0 * (p.geometry().uv0() - 0.5);
    float t = p.uniforms().time();
    float d = length(q);
    float petal = cos(3.0 * atan2(q.y, q.x) + 1.5 * t);
    float ridge = abs(d - (0.66 + 0.10 * petal + 0.05 * sin(4.0 * t)));
    float blade = smoothstep(-0.45, 0.96, petal) * (1.0 - smoothstep(0.035, 0.14, ridge));
    float inner = 0.58 * exp(-50.0 * abs(d - 0.42));
    float glow = 0.36 * exp(-12.0 * ridge) * smoothstep(0.55, 0.98, petal);
    p.surface().set_emissive_color(half3(0.60, 1.0, 0.17));
    p.surface().set_opacity(half(saturate(blade + inner + glow)));
}

// A fan aligned with the actual charged bite, teeth marking a stalker's
// locked path and a short double wave at the moment of a perfect escape.
[[visible]] void huntLens(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 offset = p.geometry().world_position().xz - ink.xy;
    float2 axis = float2(cos(ink.z), sin(ink.z));
    float heading = dot(offset, axis) / max(length(offset), 0.0001);
    float d = length(p.geometry().uv0() - 0.5) * 2.2;
    float edge = 1.0 - smoothstep(0.98, 1.01, d);
    float phase = p.uniforms().time();
    float progress = fmod(ink.w, 2.0);
    float pulse = 0.8 + 0.2 * sin(phase * 7.0);
    float alpha = 0.0;
    float3 color = float3(0.20, 1.00, 0.88);
    if (ink.w < 1.5) {
        float aperture = heading - (0.48 + 0.30 * progress);
        float sector = smoothstep(-0.02, 0.02, aperture);
        float boundary = exp(-84.0 * abs(aperture)) * edge;
        float band = exp(-78.0 * abs(d - 1.0)) * sector;
        float crest = exp(-29.0 * abs(d - 0.21 - 0.76 * progress)) * sector;
        float ray = pow(saturate(heading), 550.0) * edge;
        color = mix(color, float3(1.0, 0.94, 0.42), progress * progress);
        alpha = (boundary + band + crest * 0.54 + ray * 0.73 + sector * edge * 0.08)
                * smoothstep(0.23, 0.46, d);
    } else if (ink.w < 3.5) {
        float along = dot(offset, axis);
        float side = abs(dot(offset, float2(-axis.y, axis.x)));
        float rail = exp(-46.0 * abs(side - 0.72));
        float barbs = abs(fract(1.42 * along + side - 3.0 * progress) - 0.5);
        float blade = (1.0 - smoothstep(0.01, 0.085, barbs)) * smoothstep(0.16, 0.55, side);
        float path = 1.0 - smoothstep(0.68, 0.73, side);
        color = mix(float3(1.0, 0.58, 0.14), float3(1.0, 0.08, 0.21), progress);
        alpha = (rail + path * (blade * 0.79 + 0.13 + 0.14 * progress))
                * smoothstep(0.18, 0.68, along) * edge;
    } else if (ink.w < 5.5) {
        float r = d - (0.28 + progress * 0.70);
        color = float3(0.65, 0.90, 1.0);
        alpha = (exp(-42.0 * abs(r)) + 0.57 * exp(-28.0 * abs(r + 0.07)))
                * (1.0 - smoothstep(0.4, 1.0, progress));
    } else {
        float bearing = atan2(offset.y, offset.x) - ink.z;
        float petals = smoothstep(0.12, 0.58, cos(4.0 * bearing + phase * 1.3));
        float circle = exp(-49.0 * abs(d - (0.91 - 0.09 * progress)));
        if (ink.w > 7.5) color = float3(1.0, 0.34, 0.12);
        alpha = circle * petals + exp(-29.0 * abs(d - 0.97)) * 0.19;
    }
    p.surface().set_emissive_color(half3(color * (0.96 + 0.27 * pulse)));
    p.surface().set_opacity(half(saturate(alpha * pulse)));
}

[[visible]] void soleShadow(realitykit::surface_parameters p) {
    float2 q = p.geometry().uv0() * 2.0 - 1.0;
    float falloff = saturate(1.0 - dot(q, q));
    float inner = exp(-8.0 * dot(q, q));
    p.surface().set_emissive_color(half3(0.012,0.015,0.028));
    p.surface().set_opacity(half(falloff * falloff * 0.45 + 0.31 * inner));
}
