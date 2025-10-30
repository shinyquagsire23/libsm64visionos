//
//  Shaders.metal
//  libsm64visionos__
//
//  Created by Max Thomas on 10/29/25.
//

// File for Metal kernel and shader functions

#include <metal_stdlib>
#include <simd/simd.h>

// Including header shared between this Metal shader code and Swift/C code executing Metal API commands
#import "ShaderTypes.h"

using namespace metal;

typedef struct
{
    float3 position [[attribute(VertexAttributePosition)]];
    float3 normal [[attribute(VertexAttributeNormal)]];
    float3 color [[attribute(VertexAttributeColor)]];
    float2 texCoord [[attribute(VertexAttributeTexcoord)]];
} Vertex;

typedef struct
{
    float4 position [[position]];
    float3 normal;
    float3 light;
    float3 color;
    float2 texCoord;
} ColorInOut;

typedef struct
{
    float3 position [[attribute(VertexAttributePosition)]];
    float2 texCoord [[attribute(VertexAttributeTexcoord)]];
} VertexBasic;

typedef struct
{
    float4 position [[position]];
    float4 color;
    float2 texCoord;
} ColorInOutPlane;

vertex ColorInOut vertexShader(Vertex in [[stage_in]],
                               ushort amp_id [[amplification_id]],
                               constant Uniforms & uniforms [[ buffer(BufferIndexUniforms) ]],
                               constant ViewProjectionArray & viewProjectionArray [[ buffer(BufferIndexViewProjection) ]])
{
    ColorInOut out;

    matrix_float3x3 view = {
     uniforms.modelMatrix[0].xyz,
     uniforms.modelMatrix[1].xyz,
     uniforms.modelMatrix[2].xyz,
    };

    float4 position = float4(in.position * 0.001, 1.0);
    out.position = viewProjectionArray.viewProjectionMatrix[amp_id] * uniforms.modelMatrix * position;
    out.texCoord = in.texCoord;
    out.light = transpose(view) * normalize(float3(1));
    out.normal = in.normal;
    out.color = in.color;

    return out;
}

fragment float4 fragmentShader(ColorInOut in [[stage_in]],
                               texture2d<half> colorMap     [[ texture(TextureIndexColor) ]])
{
    constexpr sampler colorSampler(mip_filter::linear,
                                   mag_filter::linear,
                                   min_filter::linear);

    float light = .5 + .5 * clamp(dot(in.normal, in.light), 0., 1.);
    half4 texColor = colorMap.sample(colorSampler, in.texCoord.xy);
    float val = texColor.a;//in.texCoord.x >= 0. ? texColor.a : 0.0;
    float3 colorOut = mix(float3(in.color), float3(texColor.rgb), float3(val,val,val));

    return float4(colorOut.rgb * light, 1.0);
}

vertex ColorInOutPlane planeVertexShader(VertexBasic in [[stage_in]],
                               ushort amp_id [[amplification_id]],
                               constant ViewProjectionArray & viewProjectionArray [[ buffer(BufferIndexViewProjection) ]],
                               constant Uniforms & uniforms [[ buffer(BufferIndexUniforms) ]],
                               constant PlaneUniform & planeUniform [[ buffer(BufferIndexPlaneUniforms) ]])
{
    ColorInOutPlane out;

    float4 position = float4(in.position, 1.0);
    out.position = viewProjectionArray.viewProjectionMatrix[amp_id] * uniforms.modelMatrix * planeUniform.planeTransform * position;
    out.texCoord = in.texCoord;
    out.color = planeUniform.planeColor;

    return out;
}

fragment float4 planeFragmentShader(ColorInOutPlane in [[stage_in]])
{
    float4 color = in.color;
    /*if (color.a <= 0.0) {
        discard_fragment();
        return float4(0.0, 0.0, 0.0, 0.0);
    }*/
    return color;
}
