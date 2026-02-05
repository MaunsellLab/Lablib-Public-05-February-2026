//
// LLBar.m
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLBar.h>
#import <Lablib/LLSystemUtil.h>

BOOL barRenderWarned = NO;

@implementation LLBar
{
    id<MTLDepthStencilState> depthStencilState;
    id<MTLRenderPipelineState> _pipelineState; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kMaxBuffersInFlight]; // triple buffering for each layer of Gabor
}

- (void)directSetForeColor:(NSColor *)newColor;
{
    vector_uchar4 textureImageBytes = {newColor.blueComponent * 0xff, newColor.greenComponent * 0xff,
                                            newColor.redComponent * 0xff, newColor.alphaComponent * 0xff};
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};

    for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        [_texture[bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                 bytesPerRow:sizeof(textureImageBytes)];
    }
    [super directSetForeColor:newColor];
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    NSError *error;
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    vector_uchar4 textureImageBytes = {0xff, 0xff, 0xff, 0xff};

    if ((self = [super init]) == nil) {
        return nil;
    }
    self.stimName = @"Bar";                       // make our keys different from other LLVisualStimuli
    [keys addObjectsFromArray:@[kLLLengthDegKey, kLLWidthDegKey]];
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;

    // Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
    // If we do this directly here, the value will be updated if there are default values.

    self.directionDeg = 0;
    self.widthDeg = 0.1;
    self.lengthDeg = 1.0;
    self.foreColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0];

    NSUInteger numVertices = kNumQuadVertices;
    for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _vertices[bufferIndex] = [params.stimView.device newBufferWithLength:numVertices * sizeof(LLVertex)
                                                                 options:MTLResourceStorageModeShared];
        _vertices[bufferIndex].label = @"Vertex Buffer LLBar";
    }
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;
    textureDescriptor.width =  textureDescriptor.height = kTextureImageSizePix;     // 0D texture (single pixel)

    // Set up the textures for the bar
    for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _texture[bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                 bytesPerRow:sizeof(textureImageBytes)];
    }

    // Prepare the stencil descriptor (so we aren't clipped by previous stencils

    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.label = [NSString stringWithFormat:@"LLBar MTLDepthStencilState"];
    depthStencilState = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];

    // Set up a descriptor for creating a pipeline state object

    MTLRenderPipelineDescriptor *pipelineStateDescriptor = [[MTLRenderPipelineDescriptor alloc] init];
    pipelineStateDescriptor.stencilAttachmentPixelFormat = MTLPixelFormatStencil8;
    pipelineStateDescriptor.colorAttachments[0].pixelFormat = params.pixelFormat;
    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device];    // load shaders from .metal file
    id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
    id<MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertexShader"];
    pipelineStateDescriptor.vertexFunction = vertexFunction;

    // Create our render pipeline states.
    // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the Gabor

    error = NULL;
    pipelineStateDescriptor.label = @"LLBar Pipeline";
    pipelineStateDescriptor.colorAttachments[0].blendingEnabled = NO;
    pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
    _pipelineState = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"LLBar: Failed to created pipeline state, error %@", error);
    }
    return self;
}

- (float)orientationDeg;
{
    return self.directionDeg;
}

// Update the current vertex buffer to correctly draw the bar.

- (void)prepareNextFrame;
{
    simd_float3 rotatedVector;
    float halfWidthPix = self.lengthDeg / 2.0 * pixelsPerDeg;
    float halfHeightPix = self.widthDeg / 2.0 * pixelsPerDeg;
    simd_float3 positionVector = {0.0, 0.0, 1.0};

    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if ((frameToPrepare < 0) || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    float set0[3] = {1.0, -1.0, -1.0};
    float set1[3] = {-1.0, -1.0, 1.0};
    float set2[3] = {1.0, -1.0, 1.0};
    LLVertex *vertices = _vertices[(numBuffersPrepared % kMaxBuffersInFlight)].contents;
    simd_float3x3 rotationMaxtrix = [self makeRotationMatrix:self.directionDeg xOffsetDeg:self.azimuthDeg
                                                  yOffsetDeg:self.elevationDeg];
    for (long index = 0; index < 3; index++) {
        positionVector.x = halfWidthPix * set0[index];
        positionVector.y = halfHeightPix * set1[index];
        rotatedVector = matrix_multiply(rotationMaxtrix, positionVector);       // order of arguments matters
        vertices[index].position.x = rotatedVector.x;
        vertices[index].position.y = rotatedVector.y;
        vertices[index].textureCoordinate.x = 0.0;
        vertices[index].textureCoordinate.y = 0.0;
        positionVector.x = halfWidthPix * set2[index];
        positionVector.y = halfHeightPix * -set0[index];
        rotatedVector = matrix_multiply(rotationMaxtrix, positionVector);
        vertices[index + 3].position.x = rotatedVector.x;
        vertices[index + 3].position.y = rotatedVector.y;
        vertices[index + 3].textureCoordinate.x = 0.0;
        vertices[index + 3].textureCoordinate.y = 0.0;
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    [renderLock unlock];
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
    [renderLock lock];                                      // must not render during a disable
    if (nextFrameToRender == self.frameCounter) {
        if (!beforeOnFrame && !atOrAfterOffFrame && nextFrameToRender == self.frameCounter) {
            [renderEncoder setDepthStencilState:depthStencilState];
            [renderEncoder setRenderPipelineState:_pipelineState];
            [renderEncoder setVertexBuffer:_vertices[numBuffersSent % kMaxBuffersInFlight] offset:0
                                   atIndex:LLVertexInputIndexVertices];
            [renderEncoder setFragmentTexture:_texture[numBuffersSent % kMaxBuffersInFlight]
                                      atIndex:LLTextureIndexBaseColor];
            [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:kNumQuadVertices];
            numBuffersRendered++;
            numBuffersSent++;
            nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
        }
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

- (void)runSettingsDialog;
{
    NSArray *topObjects;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLBar" owner:self topLevelObjects:&topObjects];
        topLevelObjects = topObjects;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Bar", bindingName];
        }
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setForeColor:(NSColor *)newColor;
{
    [self directSetForeColor:newColor];
    [super setForeColor:newColor];
}

- (void)setOrientationDeg:(float)newOri;
{
    [self setDirectionDeg:newOri];
}

@end

