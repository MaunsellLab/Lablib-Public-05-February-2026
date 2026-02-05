
//
// LLText.h
// Visual stimulus made of arbitrary text.  Largely based on the text rendering example in MetalExtrudeText
//
// Copyright 2004-2026. All rights reserved.

#import <simd/simd.h>
#import <ModelIO/ModelIO.h>
#import "LLText.h"
#import "LLTextMesh.h"
#import <Lablib/LLMathUtil.h>

typedef struct {
    simd_float4x4 projectionMatrix;
    simd_float4x4 modelViewMatrix;
} Uniforms;

static const size_t kUniformAlignment = 256;
static const size_t kAlignedUniformsSize = ((sizeof(Uniforms) + kUniformAlignment - 1) / kUniformAlignment) * kUniformAlignment;

@interface LLText()
{
    id <MTLTexture> baseColorTexture[kMaxBuffersInFlight];
}
    @property (nonatomic, strong) id <MTLDepthStencilState> depthStencilState;
    @property (nonatomic, strong) id <MTLDevice> device;
    @property (nonatomic, strong) id <MTLBuffer> dynamicUniformBuffer;
    @property (nonatomic, strong) id <MTLRenderPipelineState> pipelineState;
    @property (nonatomic, assign) matrix_float4x4 projectionMatrix;
    @property (nonatomic, assign) float rotation;
    @property (nonatomic, strong) MTKMesh *textMesh;
    @property (nonatomic, readonly, strong) MDLVertexDescriptor *vertexDescriptor;

@end

@implementation LLText

- (nonnull instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    if ((self = [super init]) == nil) {
        return nil;
    }
    _stimName = @"Text";                       // make our keys different from other LLVisualStimuli
    _device = params.stimView.device;
    _vertexDescriptor = [MDLVertexDescriptor new];
    _vertexDescriptor.attributes[0].format = MDLVertexFormatFloat3;
    _vertexDescriptor.attributes[0].offset = 0;
    _vertexDescriptor.attributes[0].bufferIndex = 0;
    _vertexDescriptor.attributes[0].name = MDLVertexAttributePosition;
    _vertexDescriptor.attributes[1].format = MDLVertexFormatFloat3;
    _vertexDescriptor.attributes[1].offset = sizeof(float) * 3;
    _vertexDescriptor.attributes[1].bufferIndex = 0;
    _vertexDescriptor.attributes[1].name = MDLVertexAttributeNormal;
    _vertexDescriptor.attributes[2].format = MDLVertexFormatFloat2;
    _vertexDescriptor.attributes[2].offset = sizeof(float) * 6;
    _vertexDescriptor.attributes[2].bufferIndex = 0;
    _vertexDescriptor.attributes[2].name = MDLVertexAttributeTextureCoordinate;
    _vertexDescriptor.layouts[0].stride = sizeof(float) * 8;
    _fontSizePt = 32;
    [self setText:@"(uninitialized text)"];
    _fontSizePt = 72;

    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;
    textureDescriptor.width =  textureDescriptor.height = kOnePixelTextureImageSizePix;
    for (long b = 0; b < kMaxBuffersInFlight; b++) {
        baseColorTexture[b] = [_device newTextureWithDescriptor:textureDescriptor];
    }
    [self directSetForeColor:[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0]];
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;
    self.foreColor = [NSColor colorWithCalibratedRed:1.0 green:0.0 blue:0.0 alpha:1.0];

    // Prepare the stencil descriptor (so we aren't clipped by previous stencils
    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.label = [NSString stringWithFormat:@"LLText MTLDepthStencilState"];
    _depthStencilState = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];

    // Set up a descriptor for creating a pipeline state object
    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device];    // load shaders from .metal file
    id <MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertex_main"];
    id <MTLFunction> fragmentFunction = [defaultLibrary newFunctionWithName:@"fragment_main"];

    MTLRenderPipelineDescriptor *pipelineStateDescriptor = [[MTLRenderPipelineDescriptor alloc] init];
    pipelineStateDescriptor.sampleCount = params.stimView.sampleCount;
    pipelineStateDescriptor.vertexFunction = vertexFunction;
    pipelineStateDescriptor.fragmentFunction = fragmentFunction;
    pipelineStateDescriptor.vertexDescriptor = MTKMetalVertexDescriptorFromModelIO(self.vertexDescriptor);
    pipelineStateDescriptor.sampleCount = params.stimView.sampleCount;
    pipelineStateDescriptor.colorAttachments[0].pixelFormat = params.stimView.colorPixelFormat;
    pipelineStateDescriptor.depthAttachmentPixelFormat = params.stimView.depthStencilPixelFormat;
    pipelineStateDescriptor.stencilAttachmentPixelFormat = params.stimView.depthStencilPixelFormat;

    NSError *error = NULL;
    _pipelineState = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"LLText: Failed to created pipeline state, error %@", error);
    }
    float aspect = params.stimView.frame.size.width / (float)params.stimView.frame.size.height;
    _projectionMatrix = matrix_perspective_right_hand(65.0f * (M_PI / 180.0f), aspect, 0.1f, 100.0f);
    NSUInteger uniformBufferSize = kAlignedUniformsSize * kMaxBuffersInFlight;
    _dynamicUniformBuffer = [_device newBufferWithLength:uniformBufferSize options:MTLResourceStorageModeShared];
    return self;
}

// Check the next frame to prepare.  We don't ever update the vector buffers or others, but we need to check
// whether the on or off frames need to be updated. The call to nextFrameToPrepare will advance the stimulus
// parameter list as needed

- (void)prepareNextFrame;
{
    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if ((frameToPrepare >= 0) && !kNoBuffersAvailable) {
        Uniforms *uniforms = (Uniforms *)(self.dynamicUniformBuffer.contents +
                                          kAlignedUniformsSize * (numBuffersPrepared % kMaxBuffersInFlight));
        uniforms->projectionMatrix = self.projectionMatrix;
        vector_float3 axis = {0, 1, 0};
        matrix_float4x4 modelMatrix = simd_mul(matrix4x4_rotation(self.directionDeg * kRadiansPerDeg, axis),
                        matrix4x4_scale(0.02));
        matrix_float4x4 viewMatrix = matrix4x4_translation(0.0, 0.0, -8.0);
        uniforms->modelViewMatrix = matrix_multiply(viewMatrix, modelMatrix);

        vector_uchar4 textureImageBytes = {0xff * [self.foreColor blueComponent],
            0xff * [self.foreColor greenComponent], 0xff * [self.foreColor redComponent],
            0xff * [self.foreColor alphaComponent]};
        MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
        [baseColorTexture[numBuffersPrepared % kMaxBuffersInFlight] replaceRegion:region mipmapLevel:0
            withBytes:&textureImageBytes bytesPerRow:sizeof(textureImageBytes)];
        lastFramePrepared = frameToPrepare;                 // we're already prepared in advance
        numBuffersPrepared++;
    }
    [renderLock unlock];
    return;
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0) {
        return response;
    }
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        lastFramePrepared = nextFrameToRender = -1;
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag(
        return response;
    }
    if (nextFrameToRender == self.frameCounter) {
        [renderLock lock];                                      // must not render during a disable
        [renderEncoder setFrontFacingWinding:MTLWindingCounterClockwise];
        [renderEncoder setCullMode:MTLCullModeBack];
        [renderEncoder setRenderPipelineState:self.pipelineState];
        [renderEncoder setDepthStencilState:self.depthStencilState];
        [renderEncoder setVertexBuffer:self.dynamicUniformBuffer
                                offset:kAlignedUniformsSize * (numBuffersSent % kMaxBuffersInFlight) atIndex:1];
        int i = 0;
        for (MTKMeshBuffer *vertexBuffer in self.textMesh.vertexBuffers) {
            if ([vertexBuffer isKindOfClass:[MTKMeshBuffer class]]) {
                [renderEncoder setVertexBuffer:vertexBuffer.buffer offset:vertexBuffer.offset atIndex:i++];
            }
        }
        [renderEncoder setFragmentTexture:baseColorTexture[numBuffersSent % kMaxBuffersInFlight] atIndex:0];
        for (MTKSubmesh *submesh in self.textMesh.submeshes) {
            [renderEncoder drawIndexedPrimitives:submesh.primitiveType
                                      indexCount:submesh.indexCount
                                       indexType:submesh.indexType
                                     indexBuffer:submesh.indexBuffer.buffer
                               indexBufferOffset:submesh.indexBuffer.offset];
        }
        numBuffersRendered++;
        numBuffersSent++;
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
        [renderLock unlock];                                    // have to unlock to permit the disable
    }
    self.frameCounter++;
    return response;
}

- (void)setFontSizePt:(long)newFontSizePt;
{
    _fontSizePt = newFontSizePt;
    [self setText:self.text];
}

- (void)setText:(NSString *)newText;
{
    _text = newText;
    CTFontRef font = CTFontCreateWithName((__bridge CFStringRef)@"Helvetica-Bold", _fontSizePt, NULL);
    MTKMeshBufferAllocator *bufferAllocator = [[MTKMeshBufferAllocator alloc] initWithDevice:_device];
    _textMesh = [LLTextMesh meshWithString:newText font:font extrusionDepth:0.0 vertexDescriptor:_vertexDescriptor
                           bufferAllocator:bufferAllocator];
   _text = newText;
}

#pragma mark Matrix utilities

matrix_float4x4 matrix4x4_translation(float tx, float ty, float tz)
{
    return (matrix_float4x4) {{
        { 1,   0,  0,  0 },
        { 0,   1,  0,  0 },
        { 0,   0,  1,  0 },
        { tx, ty, tz,  1 }
    }};
}

static matrix_float4x4 matrix4x4_scale(float s) {
    return (matrix_float4x4) {{
        { s,   0,  0,  0 },
        { 0,   s,  0,  0 },
        { 0,   0,  s,  0 },
        { 0,   0,  0,  1 }
    }};
}

static matrix_float4x4 matrix4x4_rotation(float radians, vector_float3 axis)
{
    axis = vector_normalize(axis);
    float ct = cosf(radians);
    float st = sinf(radians);
    float ci = 1 - ct;
    float x = axis.x, y = axis.y, z = axis.z;

    return (matrix_float4x4) {{
        { ct + x * x * ci,     y * x * ci + z * st, z * x * ci - y * st, 0},
        { x * y * ci - z * st,     ct + y * y * ci, z * y * ci + x * st, 0},
        { x * z * ci + y * st, y * z * ci - x * st,     ct + z * z * ci, 0},
        {                   0,                   0,                   0, 1}
    }};
}

matrix_float4x4 matrix_perspective_right_hand(float fovyRadians, float aspect, float nearZ, float farZ)
{
    float ys = 1 / tanf(fovyRadians * 0.5);
    float xs = ys / aspect;
    float zs = farZ / (nearZ - farZ);

    return (matrix_float4x4) {{
        { xs,   0,          0,  0 },
        {  0,  ys,          0,  0 },
        {  0,   0,         zs, -1 },
        {  0,   0, nearZ * zs,  0 }
    }};
}

@end
