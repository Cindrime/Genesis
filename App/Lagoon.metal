#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

[[visible]] void chromatophore(realitykit::surface_parameters p) {
    auto g = p.geometry();
    float4 ink = p.uniforms().custom_parameter();
    // Read the transient light from the same vertex buffer as the pose.
    bool aurora = fmod(ink.w,2.0) > 0.5;
    bool drySkin = ink.w > 1.5;
    ink.w = g.uv1().x;
    bool cloaked = ink.w < -1.5;
    if (cloaked) ink.w = 0.0;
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
    // uv.x carries an integer tissue id and a folded coordinate from one flank to the other.
    // The branching field stays anchored on the skin while a pulse travels down it.
    float flank = abs(fract(g.uv0().x)/0.19-1.0);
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
        float breath = saturate(abs(g.uv1().y - 0.5) - 10.5);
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
    glow = mix(glow,float3(1.,0.21,0.14),saturate(-ink.w));
    // A physiological signal -s or 1+s (if V is mirrored) decodes to s.
    // The mantle carries two mutually exclusive fields. The meal shines
    // through the ventral tract and an old scar takes precedence on its rim.
    float bio = max(0.0, abs(g.uv1().y - 0.5) - 0.5);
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
    float depth = smoothstep(0.35,3.8,-g.world_position().y);
    float3 fog = float3(0.008,0.058,0.093);
    glow = mix(glow,fog,depth*0.94);
    p.surface().set_emissive_color(half3(glow));
    float opacity = 1.0;
    if (organ==0) opacity = saturate(0.44 + 0.46*rim + 0.18*vein - 0.19*window + 0.54*scar);
    if (organ==0 && drySkin) opacity = saturate(opacity + 0.17);
    if (organ==21) opacity = 0.74 + rim * 0.23;
    if (organ==2) opacity = saturate(0.68+0.24*rim+0.08*vein);
    if (organ==6) opacity = 0.19+0.32*rim+0.16*vein;
    if (organ==10) opacity = saturate(0.12 + 0.53*rim + 0.29*vein);
    if (cloaked) opacity *= mix(0.19,0.62,rim);
    p.surface().set_opacity(half(mix(opacity,1.0,release)));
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
