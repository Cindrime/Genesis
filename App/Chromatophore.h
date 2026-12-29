#pragma once
#include <metal_stdlib>
using namespace metal;

// Linear emission and opacity. Shared with the simulator's offline Metal test.
static inline half4 mantleSample(float4 ink, float2 uv, float2 pulse, float3 normalValue,
                                 float3 viewDir, float height, float time) {
    // Read the transient light from the same vertex buffer as the pose.
    bool aurora = fmod(ink.w,2.0) > 0.5;
    bool drySkin = ink.w > 1.5;
    ink.w = pulse.x;
    bool cloaked = ink.w < -1.5;
    if (cloaked) ink.w = 0.0;
    float t = uv.y;
    int organ = int(round(uv.x));
    float3 n = normalize(normalValue);
    float rim = pow(1.0-saturate(abs(dot(n,normalize(viewDir)))),2.0);
    float3 col = ink.xyz;
    if (organ==1) col = float3(0.94,1.,0.65);
    if (organ==2) col = mix(col,float3(0.22,0.6,1.),0.48);
    if (organ==3) col *= float3(0.24,0.48,0.69);
    if (organ==4) col = float3(1.,0.68,0.37);
    if (organ==5) col = float3(0.61,0.43,1.)*(1.3+0.6*sin(time*12.));
    if (organ==6) col = float3(0.28,0.56,0.75);
    if (organ==7) col = float3(0.42,1.,0.49);
    // uv.x carries an integer tissue id and a folded coordinate from one flank to the other.
    // The branching field stays anchored on the skin while a pulse travels down it.
    float flank = abs(fract(uv.x)/0.19-1.0);
    float axis = flank + 0.045*sin(t*16.0+flank*3.0);
    float trunk = 1.0-smoothstep(0.0,0.043,abs(axis-0.45));
    float path = abs(axis-0.45);
    float branching = t*6.0 - 1.36*path;
    float rib = abs(fract(branching+0.5)-0.5);
    float twig = abs(fract(2.0*branching+2.6*path+0.5)-0.5);
    float capillary = (1.0-smoothstep(0.006,0.056,twig))*smoothstep(0.0,0.22,path);
    float vein = max(trunk,0.76*(1.0-smoothstep(0.01,0.076,rib)))+0.36*capillary;
    vein *= smoothstep(0.0,0.21,t)*(1.0-smoothstep(0.82,1.0,t));
    float flux = pow(saturate(cos(7.5*t+2.0*path-time*3.1)),6.0);
    if (aurora && (organ == 0 || organ == 2 || organ == 6)) {
        float fringe = 0.5 + 0.5*cos(16.0*t - 4.0*axis + 0.65*sin(4.0*axis+time));
        float3 silk = mix(float3(0.45,0.12,1.0),float3(1.,0.35,0.53),fringe);
        col = mix(silk, float3(0.2,0.95,1.0),smoothstep(0.64,1.0,axis));
        vein += 0.6*pow(fringe,12.0);
    }
    float3 key = normalize(float3(-0.45,0.86,0.26));
    float fill = 0.16+0.45*saturate(dot(n,key));
    float glint = pow(saturate(dot(n,normalize(float3(-0.29,0.95,0.41)))),27.0);
    float light = fill+rim*1.1+flux*0.16;
    float3 edge = float3(0.28,0.36,0.38);
    if (organ==0 || organ==2 || organ==6) {
        light += vein*(0.26+flux*0.95);
        edge += float3(0.23,0.13,0.28)*sin(float3(1.,3.,5.)+7.0*rim+3.0*axis);
    }
    if (organ==3) light += 0.47*pow(saturate(cos(6.0*3.14159265*axis+sin(t*3.4))),4.0);
    if (organ==1 || organ==5) light += 0.65;
    // Pulses run from the root to the tip, following the animated rest-space UVs.
    if (organ >= 8 && organ <= 12) {
        float train = pow(saturate(cos(17.0*t - 8.0*time + 2.8*axis)), 5.0);
        if (organ == 8) col = mix(float3(0.40,0.11,0.89), float3(0.66,1.0,1.0), train);
        if (organ == 9) col = mix(float3(0.13,0.26,0.48), float3(1.0,0.61,0.16),
                                  saturate(vein + 0.4*rim + 0.7*max(0.0,-ink.w)));
        if (organ == 10) col = float3(0.24,0.60,0.68) + rim*float3(0.27,0.36,0.25);
        if (organ == 11) col = mix(float3(0.12,0.59,0.38), float3(0.91,1.0,0.23),
                                   smoothstep(0.64,1.0,t));
        if (organ == 12) col = mix(float3(0.15,0.58,0.98), float3(0.21,1.0,0.87), train);
        light += (organ == 9 || organ == 10) ? 0.35*vein : 0.24 + 0.8*train;
    }
    // The dry membrane acquires overlapping chevrons. The seam follows the
    // folded transverse coordinate, including on the far side of the mantle.
    if (drySkin && organ == 0) {
        float s = ink.w >= 2.0 ? smoothstep(2.0,2.95,ink.w) : 1.0;
        float rows = 13.0 * t + 0.46 * cos(31.0 * axis);
        float tile = abs(fract(rows) - 0.5);
        float scaleEdge = smoothstep(0.35, 0.48, tile);
        float sheen = pow(saturate(0.5 + 0.5 * cos(25.0 * axis + 0.7 * rows)), 7.0);
        col = mix(col, col * (0.68 + 0.27 * tile) + float3(0.25,0.44,0.33) * scaleEdge, s);
        light += s * (0.19 + 0.64 * sheen);
    }
    if (organ == 21) {
        float breath = saturate(abs(pulse.y - 0.5) - 10.5);
        float folds = 0.5 + 0.5*cos(27.0*t + 1.14*axis);
        col = mix(float3(0.55,0.09,0.28),float3(1.0,0.63,0.46),folds);
        light += 0.22 + 0.46 * breath + 0.63 * vein;
    }
    if (organ == 22 || organ == 23) {
        float sinew = pow(saturate(cos(19.0 * axis + 5.0*t)), 6.0);
        float knuckle = (1.0 - smoothstep(0.0,0.06,abs(t - 0.44)));
        float pad = smoothstep(0.73,0.91,t);
        col = mix(0.47 * col, col + float3(0.10,0.13,0.16), sinew);
        col += float3(0.68,0.49,0.15) * (organ == 23 ? pad : knuckle);
        light += 0.31 + 0.4 * vein;
    }
    if (organ == 24 || organ == 25) {
        float ridge = pow(saturate(cos(21.0*axis + t*8.0)), 4.0);
        col = mix(float3(0.36,0.34,0.27), float3(1.0,0.82,0.49), ridge);
        if (organ == 25) col = mix(ink.xyz, float3(1.0,0.24,0.17), t);
        light += 0.29 + 0.32*ridge;
    }
    float3 glow = col*light+edge*rim+float3(0.34,0.52,0.53)*glint;
    // Keep one material bound while the petals open. 2..3 marks the
    // complete molt. Ordinary light, feeding and impacts remain in -1..1.
    float growth = saturate(ink.w - 2.0);
    float release = ink.w > 1.5 ? 1.0-smoothstep(0.9,1.0,growth) : 0.0;
    float flash = ink.w > 1.5 ? 0.21 * sin(M_PI_F * growth) : max(0.,ink.w);
    glow += flash*float3(0.38,0.72,1.);
    // Keep species and earned pigments visible through a hit. Only the rim,
    // the core and the appendages flare. A full wash hid the player in a pack.
    float impact = saturate(-ink.w);
    if (organ == 0) impact *= smoothstep(0.24, 0.62, rim);
    glow = mix(glow, float3(1.,0.21,0.14), impact);
    // A physiological signal -s or 1+s (if V is mirrored) decodes to s.
    // The mantle carries two mutually exclusive fields. The meal shines
    // through the ventral tract and an old scar takes precedence on its rim.
    float bio = max(0.0, abs(pulse.y - 0.5) - 0.5);
    float wound = bio;
    if (bio >= 3.5) bio = 0.0;
    float scar = 0.0;
    float window = 0.0;
    if (organ == 0 && bio > 0.0) {
        float aperture = 1.0 - smoothstep(0.18, 0.78, flank);
        window = aperture * (1.0 - rim) * smoothstep(0.0, 0.16, t)
                 * (1.0 - smoothstep(0.78, 1.0, t));
        float scatter = saturate(1.0 - bio) * aperture;
        glow += scatter * float3(0.66, 0.72, 0.10);
        scar = smoothstep(1.04, 1.48, bio);
        float stitch = 0.5 + 0.5 * cos(76.0 * axis + 44.0 * t);
        float3 callus = mix(float3(0.40, 0.13, 0.20), float3(1.0, 0.69, 0.39),
                            saturate(0.12 + 0.38 * stitch + 0.56 * scar));
        glow = mix(glow, callus, scar);
    }
    if (organ == 1) glow += bio * float3(0.95, 0.31, 0.15);
    if (organ == 2) glow = mix(glow, float3(1.0, 0.42, 0.17), saturate(bio * 2.2));
    if (organ == 7) glow += bio * float3(1.14, 1.00, 0.16);
    if (wound >= 5.5 && wound < 9.5) {
        // Bright green for poison, pink for tide fever. Pulse with the heart.
        float3 tint = wound >= 7.5 ? float3(0.62,1.0,0.06) : float3(1.0,0.06,0.40);
        float beat = saturate(wound - (wound >= 7.5 ? 8.0 : 6.0));
        glow = tint * (0.78 + 0.62 * beat + 0.48 * rim);
    } else if (wound >= 3.5 && wound < 5.5) {
        float loss = saturate(wound - 4.0);
        float split = abs(t - 0.59 - 0.09 * sin(16.0 * axis + 0.8));
        float ember = exp(-24.0 * split) * (0.74 + 0.22 * sin(6.7 * time));
        float3 lesion = float3(0.24,0.045,0.09) + float3(1.0,0.49,0.16) * (ember + 0.63 * rim);
        glow = mix(glow, lesion, sqrt(loss));
    }
    // Submerge colonies below the swimming plane in blue scattering.
    float depth = smoothstep(0.35,3.8,-height);
    float3 fog = float3(0.008,0.058,0.093);
    glow = mix(glow,fog,depth*0.94);
    float opacity = 1.0;
    if (organ==0) opacity = saturate(0.44 + 0.46*rim + 0.18*vein - 0.19*window + 0.54*scar);
    if (organ==0 && drySkin) opacity = saturate(opacity + 0.17);
    if (organ==21) opacity = 0.74 + rim * 0.23;
    if (organ==2) opacity = saturate(0.68+0.24*rim+0.08*vein);
    if (organ==6) opacity = 0.19+0.32*rim+0.16*vein;
    if (organ==10) opacity = saturate(0.12 + 0.53*rim + 0.29*vein);
    if (cloaked) opacity *= mix(0.19,0.62,rim);
    return half4(half3(glow), half(mix(opacity,1.0,release)));
}
