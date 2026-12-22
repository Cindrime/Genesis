#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Fronds grow from concentric whorls. At bleaching the luminous tissue
// contracts along its veins. A dead colony leaves a broken mineral skeleton.
[[visible]] void nurseryRosette(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 q = 2.0*p.geometry().uv0()-1.0;
    float r = length(q);
    float a = atan2(q.y,q.x);
    float t = p.uniforms().time();
    int phase = int(ink.w + 0.5);
    float live = phase == 3 ? 0.0 : 1.0;
    float tide = (0.13*sin(3.0*a+t*0.52)+0.05*cos(9.0*a-t*0.83))*live;
    float lobe = 0.5+0.5*cos(8.0*a + 4.0*r + tide);
    float canopy = 0.23 + lobe*(phase == 1 ? 0.67 : 0.45);
    float vein = exp(-14.0*abs(canopy-r));
    float lace = pow(saturate(cos(23.0*a-5.0*r+tide)),8.0);
    float tissue = smoothstep(0.2,0.5,r)*(1.0-smoothstep(canopy,canopy+0.08,r));
    float pearls = pow(saturate(cos(32.0*a + 2.0*tide)),9.0);
    float tips = exp(-33.0*abs(0.92+0.04*sin(8.0*a+tide)-r))*pearls;
    float pulse = 0.72+0.28*cos(9.0*r-1.6*t);
    float glow = (vein*0.22+tissue*(0.08+0.35*lace)+tips*0.5)*pulse;
    float3 pigment = ink.xyz;
    if (phase == 1) glow *= 1.45;
    if (phase == 2) {
        pigment = float3(1.0,0.31,0.12);
        glow = (vein*0.18+0.34*tips+0.15*tissue*lace)*pulse;
    }
    if (phase == 3) {
        pigment = float3(0.37,0.48,0.61);
        glow = vein*smoothstep(-0.2,0.6,sin(a*17.0))*0.31+tips*0.13;
    }
    p.surface().set_emissive_color(half3(pigment));
    p.surface().set_opacity(half(saturate(glow)*(1.0-smoothstep(0.96,1.0,r))));
}
