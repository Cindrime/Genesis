#include "Chromatophore.h"

// The CPU supplies fixtures, not expected pixels. Each sample uses the app's
// material function with a known viewing angle and fixed light coordinates.
kernel void checkMantle(const device float4 *inputs [[buffer(0)]],
                        device float4 *outputs [[buffer(1)]],
                        uint id [[thread_position_in_grid]]) {
    float4 a = inputs[2*id];
    float4 b = inputs[2*id+1];
    float3 viewDir = float3(0, 1, 0);
    float4 ink = float4(0.02, 0.92, 0.78, a.w);
    outputs[id] = float4(mantleSample(ink, a.xy, float2(a.z, b.x),
        viewDir, viewDir, b.y, b.z));
}
