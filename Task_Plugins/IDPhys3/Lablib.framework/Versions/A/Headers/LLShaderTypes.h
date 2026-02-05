//
//  LLShaderTypes.h
//  Lablib
//  Types and enum constants shared between Metal shaders and C/ObjC source
//
//  Created by John Maunsell on 11/10/18.
//

#ifndef LLShaderTypes_h
#define LLShaderTypes_h

#import <simd/simd.h>

// Buffer index values shared between shader and C code to ensure Metal shader buffer inputs match
//   Metal API buffer set calls
typedef enum LLVertexInputIndex
{
    LLVertexInputIndexVertices     = 0,
    LLVertexInputIndexViewportSize = 1,
} LLVertexInputIndex;

// Texture index values shared between shader and C code to ensure Metal shader buffer inputs match
//   Metal API texture set calls
typedef enum LLTextureIndex
{
    LLTextureIndexBaseColor = 0,
} LLTextureIndex;

typedef struct
{
    vector_float2 position;
    vector_float2 textureCoordinate;
} LLVertex;

typedef struct
{
    vector_float2 position;
    vector_float2 textureCoordinate;
    float pointSizePix;
} LLPointVertex;

#endif /* LLShaderTypes_h */
