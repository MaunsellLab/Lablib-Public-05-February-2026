//
// LLFixTarget.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLFixTarget.h>
#import <Lablib/LLVisualStimController.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

typedef NS_ENUM(unsigned int, FixLayer) {kOuterLayer = 0, kInnerLayer, kFixLayers};
#define kFirstLayer (FixLayer)0

long numVertices[kLLTargetShapes] = {kNumCircleVertices, kNumQuadVertices, kNumQuadVertices, 2 * kNumQuadVertices};
BOOL fixRenderWarned = NO;

@implementation LLFixTarget
{
    id<MTLDepthStencilState> depthStencilState;
    id<MTLDevice> _device;
    id<MTLRenderPipelineState> _pipelineState; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kFixLayers][kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kLLTargetShapes][kFixLayers][kMaxBuffersInFlight]; // triple buffering for each layer of Gabor
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"%@ oRad: %.1f iRad: %.1f fore: %.2f %.2f %.2f %.2f back: %.2f %.2f %.2f %.2f",
            [super description], self.outerRadiusDeg, self.innerRadiusDeg, self.foreColor.redComponent,
            self.foreColor.greenComponent, self.foreColor.blueComponent, self.foreColor.alphaComponent,
            self.backColor.redComponent, self.backColor.greenComponent, self.backColor.blueComponent,
            self.backColor.alphaComponent];
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    NSError *error;
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    vector_uchar4 textureImageBytes = {0xff, 0xff, 0xff, 0xff};

    if ((self = [super init]) == nil) {
        return nil;
    }
    self.stimName = @"Fix";                                // make our keys different from other LLVisualStimuli
    [keys addObjectsFromArray:@[kLLInnerRadiusDegKey, kLLOuterRadiusDegKey, kLLShapeKey]];
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;

    // Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
    // If we do this directly here, the value will be updated if there are default values.

    self.shape = kLLSquare;
    self.outerRadiusDeg = 0.5;
    self.innerRadiusDeg = 0.25;
    for (long s = kLLFirstTargetShape; s < kLLTargetShapes; s++) {
        for (FixLayer layer = kFirstLayer; layer < kFixLayers; layer++) {
            for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
                _vertices[s][layer][bufferIndex] = [params.stimView.device newBufferWithLength:
                        numVertices[s] * sizeof(LLVertex) options:MTLResourceStorageModeShared];
                _vertices[s][layer][bufferIndex].label = [NSString stringWithFormat:
                      @"Vertex Buffer LLFixTarget Shape %ld Layer %u Buffer %ld", s, layer, bufferIndex];
            }
        }
    }
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;
    textureDescriptor.width = textureDescriptor.height = kTextureImageSizePix;     // 0D texture (single pixel)

    // Set up the textures for the bar
    for (FixLayer layer = kFirstLayer; layer < kFixLayers; layer++) {
        for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
            _texture[layer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
            [_texture[layer][bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                     bytesPerRow:sizeof(textureImageBytes)];
        }
    }
    // Prepare the stencil descriptor (so we aren't clipped by previous stencils

    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.label = [NSString stringWithFormat:@"LLFixTarget MTLDepthStencilState"];
    depthStencilState = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];

    // Set up a descriptor for creating a pipeline state object

    MTLRenderPipelineDescriptor *pipelineStateDescriptor = [[MTLRenderPipelineDescriptor alloc] init];
    pipelineStateDescriptor.stencilAttachmentPixelFormat = MTLPixelFormatStencil8;
    pipelineStateDescriptor.colorAttachments[0].pixelFormat = params.pixelFormat;
    pipelineStateDescriptor.colorAttachments[0].rgbBlendOperation = MTLBlendOperationAdd;
    pipelineStateDescriptor.colorAttachments[0].alphaBlendOperation = MTLBlendOperationAdd;
    pipelineStateDescriptor.colorAttachments[0].sourceRGBBlendFactor = MTLBlendFactorSourceAlpha;
    pipelineStateDescriptor.colorAttachments[0].sourceAlphaBlendFactor = MTLBlendFactorSourceAlpha;
    pipelineStateDescriptor.colorAttachments[0].destinationRGBBlendFactor = MTLBlendFactorOneMinusSourceAlpha;
    pipelineStateDescriptor.colorAttachments[0].destinationAlphaBlendFactor = MTLBlendFactorOneMinusSourceAlpha;

    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device];    // load shaders from .metal file
    id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
    id<MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertexShader"];
    pipelineStateDescriptor.vertexFunction = vertexFunction;

    // Create our render pipeline states.
    // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the Gabor

    error = NULL;
    pipelineStateDescriptor.label = @"LLFixTarget Pipeline";
    pipelineStateDescriptor.colorAttachments[0].blendingEnabled = YES;
    pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
    _pipelineState = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
    if (!_pipelineState) {
        NSLog(@"LLFixTarget: Failed to created pipeline state, error %@", error);
    }
    return self;
}

- (void)prepareNextFrame;
{
    LLVertex *vertices;
    float radiusPix, lengthPix, widthPix;
    simd_float3 rotatedVector;
    simd_float3x3 rotationMaxtrix;
    vector_uchar4 textureImageBytes[kFixLayers];
    NSColor *layerColors[kFixLayers] = {self.foreColor, self.backColor};
    float set0[3] = {1.0, -1.0, -1.0};
    float set1[3] = {-1.0, -1.0, 1.0};
    float set2[3] = {1.0, -1.0, 1.0};
    simd_float3 positionVector = {0.0, 0.0, 1.0};
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    float azimuthPix = self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x;
    float elevationPix = self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
    CGFloat components[4];

    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if ((frameToPrepare < 0) || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    if (!atOrAfterOffFrame) {
        for (long layer = 0; layer < kFixLayers; layer++) {
            [layerColors[layer] getComponents:components];
            textureImageBytes[layer][0] = components[2] * 0xff;
            textureImageBytes[layer][1] = components[1] * 0xff;
            textureImageBytes[layer][2] = components[0] * 0xff;
            textureImageBytes[layer][3] = components[3] * 0xff;
        }
    }
    for (FixLayer layer = kFirstLayer; layer < kFixLayers; layer++) {
        [_texture[layer][numBuffersPrepared % kMaxBuffersInFlight] replaceRegion:region mipmapLevel:0
                withBytes:&textureImageBytes[layer] bytesPerRow:sizeof(textureImageBytes)];
        vertices = _vertices[self.shape][layer][numBuffersPrepared % kMaxBuffersInFlight].contents;
        radiusPix = (layer == kOuterLayer) ? self.outerRadiusDeg * pixelsPerDeg : self.innerRadiusDeg * pixelsPerDeg;
        switch (self.shape) {
            case kLLDiamond:
            case kLLSquare:
            default:
                rotationMaxtrix = (self.shape == kLLSquare) ?
                        [self makeRotationMatrix:0.0 xOffsetDeg:self.azimuthDeg yOffsetDeg:self.elevationDeg] :
                        [self makeRotationMatrix:45.0 xOffsetDeg:self.azimuthDeg yOffsetDeg:self.elevationDeg];
                for (long index = 0; index < 3; index++) {
                    positionVector.x = radiusPix * set0[index];
                    positionVector.y = radiusPix * set1[index];
                    rotatedVector = matrix_multiply(rotationMaxtrix, positionVector);     // order of arguments matters
                    vertices[index].position.x = rotatedVector.x;
                    vertices[index].position.y = rotatedVector.y;
                    vertices[index].textureCoordinate.x = 0.0;
                    vertices[index].textureCoordinate.y = 0.0;
                    positionVector.x = radiusPix * set2[index];
                    positionVector.y = radiusPix * -set0[index];
                    rotatedVector = matrix_multiply(rotationMaxtrix, positionVector);
                    vertices[index + 3].position.x = rotatedVector.x;
                    vertices[index + 3].position.y = rotatedVector.y;
                    vertices[index + 3].textureCoordinate.x = 0.0;
                    vertices[index + 3].textureCoordinate.y = 0.0;
                }
                break;
            case kLLCircle:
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
                break;
            case kLLCross:
                lengthPix = radiusPix;
                widthPix = lengthPix / 3;
                for (long index = 0; index < 3; index++) {
                    vertices[index].position.x = widthPix * set0[index] + azimuthPix;
                    vertices[index].position.y = lengthPix * set1[index] + elevationPix;
                    vertices[index].textureCoordinate.x = 0.0;
                    vertices[index].textureCoordinate.y = 0.0;
                    vertices[index + 3].position.x = widthPix * set2[index] + azimuthPix;
                    vertices[index + 3].position.y = lengthPix * -set0[index] + elevationPix;
                    vertices[index + 3].textureCoordinate.x = 0.0;
                    vertices[index + 3].textureCoordinate.y = 0.0;
                    vertices[index + 6].position.x = lengthPix * set0[index] + azimuthPix;
                    vertices[index + 6].position.y = widthPix * set1[index] + elevationPix;
                    vertices[index + 6].textureCoordinate.x = 0.0;
                    vertices[index + 6].textureCoordinate.y = 0.0;
                    vertices[index + 9].position.x = lengthPix * set2[index] + azimuthPix;
                    vertices[index + 9].position.y = widthPix * -set0[index] + elevationPix;
                    vertices[index + 9].textureCoordinate.x = 0.0;
                    vertices[index + 9].textureCoordinate.y = 0.0;
                }
                break;
        }
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    if (self.verbose > 2 && self.frameCounter < self.onFrame + 3) {
        NSLog(@"%@ %@ (%p) prepareNextFrame: onFrame %ld, prepared frame %ld, numBuffersPrepared %ld buffer %ld",
              bindingName, self.stimName, self, self.onFrame,
              lastFramePrepared, numBuffersPrepared, numBuffersPrepared % kMaxBuffersInFlight);
    }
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
        [renderEncoder setDepthStencilState:depthStencilState];
        [renderEncoder setRenderPipelineState:_pipelineState];
        for (FixLayer layer = kFirstLayer; layer < kFixLayers; layer++) {
            [renderEncoder setVertexBuffer:_vertices[self.shape][layer][numBuffersSent % kMaxBuffersInFlight]
                                    offset:0 atIndex:LLVertexInputIndexVertices];
            [renderEncoder setFragmentTexture:_texture[layer][numBuffersSent % kMaxBuffersInFlight] atIndex:LLTextureIndexBaseColor];
            [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:numVertices[self.shape]];
        }
        numBuffersRendered++;
        numBuffersSent++;
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
    }
    self.frameCounter++;
    [renderLock unlock];
    return response;
}

- (void)runSettingsDialog;
{
    NSArray *theArray;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLFixTarget" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Fix Target", bindingName];
        }
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)viewOriginChanged:(NSNotification *)notification;
{
    [super viewOriginChanged:notification];
    if (self.verbose > 2) {
        NSLog(@"LLFixTarget (%@) viewOriginChanges to %.1f° %.1f°", self.stimName, self.viewOffsetDeg.x, self.viewOffsetDeg.y);
    }
}

@end
