#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Floats in the scene palette are linear. The fourth channel is normalized depth.
[[visible]] void benthos(realitykit::surface_parameters p) {
    float2 q = p.geometry().world_position().xz;
    float4 ink = p.uniforms().custom_parameter();
    float t = p.uniforms().time() * 0.13;
    float2 h = q * 0.69;
    for (int i=1; i<=3; i++)
        h += 0.52*sin(float(i)*h.yx + float2(t,-t) + float(i));
    float flow = 0.5+0.5*sin(h.x*0.68+h.y);
    float caustic = pow(1.0-abs(sin(h.y-h.x)),6.0);
    float beam = pow(saturate(cos(0.9*q.x+0.38*q.y+t)),8.0);
    float light = (0.008 + 0.073*flow + 0.038*caustic + 0.033*beam)*(1.0-ink.w*0.56);
    float3 col = float3(0.002,0.008,0.024)+ink.xyz*light;
    col *= 1.0-0.64*smoothstep(21.0,23.0,length(q));
    col += ink.xyz*exp(-9.0*abs(length(q)-22.0))*0.54;
    p.surface().set_emissive_color(half3(col));
}

[[visible]] void currentSway(realitykit::geometry_parameters p) {
    float3 pos = p.geometry().model_position();
    float t = p.uniforms().time()*1.25;
    float v = saturate(pos.y*0.39);
    float phase = pos.x*0.62;
    p.geometry().set_model_position_offset(float3(0.27*sin(t+phase+pos.y),0.0,0.12*cos(t+phase))*v*v);
}
[[visible]] void siphons(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float t = p.uniforms().time();
    float3 q = p.geometry().world_position();
    float3 n = normalize(p.geometry().normal());
    float rim = pow(1.0-saturate(abs(dot(n,normalize(p.geometry().view_direction())))),2.0);
    float band = pow(saturate(cos(10.0*q.y + q.x*2.0-1.6*t)),8.0);
    float top = smoothstep(-3.9,-1.7,q.y);
    float lum = 0.016+top*(0.05+rim*0.12+band*0.16);
    p.surface().set_emissive_color(half3(ink.xyz*lum + float3(0.003,0.01,0.028)));
}

[[visible]] void titanMotion(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float code = p.uniforms().custom_parameter().w;
    int species = int(code * 0.5);
    float beat = code - float(species * 2);
    float t = p.uniforms().time();
    float phase = t*1.45-q.z*2.8;
    float amp = 0.045 + 0.07*beat;
    float3 delta = float3(0);
    if (species == 0) {
        // A travelling flexion down the spine, with separate fin lift.
        delta.x = sin(phase)*max(0.0,q.z+0.38);
        delta.y = cos(phase+abs(q.x)*2.1)*abs(q.x)*1.8;
        delta.z = q.z*0.26*sin(phase);
        delta.x += sign(q.x)*max(0.0,-q.z-1.42)*sin(t*3.1);
    } else if (species == 1) {
        // Contract the bell first. The filaments follow with a delayed wave.
        float lag = smoothstep(0.15,0.68,-q.y);
        float squeeze = sin(t*2.4+q.y*2.0);
        delta.xz = q.xz * (squeeze*0.92);
        delta.y = -1.6*squeeze*(q.y+0.32);
        delta.x += lag*sin(phase*1.8 + q.x*5.0)*1.65;
    } else if (species == 2) {
        // Curl the outer jaw edges toward the mouth.
        float flex = smoothstep(-0.2,0.4,q.y);
        float twist = flex * sin(3.0*t+length(q.xz)*3.0);
        delta.xz = float2(-q.z,q.x)*twist*1.7 - q.xz*(flex*beat);
        delta.y = 0.69*twist;
    } else {
        float wave = cos(1.7*t-4.1*length(q.xz));
        delta.y = wave*(1.0+q.y);
        delta.xz = q.xz*(0.62*wave+beat*0.38);
    }
    p.geometry().set_model_position_offset(delta*amp);
}
[[visible]] void titanSkin(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    ink.w = fmod(ink.w,2.0);
    float2 uv = p.geometry().uv0();
    float3 n = normalize(p.geometry().normal());
    float rim = 1.0-saturate(abs(dot(n,normalize(p.geometry().view_direction()))));
    float t = p.uniforms().time();
    float ribs = pow(saturate(cos(37.7*uv.x+2.0*sin(uv.y*8.0-t))),7.0);
    float sparks = pow(saturate(cos(uv.y*25.13-t*2.0)),14.0);
    float relief = saturate(dot(n,normalize(float3(-0.4,0.8,0.25))));
    float light = 0.055+0.18*relief+0.28*rim*rim+0.14*ribs+sparks*ribs*(0.48+ink.w);
    p.surface().set_emissive_color(half3(ink.xyz*light+float3(0.006,0.021,0.039)));
}
[[visible]] void openCyst(realitykit::geometry_parameters p) {
    float progress = p.uniforms().custom_parameter().w;
    float3 pos = p.geometry().model_position();
    float growth = smoothstep(0.51,0.98,progress);
    float towardsTip = saturate(0.5-pos.z/5.24);
    float drift = 0.027*sin(13.0*progress+3.0*pos.z);
    float3 d = pos*(growth*towardsTip*1.8+drift);
    d.z += growth*towardsTip*2.9;
    p.geometry().set_model_position_offset(d);
}
[[visible]] void chrysalis(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float border = exp(-31.0*min(uv.x,1.0-uv.x));
    float line = pow(saturate(cos(26.0*uv.y-18.0*ink.w+3.0*sin(uv.x*3.14))),8.0);
    float opacity = smoothstep(0.0,0.24,ink.w)*(1.0-smoothstep(0.62,0.94,ink.w));
    float3 c = ink.xyz*(0.38+border+line*0.6) + float3(0.24,0.12,0.05)*line;
    p.surface().set_emissive_color(half3(c));
    p.surface().set_opacity(half((0.09+0.51*border+0.14*line)*opacity));
}

// Width 2.5 in local space. The stroke at UV radius .4 maps to strikeRadius.
[[visible]] void strikeBoundary(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 pos = p.geometry().uv0() - 0.5;
    float d = length(pos) * 2.5;
    float a = atan2(pos.y, pos.x);
    float lit = ink.w < 0.0 ? smoothstep(-0.2, 0.2, sin(a * 24.0)) : 1.0;
    float edge = exp(-72.0 * abs(d-1.0));
    float glow = exp(-10.0 * abs(d-1.0));
    float fill = (1.0-smoothstep(0.7,1.0,d)) * saturate(ink.w);
    p.surface().set_emissive_color(half3(ink.xyz * (0.78 + 0.6 * edge)));
    p.surface().set_opacity(half((0.54*edge + 0.24*glow)*lit + 0.09*fill));
}
