//
// LLDiodeStimulus.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLDiodeStimulus.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

BOOL diodeRenderWarned = NO;

@implementation LLDiodeStimulus
{
    id<MTLDepthStencilState> depthStencilState;
    id<MTLDevice> _device;
    id<MTLRenderPipelineState> _pipelineState; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kMaxBuffersInFlight]; // triple buffering for each layer of Gabor
}

// The draw function assumes than an OpenGL context has already been properly set up.

- (void)directSetForeColor:(NSColor *)newColor;
{
    vector_uchar4 textureImageBytes = {newColor.blueComponent * 0xff, newColor.greenComponent * 0xff,
        newColor.redComponent * 0xff, newColor.alphaComponent * 0xff};
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};

    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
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
    self.stimName = @"Diode";                    // make our keys different from other LLVisualStimuli
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;

    // Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
    // If we do this directly here, the value will be updated if there are default values.

    self.radiusDeg = 0.25;
    self.foreColor = [NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0];

    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _vertices[bufferIndex] = [params.stimView.device newBufferWithLength:
                                        kNumCircleVertices * sizeof(LLVertex) options:MTLResourceStorageModeShared];
        _vertices[bufferIndex].label = [NSString stringWithFormat:@"Vertex LLDiodeStim Shape %ld", bufferIndex];
    }
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;
    textureDescriptor.width = textureDescriptor.height = kOnePixelTextureImageSizePix;   // 0D texture (single pixel)

    // Set up the textures for the bar
    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _texture[bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                        bytesPerRow:sizeof(textureImageBytes)];
    }
    // Prepare the stencil descriptor (so we aren't clipped by previous stencils

    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.label = [NSString stringWithFormat:@"LLDiodeStim MTLDepthStencilState"];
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
    pipelineStateDescriptor.label = @"LLDiodeStim Pipeline";
    pipelineStateDescriptor.colorAttachments[0].blendingEnabled = NO;
    pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
    _pipelineState = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"LLDiodeStim: Failed to created pipeline state, error %@", error);
    }
    return self;
}

- (void)prepareNextFrame;
{
    float azimuthPix = self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x;
    float elevationPix = self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
    float radiusPix = self.radiusDeg * pixelsPerDeg;

    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if (frameToPrepare < 0 || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    long bufferIndex = (numBuffersPrepared % kMaxBuffersInFlight);
    LLVertex *vertices = _vertices[bufferIndex].contents;
    for (long element = 0; element < kNumCircleFanElements; element++) {
        vertices[element * 3].position.x = azimuthPix;    // vertex at center of Gabor
        vertices[element * 3].position.y = elevationPix;
        vertices[element * 3].textureCoordinate.x = 0.0;
        vertices[element * 3].textureCoordinate.y = 0.0;
        for (long offset = 1; offset < 3; offset++) {                    // vertices on radius
            float radians = (element + 2 - offset) * k2PI / kNumCircleFanElements;
            vertices[element * 3 + offset].position.x = azimuthPix + radiusPix * cos(radians);
            vertices[element * 3 + offset].position.y = elevationPix + radiusPix * sin(radians);
            vertices[element * 3 + offset].textureCoordinate.x = 0.0;
            vertices[element * 3 + offset].textureCoordinate.y = 0.0;
        }
    }
    lastFramePrepared = frameToPrepare;
    if (self.verbose > 5) {
        NSLog(@"%@ %@ (%p) prepareNextFrame: prepared %ld", bindingName, self.stimName, self,
              frameToPrepare);
    }
    numBuffersPrepared++;
    [renderLock unlock];
}

- (void)setForeColor:(NSColor *)newColor;
{
    [self directSetForeColor:newColor];
    [super setForeColor:newColor];
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    LLVisualStimResponse response = [self makeFrameResponse];
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        lastFramePrepared = nextFrameToRender = -1;
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag(
    }
    if (nextFrameToRender < 0) {
        return response;
    }
    if (nextFrameToRender < self.frameCounter) {            // dropped frame prep in middle of sequence?
        if (!diodeRenderWarned) {
            NSLog(@"next frame not ready %ld for %ld", nextFrameToRender, self.frameCounter);
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDiode" informativeText:[NSString stringWithFormat:
                   @"Attempt to render when no frames have been prepared (frame %ld, %ld ready).",
                   self.frameCounter, nextFrameToRender]];
            diodeRenderWarned = YES;
        }
        return response;
    }
    [renderLock lock];                                      // must not render during a disable
    if (nextFrameToRender == self.frameCounter) {
        if (self.verbose > 3) {
            NSLog(@"%@ about to render frame %ld", [self description], nextFrameToRender);
        }
        long bufferIndex = numBuffersSent % kMaxBuffersInFlight;
        [renderEncoder setDepthStencilState:depthStencilState];
        [renderEncoder setRenderPipelineState:_pipelineState];
        [renderEncoder setVertexBuffer:_vertices[bufferIndex] offset:0 atIndex:LLVertexInputIndexVertices];
        [renderEncoder setFragmentTexture:_texture[bufferIndex] atIndex:LLTextureIndexBaseColor];
        [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:kNumCircleVertices];
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p) renderUsingEncoder: rendered frame %ld", bindingName, self.stimName, self,
                  nextFrameToRender);
            if (self.verbose > 3) {
                NSLog(@"%@", [self description]);
            }
        }
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
        numBuffersSent++;
        numBuffersRendered++;
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

@end
