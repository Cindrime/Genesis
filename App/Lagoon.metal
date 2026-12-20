#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

[[visible]] void chromatophore(realitykit::surface_parameters p) {
    auto g = p.geometry();
    float4 ink = p.uniforms().custom_parameter();
    float time = p.uniforms().time();
    float t = g.uv0().y;
    int organ = int(round(g.uv0().x));
    float3 n = normalize(g.normal());
    float rim = pow(1.0-saturate(abs(dot(n,normalize(g.view_direction())))),2.0);
    float3 col = ink.xyz;
    if (organ==1) col = float3(0.94,1.,0.65);
    if (organ==2) col = mix(col,float3(0.22,0.6,1.),0.48);
    if (organ==3) col *= float3(0.24,0.48,0.69);
    if (organ==4) col = float3(1.,0.68,0.37);
    if (organ==5) col = float3(0.61,0.43,1.)*(1.3+0.6*sin(time*12.));
    if (organ==6) col = float3(0.28,0.56,0.75);
    if (organ==7) col = float3(0.42,1.,0.49);
    float vein = pow(saturate(0.5+0.5*sin(37.*t+4.*n.x+sin(7.*n.z)-time)),9.);
    float flux = pow(saturate(cos(7.*t-time*2.7)),6.);
    float light = 0.18 + 0.44*saturate(n.y)+rim*1.35+vein*0.23+flux*0.22;
    if (organ==1 || organ==5) light += 0.65;
    float3 glow = col*light+float3(0.2,0.38,0.38)*rim;
    glow += max(0.,ink.w)*float3(0.38,0.72,1.);
    glow = mix(glow,float3(1.,0.21,0.14),saturate(-ink.w));
    // Submerge colonies below the swimming plane in blue scattering.
    float depth = smoothstep(0.35,3.8,-g.world_position().y);
    float3 fog = float3(0.008,0.058,0.093);
    glow = mix(glow,fog,depth*0.94);
    p.surface().set_emissive_color(half3(glow));
    p.surface().set_opacity(half(organ==6 ? 0.35 : (organ==0 || organ==2 ? 0.72+0.28*rim : 1.)));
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
    p.surface().set_opacity(half(saturate(a*a*1.3+ring*ink.w)));
}
