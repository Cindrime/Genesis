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
    // Packed local flow from the same world field that advects the swimmer.
    // Bend grows along the stem. The rooted base remains fixed.
    float bits = p.uniforms().custom_parameter().w;
    float2 flow = bits > 0.5 ? (float2(fmod(bits,32.0),floor(bits/32.0))-16.0)/7.0 : float2(0.0);
    float2 sway = float2(0.18*sin(t+phase+pos.y),0.12*cos(t+phase));
    sway += flow * (0.50 + 0.12*cos(3.0*pos.y-t));
    float lean = min(0.18, dot(sway,sway)*0.18);
    p.geometry().set_model_position_offset(float3(sway.x,-lean,sway.y)*v*v);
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
    float encoded = p.uniforms().custom_parameter().w;
    float code = abs(encoded);
    bool gathering = encoded < 0.0;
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
        if (gathering) delta.z -= 1.65*q.z*beat;
    } else {
        float wave = cos(1.7*t-4.1*length(q.xz));
        delta.y = wave*(1.0+q.y);
        delta.xz = q.xz*(0.62*wave+beat*0.38);
        // Mantle folds inward in sequence. The outer lobes open on release.
        float lag = smoothstep(0.1, 1.45, length(q.xz));
        if (gathering) {
            float fold = smoothstep(0.0, 0.76, beat - lag*0.20);
            delta.xz -= q.xz*(1.9*fold);
            delta.y += lag*fold*1.35;
        }
    }
    float2 organ = p.geometry().uv0();
    if (organ.x > 1.5 && organ.x < 3.5) {
        float fringe = sin(2.3*t - 3.7*organ.y + 2.9*q.x + 2.1*q.z);
        delta.y += fringe * organ.y * 0.76;
        delta.x += 0.37 * organ.y * fringe * sign(q.x);
    }
    p.geometry().set_model_position_offset(delta*amp);
}
[[visible]] void titanSkin(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    bool preparing = ink.w < 0.0;
    ink.w = fmod(abs(ink.w),2.0);
    float2 uv = p.geometry().uv0();
    float3 n = normalize(p.geometry().normal());
    float rim = 1.0-saturate(abs(dot(n,normalize(p.geometry().view_direction()))));
    float t = p.uniforms().time();
    float ribs = pow(saturate(cos(37.7*uv.x+2.0*sin(uv.y*8.0-t))),7.0);
    float sparks = pow(saturate(cos(uv.y*25.13-t*2.0)),14.0);
    float relief = saturate(dot(n,normalize(float3(-0.4,0.8,0.25))));
    float light = 0.055+0.18*relief+0.28*rim*rim+0.14*ribs+sparks*ribs*(0.48+ink.w);
    if (preparing) {
        float charge = smoothstep(0.0,1.0,ink.w);
        float vein = pow(saturate(cos(uv.y*34.0 - ink.w*22.0)), 6.0);
        ink.xyz = mix(ink.xyz, float3(1.,0.46,0.06), 0.60*charge);
        light += (0.03+0.40*charge)*vein*(0.33+rim);
    }
    if (uv.x > 1.5) {
        float edge = pow(saturate(cos(6.28318 * uv.x)), 5.0);
        float filament = pow(saturate(cos(12.566 * uv.y - t * 3.0)), 4.0);
        float crest = edge * (0.19 + 0.78 * filament);
        if (uv.x > 3.5) {
            crest += 0.34 * pow(uv.y, 3.0);
            ink.xyz = mix(ink.xyz, float3(0.38,0.87,0.95), 0.36);
        } else {
            ink.xyz = mix(ink.xyz, float3(0.39,0.37,0.66), 0.21);
        }
        light += crest;
    }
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
    float edge = exp(-72.0 * abs(d-1.0));
    float glow = exp(-10.0 * abs(d-1.0));
    float alpha;
    if (ink.w < -2.5) {
        // Only a faint dotted rim during the quiet interval.
        alpha = (edge*0.55 + glow*0.11) * smoothstep(0.6,0.9,cos(32.0*a));
    } else if (ink.w < 0.0) {
        // A broken amber circumference stays fixed. A second front fills
        // towards the edge using *simulated* time, including after reload.
        float progress = saturate(-1.0-ink.w);
        float dash = smoothstep(-0.15,0.15,cos(24.0*a));
        float front = 0.12 + 0.88*progress;
        float hit = exp(-55.0*abs(d-front));
        float spoke = pow(saturate(cos(a*12.0)), 12.0);
        float trace = smoothstep(0.0,0.12,d)*(1.0-smoothstep(front,front+0.03,d));
        alpha = (0.75*edge+0.23*glow)*dash + 0.73*hit + 0.09*trace*spoke;
    } else if (ink.w > 1.5) {
        float petals = pow(saturate(cos(a*9.0+1.6*d)), 5.0);
        alpha = (0.22+0.57*petals)*(edge*0.76+glow*0.2);
    } else {
        float fill = (1.0-smoothstep(0.7,1.0,d))*saturate(ink.w);
        alpha = 0.75*edge + 0.25*glow + 0.13*fill;
    }
    p.surface().set_emissive_color(half3(ink.xyz * (0.78 + 0.6 * edge)));
    p.surface().set_opacity(half(saturate(alpha)));
}
