#include <metal_stdlib>
#include <RealityKit/RealityKit.h>
using namespace metal;

// Camera-relative sky. Both moons have independent terminators, basins and rims.
static inline float shoreHash(float2 v) {
    float3 q = fract(float3(v.xyx) * float3(0.1031, 0.11369, 0.13787));
    q += dot(q, q.yzx + 19.19);
    return fract((q.x + q.y) * q.z);
}
static inline float shelfNoise(float2 p) {
    float2 cell = floor(p);
    float2 u = fract(p);
    u = u * u * (3.0 - 2.0 * u);
    return mix(mix(shoreHash(cell), shoreHash(cell + float2(1, 0)), u.x),
               mix(shoreHash(cell + float2(0, 1)), shoreHash(cell + 1.0), u.x), u.y);
}
static inline float3 shoreMoon(float3 sky, float3 view, float3 axis, float radius, float3 hue) {
    float gap = length(view - axis) / radius;
    float3 halo = hue * exp(-1.75 * abs(gap - 1.0)) * 0.065;
    if (gap > 1.016) return sky + halo;
    float3 right = normalize(cross(axis, float3(0, 1, 0)));
    float3 up = cross(right, axis);
    float2 disc = float2(dot(view, right), dot(view, up)) / radius;
    float3 n = float3(disc, sqrt(saturate(1.0 - dot(disc, disc))));
    float light = smoothstep(-0.2, 0.68, dot(n, normalize(float3(0.93, -0.49, 0.35))));
    float basin = shelfNoise(disc * 4.7) * 0.26 + shelfNoise(disc * 15.0) * 0.16;
    float3 moon = hue * (1.21 - basin) * (0.25 + 0.89 * light);
    moon += float3(0.25, 0.36, 0.55) * pow(saturate(gap), 9.0);
    return mix(sky + halo, moon + sky * 0.21, 1.0 - smoothstep(0.986, 1.01, gap));
}

[[visible]] void twinDawn(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 d = normalize(p.geometry().world_position() - ink.xyz);
    float t = ink.w;
    float h = max(0.0, d.y);
    float sun = length(d - normalize(float3(0.16, 0.046, -1.0)));
    float3 sky = mix(float3(0.74, 0.244, 0.118), float3(0.119, 0.065, 0.218),
                     smoothstep(0.0, 0.214, h));
    sky = mix(sky, float3(0.008, 0.009, 0.064), smoothstep(0.07, 0.55, h));
    sky += float3(1.3, 0.59, 0.19) * (exp(-sun * 6.4) + 0.67 * exp(-abs(d.y) * 23.0));
    float2 sphere = d.xy / (1.15 + abs(d.z)) * 310.0;
    float stars = smoothstep(0.967, 1.0, shoreHash(floor(sphere)));
    stars *= 1.0 - smoothstep(0.01, 0.23, length(fract(sphere) - 0.5));
    sky += float3(0.48, 0.65, 1.0) * stars * smoothstep(0.1, 0.35, h);
    sky = shoreMoon(sky, d, normalize(float3(-0.46, 0.17, -1.0)), 0.077, float3(0.62, 0.81, 1));
    sky = shoreMoon(sky, d, normalize(float3(-0.25, 0.21, -1.0)), 0.032, float3(1, 0.76, 0.61));
    sky += float3(2.4, 1.97, 1.21) * (1.0 - smoothstep(0.043, 0.046, sun));
    // Windswept, copper-lit cirrus sit in front of the celestial bodies.
    float2 q = float2(d.x + 0.48 * d.z, d.y) * float2(6.3, 42.0);
    q.y += 0.7 * sin(q.x + d.z);
    q.x += t * 0.023;
    float cloud = shelfNoise(q) * 0.65 + shelfNoise(q * 2.19) * 0.35;
    float veil = smoothstep(0.58, 0.82, cloud) * (1.0 - smoothstep(0.11, 0.39, h));
    sky = mix(sky, float3(0.94, 0.37, 0.23) + sky * 0.24, veil * 0.56);
    p.surface().set_emissive_color(half3(sky));
}

static inline float3 shoreHaze(float3 color, float distance, float y) {
    float fog = smoothstep(6.0, 55.0, distance) * 0.73;
    float3 horizon = mix(float3(0.31, 0.159, 0.22), float3(0.106, 0.054, 0.19),
                         smoothstep(0.0, 8.0, y));
    return mix(color, horizon, fog);
}
[[visible]] void basaltShelf(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float3 n = normalize(p.geometry().normal());
    float2 zone = p.geometry().uv0();
    float t = ink.z;
    float range = length(q.xz - ink.xy);
    float edge = length(q.xz);
    float2 stone = q.xz * float2(0.89, 1.27);
    float ridge = shelfNoise(stone);
    float grain = shelfNoise(stone * 5.37 + ridge * 1.52);
    float seam = abs(sin(0.76 * q.x + 2.84 * q.z + grain * 0.74 + ridge * 4.1));
    float3 ground = mix(float3(0.023, 0.014, 0.047), float3(0.134, 0.064, 0.092), ridge);
    ground += float3(0.014, 0.028, 0.035) * grain;
    ground *= 0.71 + 0.67 * saturate(0.5 + n.z * 3.2);
    ground += float3(0.036, 0.058, 0.085) * (1.0 - smoothstep(0.0, 0.12, seam));
    if (ink.w > 0.5) {
        float mica = smoothstep(0.83, 0.98, shelfNoise(q.xz * 19.0));
        ground += mica * float3(0.22, 0.107, 0.035);
    }
    // Brackish pool shorelines and the command refuge. A swimmer makes
    // concentric capillary waves when close enough to disturb the surface.
    float radius = zone.x;
    if (radius < 1.45) {
        float wave = 0.5 + 0.5 * cos(33.0 * radius + 1.2 * grain - 1.8 * t);
        float ripple = sin(18.5 * range - 5.7 * t) * exp(-0.54 * range);
        float3 water = mix(float3(0.002, 0.042, 0.082), float3(0.009, 0.24, 0.237),
                           saturate(0.37 + 0.63 * ridge + 0.13 * ripple));
        water += float3(0.041, 0.131, 0.145) * wave * wave * saturate(0.44 + ripple);
        float shallows = smoothstep(0.78, 1.04, radius + 0.055 * wave);
        float3 foam = float3(0.125, 0.86, 0.87);
        water += foam * shallows * (0.19 + 0.25 * grain);
        ground = mix(ground, water, 1.0 - smoothstep(0.98, 1.06, radius));
        ground += foam * exp(-65.0 * abs(radius - 1.0)) * (0.47 + 0.33 * wave);
        if (edge < 3.5) {
            float spokes = 0.65 + 0.35 * sin(8.0 * atan2(q.z, q.x) - t * 0.48);
            ground += float3(0.105, 0.61, 0.92) * spokes * exp(-75.0 * abs(radius - 0.87));
        }
    }
    if (zone.y < 1.55) {
        float r = zone.y;
        float heat = 0.58 + 0.42 * sin(5.1 * t + grain + r * 9.7);
        float fracture = 1.0 - smoothstep(0.0, 0.29, abs(sin(25.0 * r + 5.0 * ridge + grain)));
        float3 acid = float3(0.94, 0.079, 0.018) * (0.18 + heat * 0.36 + fracture);
        acid += float3(1.21, 0.43, 0.048) * exp(-4.3 * r);
        ground = mix(ground, acid, 1.0 - smoothstep(0.89, 1.0, r));
        ground += float3(1.42, 0.21, 0.041) * exp(-57.0 * abs(r - 1.0));
    }
    float distant = smoothstep(22.0, 24.0, edge);
    float path = exp(-1.1 * abs(q.x + q.z * 0.16 + 0.54 * sin(q.z * 2.0)));
    float shimmer = 0.54 + 0.46 * sin(q.z * 8.1 + t * 1.48 + grain * 5.1);
    float3 sea = float3(0.036, 0.056, 0.117) + float3(0.82, 0.33, 0.14) * path * shimmer;
    ground = mix(ground, sea, distant);
    ground += float3(0.17, 0.28, 0.38) * exp(-11.0 * abs(edge - 22.0));
    p.surface().set_emissive_color(half3(shoreHaze(ground, range, q.y)));
}

[[visible]] void basaltFlutes(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float3 n = normalize(p.geometry().normal());
    float2 uv = p.geometry().uv0();
    float facing = abs(dot(n, normalize(float3(0.17, 0.44, -1.0))));
    float layer = q.y * 3.9 + 1.1 * sin(0.71 * q.x + 0.32 * q.z) + 0.64 * sin(q.z * 3.38);
    float grain = shelfNoise(float2(q.x + q.z, layer));
    float3 color = mix(float3(0.017, 0.011, 0.044), float3(0.14, 0.061, 0.105), grain);
    color *= 0.63 + 0.44 * facing + 0.17 * cos(layer * 2.4);
    float ledge = smoothstep(0.87, 0.97, uv.y) + pow(saturate(n.y), 4.0);
    color += float3(0.41, 0.145, 0.058) * ledge * (0.42 + 0.4 * grain);
    color += float3(0.019, 0.073, 0.084) * exp(-13.0 * abs(sin(layer)));
    p.surface().set_emissive_color(half3(shoreHaze(color, max(0.0, length(q.xz - ink.xy) - 19.0), q.y * 0.68)));
}

[[visible]] void shoreBreeze(realitykit::geometry_parameters p) {
    float t = p.uniforms().custom_parameter().z;
    float3 q = p.geometry().model_position();
    float v = p.geometry().uv0().y;
    float sway = sin(t * 1.46 + 0.84 * q.x + 0.48 * q.z);
    float height = clamp(q.y, 0.0, 3.8);
    float2 wind = float2(0.024 + 0.033 * height, 0.018) * (v * v * sway);
    p.geometry().set_model_position_offset(float3(wind.x, 0, wind.y));
}
[[visible]] void shoreOrchids(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float3 n = normalize(p.geometry().normal());
    float2 uv = p.geometry().uv0();
    float a = abs(fract(uv.x) * 2.0 - 1.0);
    float v = uv.y;
    float facing = abs(dot(n, normalize(float3(-0.31, 0.76, -0.71))));
    float3 body = uv.x > 3.5 ? float3(0.087, 0.034, 0.092) : float3(0.012, 0.088, 0.072);
    float3 veins = uv.x > 1.5 ? float3(0.92, 0.22, 0.072) : float3(0.039, 0.58, 0.43);
    float filament = exp(-13.0 * a) + 0.71 * smoothstep(0.84, 0.995, a);
    float ribs = 0.46 + 0.54 * cos(48.0 * v - 5.9 * a);
    float3 col = body * (0.35 + facing * 1.4) + veins * (0.12 * ribs + 0.34 * filament) * v;
    col += veins * smoothstep(0.72, 1.0, v) * (0.42 + 0.3 * filament);
    if (uv.x > 5.5) {
        float pulse = 0.8 + 0.2 * sin(ink.z * 1.8 + q.x);
        col = mix(float3(0.033, 0.08, 0.071), float3(1.54, 0.69, 0.14) * pulse,
                  smoothstep(0.59, 0.87, v));
    }
    p.surface().set_emissive_color(half3(shoreHaze(col, length(q.xz - ink.xy), q.y)));
}

[[visible]] void amberFruit(realitykit::surface_parameters p) {
    float2 uv = p.geometry().uv0();
    float3 n = normalize(p.geometry().normal());
    float speck = 0.52 + 0.48 * cos(31.4159 * uv.x + uv.y * 1.5);
    float lens = 1.0 - smoothstep(0.04, 0.41, abs(uv.y - 0.53));
    float3 pod = float3(1.31, 0.41, 0.018) * (0.64 + 0.4 * speck + 0.43 * lens);
    pod += float3(1.44, 1.12, 0.34) * pow(saturate(n.y), 4.0);
    float3 cup = mix(float3(0.095, 0.065, 0.021), float3(1.1, 0.38, 0.06), uv.y);
    p.surface().set_emissive_color(half3(uv.x < 1.5 ? pod : cup));
}

[[visible]] void ancestralNest(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float2 uv = p.geometry().uv0();
    float r = uv.y;
    float3 gold = mix(float3(1.43, 0.73, 0.16), float3(0.12, 1.35, 0.48), ink.y);
    float3 color;
    float opacity;
    if (uv.x > 1.5) {
        float rib = exp(-10.0 * abs(fract(uv.x) - 0.5));
        color = gold * (0.32 + r * r * 0.48 + 0.44 * rib);
        opacity = 0.83;
    } else {
        float home = exp(-127.0 * abs(r - ink.z));
        float t = 0.72 + 0.28 * cos(39.0 * r - ink.w * 1.75);
        color = gold * (0.37 + 0.68 * home);
        opacity = saturate(home + 0.23 * t * (1.0 - smoothstep(ink.z - 0.08, ink.z, r)));
        if (ink.x >= 0.0) {
            float edge = exp(-127.0 * abs(r - 1.0));
            float wave = exp(-43.0 * abs(r - ink.x));
            float active = 1.0 - smoothstep(0.98, 1.0, r);
            color = float3(1.62, 0.053, 0.021) + float3(0.71, 0.63, 0.17) * wave;
            opacity = saturate(edge + wave * 0.88 + active * (0.13 + ink.x * 0.24));
        }
    }
    p.surface().set_emissive_color(half3(color));
    p.surface().set_opacity(half(opacity));
}

[[visible]] void pollenFlight(realitykit::geometry_parameters p) {
    float3 q = p.geometry().model_position();
    float t = p.uniforms().custom_parameter().z;
    float phase = q.x * 0.56 + q.z * 0.47;
    float sway = sin(t * 0.61 + phase);
    float rise = sin(t * 1.24 + q.z * 0.9 + phase);
    p.geometry().set_model_position_offset(float3(0.84 * sway, 0.28 * rise, 0.33 * sway));
}
[[visible]] void amberPollen(realitykit::surface_parameters p) {
    float4 ink = p.uniforms().custom_parameter();
    float3 q = p.geometry().world_position();
    float d = length(p.geometry().uv0() - 0.5);
    float light = 0.54 + 0.38 * sin(q.x + q.z * 2.0 + ink.z * 2.43);
    light *= 1.0 - smoothstep(5.5, 15.0, length(q.xz - ink.xy));
    p.surface().set_emissive_color(half3(1.34, 0.64, 0.17));
    p.surface().set_opacity(half((1.0 - smoothstep(0.12, 0.49, d)) * light));
}
