//
//  ShaderTypes.h
//  libsm64visionos__
//
//  Created by Max Thomas on 10/29/25.
//

//
//  Header containing types and enum constants shared between Metal shaders and Swift/ObjC source
//
#ifndef ShaderTypes_h
#define ShaderTypes_h

#ifdef __METAL_VERSION__
#define NS_ENUM(_type, _name) enum _name : _type _name; enum _name : _type
typedef metal::int32_t EnumBackingType;
#else
#import <Foundation/Foundation.h>
typedef NSInteger EnumBackingType;
#endif

#include <simd/simd.h>

typedef NS_ENUM(EnumBackingType, BufferIndex)
{
    BufferIndexMeshPositions  = 0,
    BufferIndexMeshNormals   = 1,
    BufferIndexMeshColors = 2,
    BufferIndexMeshTexcoord = 3,
    BufferIndexUniforms       = 4,
    BufferIndexViewProjection = 5,
    BufferIndexPlaneUniforms       = 6,
};

typedef NS_ENUM(EnumBackingType, VertexAttribute)
{
    VertexAttributePosition   = 0,
    VertexAttributeNormal     = 1,
    VertexAttributeColor      = 2,
    VertexAttributeTexcoord   = 3,
};

typedef NS_ENUM(EnumBackingType, TextureIndex)
{
    TextureIndexColor         = 0,
};

typedef struct
{
    matrix_float4x4 viewProjectionMatrix[2];
} ViewProjectionArray;

typedef struct
{
    matrix_float4x4 modelMatrix;
} Uniforms;

typedef struct
{
    matrix_float4x4 planeTransform;
    simd_float4 planeColor;
    float planeDoProximity;
} PlaneUniform;

#endif /* ShaderTypes_h */

