#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Integrate density in the water column in front of the relief, along a
// camera ray. Oblique shafts split at the moving ripple crests above the
// swimmer. All samples live in world space, including during camera orbit.
[[visible]] void pelagicScatter(realitykit::surface_parameters p) {
    float4 data = p.uniforms().custom_parameter();
    float2 q = p.geometry().world_position().xz;
    float2 relativeXZ = (p.geometry().uv0() - 0.5) * 116.0;
    float3 look = normalize(p.geometry().view_direction());
    float2 across = look.xz / max(0.35,abs(look.y));
    float t = p.uniforms().time() * 0.23;
    float deep = smoothstep(48.0,120.0,data.x) * (1.0-0.62*smoothstep(146.0,170.0,data.x));
    float bay = 1.0-smoothstep(2.4,6.3,length(q-float2(9.0,-5.0)));
    float cave = 1.0-smoothstep(2.0,6.8,length(q-float2(-12.0,9.0)));
    float dark = max(deep, max(bay,cave));
    float day = (1.0-dark)*(1.0-0.48*saturate(data.x/135.0));
    float light = 0.0;
    if (day > 0.005) {
        // Quadrature across three metres of suspended water. Layer offsets
        // narrow near the surface and open toward the bottom.
        int count = data.z > 0.5 ? 5 : 2;
        float2 offset = float2(0.38,0.82) - across;
        for (int i=0; i<count; ++i) {
            float u = (float(i)+0.5)/float(count);
            float2 samplePoint = q + offset * (3.0*u);
            float ridge = dot(samplePoint,float2(0.96,0.41));
            float lens = 0.42*sin(0.64*samplePoint.y+0.72*t)
                       + 0.26*cos(ridge*0.68-t*0.6);
            float crest = ridge + lens + 0.42*sin(0.6*t);
            float fan = max(0.0,cos(1.13*crest+t*0.4));
            float edge = max(0.0,cos(4.52*crest+0.3*t));
            float lace = max(0.0,cos(9.04*crest+0.63*t));
            fan *= fan;
            fan *= fan;
            float lobe = fan * fan * (0.50 + edge*edge*0.58 + lace*lace*0.25);
            light += lobe * (0.72 + u*0.54);
        }
        light *= day / float(count);
    }
    // A shadow pocket attenuates the terrain, leaving creatures, food and
    // warning signals above the sheet. Organs open an illuminated pool.
    float ring = length(relativeXZ) / (1.3+data.y);
    float bulb = exp(-0.74*ring*ring);
    float corona = exp(-1.60*abs(ring-1.42));
    float3 shaft = mix(float3(0.14,0.5,0.71),float3(0.61,0.98,1.0),saturate(light));
    float opacity = saturate(light * 0.27);
    float mist = dark * (0.87-0.58*bulb);
    float gleam = dark*(0.24*bulb+0.052*corona);
    float3 color = shaft*opacity + float3(0.001,0.003,0.018)*mist
                 + float3(0.045,0.66,0.72)*gleam;
    float density = saturate(opacity+mist+gleam);
    p.surface().set_emissive_color(half3(color / max(0.002,density)));
    p.surface().set_opacity(half(density));
}

[[visible]] void larvalStroke(realitykit::geometry_parameters p) {
    float2 uv = p.geometry().uv0();
    float id = floor(uv.x);
    float v = saturate(abs(uv.y-0.5)-0.5);
    float wing = cos(fract(uv.x) * (2.0*M_PI_F / 0.75));
    float time = p.uniforms().time();
    float phase = id*2.399963 + time*(5.2+0.51*cos(id));
    float lateral = 0.15*sin(phase*0.32 - 0.84*v) + v*v*0.074*sin(phase-3.1*v);
    float flap = wing*wing*sin(phase-3.8*v)*0.084;
    float sweep = 0.11*cos(phase*0.28);
    float rise = 0.08*cos(phase*0.38 + v);
    p.geometry().set_model_position_offset(float3(sweep, rise+flap, lateral));
}

[[visible]] void larvalGlow(realitykit::surface_parameters p) {
    float2 uv = p.geometry().uv0();
    float v = saturate(abs(uv.y-0.5)-0.5);
    float core = exp(-18.0*abs(v-0.19));
    float pulse = 0.58 + 0.42*sin(p.uniforms().time()*2.9 + floor(uv.x)*0.52);
    float wing = abs(cos(fract(uv.x) * (2.0*M_PI_F / 0.75)));
    float3 shell = mix(float3(0.05,0.41,0.38), float3(1.,0.43,0.065),wing);
    float3 light = shell*(0.22+0.64*pulse) + float3(1.0,0.94,0.41)*(core+0.66*wing*wing);
    p.surface().set_emissive_color(half3(light));
}

[[visible]] void sporeVortex(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 q = (p.geometry().uv0()-0.5)*ink.x;
    float r = length(q);
    float t = p.uniforms().time();
    float angle = atan2(q.y,q.x);
    float charge = smoothstep(ink.y,2.75,r)*(1.0-smoothstep(4.50,6.25,r));
    float whirl = 4.0*angle+2.86*r-1.28*t;
    float twist = cos(whirl+0.24*sin(13.0*angle+1.6*t));
    float tendril = pow(saturate(twist),4.0);
    float lace = pow(saturate(cos(whirl*3.0+1.6*cos(3.0*r-t))),10.0);
    float band = smoothstep(0.37,0.92,cos(angle*13.0-0.9*t));
    float safeEdge = exp(-18.0*abs(r-ink.y))*(0.6+0.4*band);
    float fringe = exp(-16.0*abs(r-6.02))*(0.21+0.19*band);
    float3 danger = mix(float3(0.34,0.065,0.53),float3(1.0,0.27,0.68),tendril);
    float3 color = mix(danger,float3(0.64,1.0,0.92),saturate(safeEdge*2.0));
    float alpha = (0.16+0.38*tendril+0.21*lace)*charge+safeEdge*0.92+fringe;
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(saturate(alpha*ink.w)));
}

[[visible]] void sporeLens(realitykit::surface_parameters p) {
    float2 q = 2.0*(p.geometry().uv0()-0.5);
    float r = length(q);
    float ring = exp(-16.0*abs(r-0.61));
    float core = pow(saturate(1.0-r),3.0);
    float3 color = mix(float3(0.82,0.22,0.92),float3(1.0,0.80,0.54),core);
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(saturate(1.58*core+0.57*ring)));
}
