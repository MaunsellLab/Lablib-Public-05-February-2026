//
// LLDisplayGrid.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLDisplayGrid.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMathUtil.h>

typedef NS_ENUM(unsigned long, LLDisplayGridType) {kAziEleUnits = 0, kEccPolarUnits};

#define kDisplayUnitsKey    @"displayUnits"
#define kSpacingDegKey      @"spacingDeg"
#define kMaxVertices        20000
#define kCircleStepDeg      5
#define kCircleSteps        (360 / kCircleStepDeg)

BOOL gridRenderWarned = NO;

@implementation LLDisplayGrid
{
    id<MTLDepthStencilState> depthStencilState;
    id<MTLDevice>       _device;
    id<MTLRenderPipelineState> _pipelineState; // render pipelines (vertex & fragment shaders from .metal
    long                numVertices[kMaxBuffersInFlight];
    float               rotationCos[kCircleSteps];
    float               rotationSin[kCircleSteps];
    id<MTLTexture>      _texture[kMaxBuffersInFlight];      // The Metal texture objectss
    id<MTLBuffer>       _vertices[kMaxBuffersInFlight];     // triple buffering grid
    id<MTLTexture>      _axisTexture[kMaxBuffersInFlight];  // texture objectss for x/y axes
    id<MTLBuffer>       _axisVertices[kMaxBuffersInFlight]; // triple buffering for x/y axes
}

// The draw function assumes than a context has already been properly set up.

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    NSError *error;
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    vector_uchar4 textureImageBytes = {0xff, 0xff, 0xff, 0xff};

    if ((self = [super init]) == nil) {
        return nil;
    }
    self.stimName = @"Grid";                                // make our keys different from other LLVisualStimuli
    [keys addObjectsFromArray:@[kDisplayUnitsKey, kSpacingDegKey]];
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;

    // Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
    // If we do this directly here, the value will be updated if there are default values.

    for (long index = 0; index < kCircleSteps; index++) {
        rotationCos[index] = cos(index * kCircleStepDeg * kRadiansPerDeg);
        rotationSin[index] = sin(index * kCircleStepDeg * kRadiansPerDeg);
    }
    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _vertices[bufferIndex] = [params.stimView.device newBufferWithLength:
                kMaxVertices * sizeof(LLVertex) options:MTLResourceStorageModeShared];
        _vertices[bufferIndex].label = [NSString stringWithFormat:
              @"Vertex LLDisplayGrid Buffer %ld", bufferIndex];
        _axisVertices[bufferIndex] = [params.stimView.device newBufferWithLength:
                kMaxVertices * sizeof(LLVertex) options:MTLResourceStorageModeShared];
        _axisVertices[bufferIndex].label = [NSString stringWithFormat:
              @"Vertex Axis LLDisplayGrid Buffer %ld", bufferIndex];
    }
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;
    textureDescriptor.width = textureDescriptor.height = kTextureImageSizePix;     // 0D texture (single pixel)

    // Set up the textures for the grid and axes
    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        _texture[bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        _axisTexture[bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                 bytesPerRow:sizeof(textureImageBytes)];
        [_axisTexture[bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                 bytesPerRow:sizeof(textureImageBytes)];
    }
    // Prepare the stencil descriptor (so we aren't clipped by previous stencils)

    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.label = [NSString stringWithFormat:@"LLDisplayGrid MTLDepthStencilState"];
    depthStencilState = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];

    // Set up a descriptor for creating a pipeline state object

    MTLRenderPipelineDescriptor *pipelineStateDescriptor = [[MTLRenderPipelineDescriptor alloc] init];
    pipelineStateDescriptor.stencilAttachmentPixelFormat = MTLPixelFormatStencil8;
    pipelineStateDescriptor.colorAttachments[0].pixelFormat = params.pixelFormat;
    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device];   // load shaders from .metal file
    id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
    id<MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertexShader"];
    pipelineStateDescriptor.vertexFunction = vertexFunction;

    // Create our render pipeline states.
    // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the grid
    error = NULL;
    pipelineStateDescriptor.label = @"LLDisplayGrid Pipeline";
    pipelineStateDescriptor.colorAttachments[0].blendingEnabled = NO;
    pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
    _pipelineState = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"LLDisplayGrid: Failed to created pipeline state, error %@", error);
    }
    return self;
}

- (void)prepareNextFrame;
{
    long gridPix;
    vector_uchar4 textureImageBytes;
    CGFloat components[4];

    if (self.spacingDeg < 1.0) {
        return;
    }
    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if (frameToPrepare < 0 || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    NSSize displaySizePix = self.owner.windowSize;
    float displayWidthDeg = displaySizePix.width / pixelsPerDeg;
    float displayHeightDeg = displaySizePix.height / pixelsPerDeg;
    NSRect displayFrameDeg = NSMakeRect(-self.viewOffsetDeg.x - displayWidthDeg / 2.0,
                                   -self.viewOffsetDeg.y - displayHeightDeg / 2.0, displayWidthDeg, displayHeightDeg);
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    [self.foreColor getComponents:components];
    textureImageBytes[0] = components[2] * 0xbf;
    textureImageBytes[1] = components[1] * 0xbf;
    textureImageBytes[2] = components[0] * 0xbf;
    textureImageBytes[3] = components[3] * 0xff;
    [_texture[numBuffersPrepared % kMaxBuffersInFlight] replaceRegion:region mipmapLevel:0
            withBytes:&textureImageBytes bytesPerRow:sizeof(textureImageBytes)];
    textureImageBytes[0] = components[2] * 0xff;
    textureImageBytes[1] = components[1] * 0xff;
    textureImageBytes[2] = components[0] * 0xff;
    textureImageBytes[3] = components[3] * 0xff;
    [_axisTexture[numBuffersPrepared % kMaxBuffersInFlight] replaceRegion:region mipmapLevel:0
            withBytes:&textureImageBytes bytesPerRow:sizeof(textureImageBytes)];
    long vIndex = 0;
    long gridSpacingPix = self.spacingDeg * pixelsPerDeg;
    if (self.displayUnits == kAziEleUnits) {
        long xMaxPix = NSMaxX(displayFrameDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        long xMinPix = NSMinX(displayFrameDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        long yMaxPix = NSMaxY(displayFrameDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        long yMinPix = NSMinY(displayFrameDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        LLVertex *vertices = _vertices[numBuffersPrepared % kMaxBuffersInFlight].contents;
        long startGridDeg = floorl(NSMinX(displayFrameDeg) / self.spacingDeg) * self.spacingDeg;
        long stopGridDeg = floorl(NSMaxX(displayFrameDeg) / self.spacingDeg) * self.spacingDeg;
        for (long gridDeg = startGridDeg; gridDeg <= stopGridDeg; gridDeg += self.spacingDeg) {
            if (gridDeg == 0) {       // if we're at the y axis, don't draw
                continue;
            } 
            long xPix = gridDeg * pixelsPerDeg + self.viewOffsetPix.x;
            vertices[vIndex].position.x = xPix;
            vertices[vIndex++].position.y = yMinPix;
            vertices[vIndex].position.x = xPix;
            vertices[vIndex++].position.y = yMaxPix;
        }
        startGridDeg = floorl(NSMinY(displayFrameDeg) / self.spacingDeg) * self.spacingDeg;
        stopGridDeg = floorl(NSMaxY(displayFrameDeg) / self.spacingDeg) * self.spacingDeg;
        for (long gridDeg = startGridDeg; gridDeg <= stopGridDeg; gridDeg += self.spacingDeg) {
            if (gridDeg == 0) {       // if we're at the y axis, don't draw
                continue;
            }
            long yPix = gridDeg * pixelsPerDeg + self.viewOffsetPix.y;
            vertices[vIndex].position.x = xMinPix;
            vertices[vIndex++].position.y = yPix;
            vertices[vIndex].position.x = xMaxPix;
            vertices[vIndex++].position.y = yPix;
        }
        numVertices[numBuffersPrepared % kMaxBuffersInFlight] = vIndex;
        // prepare the x and y axes
        vertices = _axisVertices[numBuffersPrepared % kMaxBuffersInFlight].contents;
        vIndex = 0;
        vertices[vIndex].position.x = self.viewOffsetPix.x;
        vertices[vIndex++].position.y = yMinPix;
        vertices[vIndex].position.x = self.viewOffsetPix.x;
        vertices[vIndex++].position.y = yMaxPix;
        vertices[vIndex].position.x = xMinPix;
        vertices[vIndex++].position.y = self.viewOffsetPix.y;
        vertices[vIndex].position.x = xMaxPix;
        vertices[vIndex++].position.y = self.viewOffsetPix.y;
    }
    else if (self.displayUnits == kEccPolarUnits) {
        LLVertex *vertices = _vertices[numBuffersPrepared % kMaxBuffersInFlight].contents;
        float lineLength = 2.0 * displayFrameDeg.size.width;
        for (long gridDeg = 0; gridDeg < 360; gridDeg += 30) {
            vertices[vIndex].position.x = self.viewOffsetPix.x;
            vertices[vIndex++].position.y = self.viewOffsetPix.y;
            vertices[vIndex].position.x = self.viewOffsetPix.x +
                                        lineLength * cos(gridDeg * kRadiansPerDeg) * pixelsPerDeg;
            vertices[vIndex++].position.y = self.viewOffsetPix.y +
                                        lineLength * sin(gridDeg * kRadiansPerDeg) * pixelsPerDeg;
        }
        long stopGridPix = MAX(fabs(NSMaxY(displayFrameDeg)), fabs(NSMinY(displayFrameDeg))) * pixelsPerDeg;
        stopGridPix = MAX(stopGridPix, fabs(NSMinX(displayFrameDeg) * pixelsPerDeg));
        stopGridPix = MAX(stopGridPix, fabs(NSMaxX(displayFrameDeg) * pixelsPerDeg)) * 1.5;
        stopGridPix = (long)(stopGridPix / gridSpacingPix) * gridSpacingPix;
        for (gridPix = gridSpacingPix; gridPix <= stopGridPix; gridPix += gridSpacingPix) {
            for (long index = 0; index < kCircleSteps; index++) {
                vertices[vIndex].position.x = self.viewOffsetPix.x + rotationCos[index] * gridPix;
                vertices[vIndex++].position.y = self.viewOffsetPix.y + rotationSin[index] * gridPix;
                vertices[vIndex].position.x = self.viewOffsetPix.x +rotationCos[(index + 1) % kCircleSteps] * gridPix;
                vertices[vIndex++].position.y = self.viewOffsetPix.y + rotationSin[(index + 1) % kCircleSteps] * gridPix;
            }
        }
        numVertices[numBuffersPrepared % kMaxBuffersInFlight] = vIndex;
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    [renderLock unlock];
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    [renderLock lock];                                // have to unlock to permit the disable
    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0) {
        [renderLock unlock];                                // have to unlock to permit the disable
        return response;
    }
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        lastFramePrepared = nextFrameToRender = -1;
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag(
        [renderLock unlock];                                // have to unlock to permit the disable
        return response;
    }
    if (atOffFrame || (beyondOffFrame && self.enabled)) {   // if we've reached the off frame, disable and return only
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        [renderLock unlock];                                // have to unlock to permit the disable
        return response;
    }
    if (nextFrameToRender == self.frameCounter) {
        long bufferIndex = numBuffersSent % kMaxBuffersInFlight;
        [renderEncoder setDepthStencilState:depthStencilState];
        [renderEncoder setRenderPipelineState:_pipelineState];
        [renderEncoder setVertexBuffer:_vertices[bufferIndex] offset:0 atIndex:LLVertexInputIndexVertices];
        [renderEncoder setFragmentTexture:_texture[bufferIndex] atIndex:LLTextureIndexBaseColor];
        [renderEncoder drawPrimitives:MTLPrimitiveTypeLine vertexStart:0 vertexCount:numVertices[bufferIndex]];
        [renderEncoder setVertexBuffer:_axisVertices[bufferIndex] offset:0 atIndex:LLVertexInputIndexVertices];
        [renderEncoder setFragmentTexture:_axisTexture[bufferIndex] atIndex:LLTextureIndexBaseColor];
        [renderEncoder drawPrimitives:MTLPrimitiveTypeLine vertexStart:0 vertexCount:4];
        numBuffersSent++;
        numBuffersRendered++;
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

- (void)runSettingsDialog;
{
    NSArray *theArray;

    if (dialogWindow ==  nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLDisplayGrid" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Display Grid", bindingName];
        }     }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setSpacingDeg:(float)newSpacing;
{
    _spacingDeg = newSpacing;
}

@end
