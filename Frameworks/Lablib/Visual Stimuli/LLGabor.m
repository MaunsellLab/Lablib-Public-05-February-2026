//
// LLGabor.m
//
// Copyright 2003-2026. All rights reserved.
//
// Gabor rendering:
// 1. One-dimension cycles (sine, triangle, & square), a 2-D Gaussian, and a 2-D circular aperture are
//        computed (make* methods) in [LLGabor init].
// 2. The 1-D cycle (sine, triangle or square) is mapped along RGB color space 
//        [LLGabor updateCycleTexture]
// 3. This cycle is applied to 2-D space using spatial phase, frequency and position 
//        [LLGabor drawTextures]
// 4. The Gaussian envelope is applied according to the desired sigma 
//        and position [LLGabor drawTextures].
// 5. The circular aperture is applied according to the desired radius 
//        and position ([LLGabor drawTextures] or [LLGabor drawCircle]).
// Temporal updating can be done by the setFrame method. Three types of updating
// are available: counterphase, drift, and random. Updating can be applied to any
// circular parameter: spatial phase, direction, and kdl angles. Note that the order
// of messages to Gabor can be critical. For example, if you want to suddenly change
// the contrast of a Gabor that has been setup for counter-phasing (which affects
// contrast) that the setContrast message must follow the setFrame message.
// Also note that setFrame need not be called at all: all temporal changes can be
// accomplished by manually setting parameters. Note that setFrame takes an object so
// as to ease the simultaneous updating of an array of Gabors.

// GMG 05/05
// Modified so that list of active gabor variables is stored within a Gabor data structure (gabor).
// Moved numTextureUnits out of Gabor object and made a class variable.
// Made statics globals so that subclasses (LLNoise) can use
// Cleaned up drawTexturesGL and drawCircleGL code (vertex loops)
// Contrast now goes from -1 to 1 to allow straight-forward counter-phasing
// makeDisplayLists now also sets baseGabor

#import <Lablib/LLGabor.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMultiplierTransformer.h>

#define kBytesPerRow                (4 * kTextureImageSizePix)
#define kGaussianSigmaLimit         3                          // end of gaussian texture
#define kRadiusLimitSigma           3.0                        // maximum radius relative to sigma

typedef struct {
    float contrast;
    LLSpatialModulation spatialMod;
    float kdlThetaDeg;
    float kdlPhiDeg;
} LastTexture;

typedef NS_ENUM(unsigned int, GaborLayer) {kRadiusLayer = 0, kCycleLayer, kGaussianLayer, kClearStencilLayer};
#define kFirstLayer     (GaborLayer)0
#define kGaborLayers    ((GaborLayer)kClearStencilLayer + 1)

NSString *gaborLayerNames[] = {@"Radius", @"Cycle", @"Gaussian", @"(not used)"};
BOOL gaborRenderWarned = NO;


@implementation LLGabor
{
    vector_uchar4 cycleImage[kTextureImageSizePix];              // Image backing the cycle texture
    id<MTLDepthStencilState> depthStencilState[kGaborLayers];
    vector_uchar4 gaussianImage[kTextureImageSizePix][kTextureImageSizePix];    // image backing the gaussian texture
    LastTexture lastTexture[kMaxBuffersInFlight];
    id<MTLRenderPipelineState> _pipelineState[kGaborLayers]; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kGaborLayers][kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kGaborLayers][kMaxBuffersInFlight]; // triple buffering for each layer of Gabor
}

- (void)abortChange;
{
    [renderLock lock];
    [self directSetGaborData:restoreGabor];                 // restore old settings
    changeFrame = -1;                                       // disable any change
    restoreFrame = 0;                                       // wrap up on next frame
    [renderLock unlock];
}

- (void)endDisplay;
{
    if (needsRestore) {
        [self directSetGaborData:self.baseGabor];           // we have to restire ourselves on sequence aborts
        if (self.verbose > 2) {
            NSLog(@"LLGabor:endDisplay: restored dir as %.0f", self.directionDeg);
        }
        needsRestore = NO;
    }
}

- (void)directSetGaborData:(Gabor)g;
{
    _azimuthDeg = g.azimuthDeg;                             // Center of gabor
    _contrast = g.contrast;                                 // Contrast [0:g.1]
    _directionDeg = g.directionDeg;                         // Direction
    _elevationDeg = g.elevationDeg;                         // Center of gabor
    _kdlThetaDeg = g.kdlThetaDeg;                           // kdl space (deg)
    _kdlPhiDeg = g.kdlPhiDeg;                               // kdl space (deg)
    _radiusDeg = g.radiusDeg;                               // Radius of drawing
    _sigmaDeg = g.sigmaDeg;                                 // Gabor standard deviation
    _spatialFreqCPD = g.spatialFreqCPD;                     // Spatial frequency
    _spatialModulation = g.spatialModulation;               // Spatial Modulation = SINE, SQUARE, TRIANGLE
    _spatialPhaseDeg = g.spatialPhaseDeg;                   // Spatial Phase
    _temporalFreqHz = g.temporalFreqHz;                     // Temporal frequency
    _temporalModulationParam = g.temporalModulationParam;   // Parameter modulated in time
    _temporalModulation = g.temporalModulation;             // Temporal Modulation = COUNTERPHASE, DRIFTING
    _temporalPhaseDeg = g.temporalPhaseDeg;                 // Temporal Phase
}

// Do setFrame without being key-value compliant. Changes will not be reflected by observers (defaults, dialog, etc).
// Runs much faster than setFrame because no observers are notified of changes to the gabor values.
- (void)directSetFrame:(NSNumber *)frameNumber;
{
    [self directSetFrameParameters:kGaborParam frameNumber:frameNumber];
}

- (NSString *)description;
{
    return[NSString stringWithFormat:@"LLGabor (0x%p): azi: %.1f, ele: %.1f , on: %ld, off: %ld\
\tDir = %.1f Cont = %.2f\tRad = %.1f, Sig = %.1f, SF = %.1f\tKdl = %.1f, %.1fTF %.1f",
           self, self.azimuthDeg, self.elevationDeg, self.onFrame, self.offFrame, self.directionDeg,
           self.contrast, self.radiusDeg, self.sigmaDeg, self.spatialFreqCPD, self.kdlThetaDeg, self.kdlPhiDeg,
           self.temporalFreqHz];
}

- (Gabor *)gaborData;
{
    [self loadGabor:&gabor];
    return &gabor;
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    LLMultiplierTransformer *transformPC;
    NSError *error;
    MTLRegion region = {{ 0, 0, 0 }, {1, 1, 1}};
    vector_uchar4 radiusImageBytes = {0xff, 0xff, 0xff, 0xff};

    if ((self = [super init]) == nil) {
        return nil;
    }
    self.stimName = @"Gabor";                    // make our keys different from other LLVisualStimuli
    [keys addObjectsFromArray:@[kLLAchromaticKey, kLLContrastKey,
                                kLLSpatialFreqCPDKey, kLLSigmaDegKey, kLLSpatialModulationKey,
                                kLLSpatialPhaseDegKey, kLLTemporalFreqHzKey, kLLTemporalModulationKey,
                                kLLTemporalModulationParamKey, kLLTemporalPhaseDegKey]];
    if (![NSValueTransformer valueTransformerForName:@"MultiplierTransformer"]) {
        transformPC = [[LLMultiplierTransformer alloc] init];
        transformPC.multiplier = 100.0;
        [NSValueTransformer setValueTransformer:transformPC forName:@"MultiplierTransformer"];
    }
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;

// Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
// If we do this directly here, the value will be updated if there are default values.

    changeFrame = restoreFrame = -1;

    self.achromatic = YES;
    self.contrast = 1.0;                                    // default gabor parameters
    self.directionDeg = 0;
    self.spatialPhaseDeg = 0;
    self.temporalPhaseDeg = 0;
    self.spatialFreqCPD = 2.5;
    self.temporalFreqHz = 0;
    self.sigmaDeg = 2.0;
    self.radiusDeg = 2.0;
    self.spatialModulation = kSineModulation;
    self.temporalModulation = kDrifting;
    self.temporalModulationParam = kSPhase;
    self.kdlThetaDeg = 90.0;
    self.kdlPhiDeg = 0.0;
    radiusLimitSigma = kRadiusLimitSigma;
    [self directSetFrameParameters:kGaborParam frameNumber:0];

    // Create the vertex buffers.  The buffers needed for setting and clearing the stencil layer are identical.
    // We save some time and memory by using the same buffer for both

    for (long layerIndex = kFirstLayer; layerIndex < kGaborLayers; layerIndex++) {
        NSUInteger numVertices = (layerIndex == kRadiusLayer) ? kNumCircleVertices : kNumQuadVertices;
        for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
            if (layerIndex == kClearStencilLayer) {
                _vertices[layerIndex][bufferIndex] = _vertices[kRadiusLayer][bufferIndex];
            }
            else {
                _vertices[layerIndex][bufferIndex] = [params.stimView.device
                    newBufferWithLength:numVertices * sizeof(LLVertex) options:MTLResourceStorageModeShared];
                _vertices[layerIndex][bufferIndex].label = [NSString stringWithFormat:@"Vertex Buffer %@ %lu",
                                            gaborLayerNames[layerIndex], (unsigned long)bufferIndex];
                // texture changes we must respond to
                lastTexture[bufferIndex].contrast = -1;
                lastTexture[bufferIndex].spatialMod = -1;
                lastTexture[bufferIndex].kdlThetaDeg = -1;
                lastTexture[bufferIndex].kdlPhiDeg = -1;
            }
       }
    }
    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;

    // Set up the textures for the cycle function (1D cycle), the radius stencil and Gaussian mask
    [self makeGaussianImage];
    [self makeRadiusImage];
    for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        textureDescriptor.width = region.size.width = kOnePixelTextureImageSizePix;           // radius and clear (0D)
        textureDescriptor.height = region.size.height = kOnePixelTextureImageSizePix;
        _texture[kRadiusLayer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[kRadiusLayer][bufferIndex] replaceRegion:region mipmapLevel:0
                                                 withBytes:&radiusImageBytes bytesPerRow:sizeof(radiusImageBytes)];
        _texture[kClearStencilLayer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[kClearStencilLayer][bufferIndex] replaceRegion:region mipmapLevel:0
                                                 withBytes:&radiusImageBytes bytesPerRow:sizeof(radiusImageBytes)];

        textureDescriptor.width = region.size.width = kTextureImageSizePix;                 // cycle (1D)
        _texture[kCycleLayer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [self updateCycleTexture:bufferIndex];

        textureDescriptor.height = region.size.height = kTextureImageSizePix;               // Gaussian (2D)
        _texture[kGaussianLayer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[kGaussianLayer][bufferIndex] replaceRegion:region mipmapLevel:0
                                                   withBytes:&gaussianImage bytesPerRow:kBytesPerRow];
   }

    // Set up the stencil descriptors
    MTLStencilDescriptor *stencilDesc = [[MTLStencilDescriptor alloc] init];
    stencilDesc.readMask = 0xff;                                    // 0xff unchanged, 0x00 to blank
    stencilDesc.writeMask = 0xff;                                   // create stencil during radius draw
    MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
    dsDesc.depthWriteEnabled = NO;                                  // no depth testing

    // For the depthStencilStates, we need one per Gabor layer.  This is unlike the cycle and Gaussian textures
    // where we need one for each buffer value

    for (long layerIndex = kFirstLayer; layerIndex < kGaborLayers; layerIndex++) {
        switch (layerIndex) {
            case kRadiusLayer:
                stencilDesc.stencilCompareFunction = MTLCompareFunctionNever;       // no drawing to screen
                stencilDesc.stencilFailureOperation = MTLStencilOperationReplace;   // replace hit stencil bits
                stencilDesc.depthFailureOperation = MTLStencilOperationReplace;
                break;
            case kCycleLayer:
            case kGaussianLayer:
                stencilDesc.stencilCompareFunction = MTLCompareFunctionEqual;
                stencilDesc.stencilFailureOperation = MTLStencilOperationKeep;
                stencilDesc.depthFailureOperation = stencilDesc.depthStencilPassOperation = MTLStencilOperationKeep;
                break;
            case kClearStencilLayer:
                stencilDesc.stencilCompareFunction = MTLCompareFunctionNever;       // no drawing to screen
                stencilDesc.stencilFailureOperation = MTLStencilOperationZero;      // zero the hit stencil bit
                stencilDesc.depthFailureOperation = MTLStencilOperationReplace;
                break;
        }
        dsDesc.frontFaceStencil = stencilDesc;                          // we're all front face (clockwise winding)
        dsDesc.backFaceStencil = nil;
        dsDesc.label = [NSString stringWithFormat:@"LLGabor MTLDepthStencilState %@", gaborLayerNames[layerIndex]];
        depthStencilState[layerIndex] = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];
    }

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

    // Load the vertex and fragment functions from the library
    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device]; // shaders from .metal
    id<MTLFunction> repeatFragmentFunction = [defaultLibrary newFunctionWithName:@"repeatFragmentShader"];
    id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
    id<MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertexShader"];
    pipelineStateDescriptor.vertexFunction = vertexFunction;

    // Create our render pipeline states.
    // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the Gabor

    for (long layerIndex = kFirstLayer; layerIndex < kGaborLayers; layerIndex++) {
        error = NULL;
        pipelineStateDescriptor.label = [NSString stringWithFormat:@"Pipeline for %@", gaborLayerNames[layerIndex]];
        pipelineStateDescriptor.colorAttachments[0].blendingEnabled = (layerIndex != kRadiusLayer);
        pipelineStateDescriptor.fragmentFunction =
                                    (layerIndex == kCycleLayer) ? repeatFragmentFunction : clampfragmentFunction;
        _pipelineState[layerIndex] = [params.stimView.device
                                      newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
        if (!_pipelineState[layerIndex]) {
            NSLog(@"Failed to created pipeline state, error %@", error);
        }
    }
    return self;
}

// Load a gabor structure with the current settings
- (void)loadGabor:(Gabor *)pGabor;
{
    pGabor->azimuthDeg = self.azimuthDeg;                       // Center of gabor
    pGabor->contrast = self.contrast;                           // Contrast [0:pGabor->1]
    pGabor->directionDeg = self.directionDeg;                   // Direction
    pGabor->elevationDeg = self.elevationDeg;                   // Center of gabor
    pGabor->kdlThetaDeg = self.kdlThetaDeg;                     // kdl space (deg)
    pGabor->kdlPhiDeg = self.kdlPhiDeg;                         // kdl space (deg)
    pGabor->radiusDeg = self.radiusDeg;                         // Radius of drawing
    pGabor->sigmaDeg = self.sigmaDeg;                           // Gabor standard deviation
    pGabor->spatialFreqCPD = self.spatialFreqCPD;               // Spatial frequency
    pGabor->spatialModulation = self.spatialModulation;         // Spatial Modulation:pGabor-> SINE, SQUARE, TRIANGLE
    pGabor->spatialPhaseDeg = self.spatialPhaseDeg;             // Spatial Phase
    pGabor->temporalFreqHz = self.temporalFreqHz;               // Temporal frequency
    pGabor->temporalModulationParam = self.temporalModulationParam; // Parameter modulated in time
    pGabor->temporalModulation = self.temporalModulation;       // Temporal Modulation:RANDOM. COUNTERPHASE, DRIFTING
    pGabor->temporalPhaseDeg = self.temporalPhaseDeg;           // Temporal Phase
}

// Make the image for the Gaussian texture
- (void)makeGaussianImage;
{
    long halfWidthPix = kTextureImageSizePix / 2;
    float sigmaPix = halfWidthPix / kGaussianSigmaLimit;
    float term2 = -2.0 * sigmaPix * sigmaPix;                   // denominator of exponent
    for (long x = 0; x < halfWidthPix; x++) {
        for (long xside = -1; xside < 2; xside += 2) {          // load left and right halves
            long xc = halfWidthPix + x * xside;
            for (long y = 0; y < halfWidthPix; y++) {
                float g = exp((x * x + y * y) / term2);
                for (long yside = -1; yside < 2; yside += 2) {  // load top and bottom halves
                    gaussianImage[xc][halfWidthPix + y * yside][0] = 0x80;
                    gaussianImage[xc][halfWidthPix + y * yside][1] = 0x80;
                    gaussianImage[xc][halfWidthPix + y * yside][2] = 0x80;
                    gaussianImage[xc][halfWidthPix + y * yside][3] = 255 * (1.0 - g);
                }
            }
        }
    }

    // Make sure that the edges all have alpha == 0 so that the gaussian image edge clamps correctly

    for (long x = 0; x < kTextureImageSizePix; x++) {
        gaussianImage[0][x][0] = gaussianImage[0][x][1] = gaussianImage[0][x][2] = 0x80;
        gaussianImage[0][x][3] = 0xff;
        gaussianImage[kTextureImageSizePix - 1][x][0] = gaussianImage[0][x][1] = gaussianImage[0][x][2] = 0x80;
        gaussianImage[kTextureImageSizePix - 1][x][3] = 0xff;
        gaussianImage[x][0][0] = gaussianImage[x][0][1] = gaussianImage[x][0][2] = 0x80;
        gaussianImage[x][0][3] = 0xff;
        gaussianImage[x][kTextureImageSizePix - 1][0] = gaussianImage[x][0][1] = gaussianImage[x][0][2] = 0x80;
        gaussianImage[x][kTextureImageSizePix - 1][3] = 0xff;
    }
}

- (LLVisualStimResponse)makeStimResponse;
{
    LLVisualStimResponse response = [super makeStimResponse];
    if (changeFrame >= 0) {
        if (self.frameCounter == changeFrame - 2) {
            response.stimulus = self;
            response.state |= kStimChangeMinusTwo;
            if (self.verbose > 0) {
                NSLog(@"%@ %@ (%p): makeStimResponse changeMinusTwo at %ld", bindingName, self.stimName, self, self.frameCounter);
            }
        }
        else if (self.frameCounter == changeFrame - 1) {
            response.stimulus = self;
            response.state |= kStimChangeMinusOne;
            if (self.verbose > 0) {
                NSLog(@"%@ %@ (%p): makeStimResponse changeMinusOne at %ld", bindingName, self.stimName, self, self.frameCounter);
            }
        }
        else if (self.frameCounter == changeFrame) {
            response.stimulus = self;
            response.state |= kStimChangeStart;
            if (self.verbose > 0) {
                NSLog(@"%@ %@ (%p): makeStimResponse changeStart at %ld", bindingName, self.stimName, self, self.frameCounter);
            }
            changeFrame = -1;
        }
    }
    if (restoreFrame >= 0 && self.frameCounter >= restoreFrame) {
        response.stimulus = self;
        response.state |= kStimChangeEnd;
        if (self.verbose > 0) {
            NSLog(@"%@ %@ (%p): makeStimResponse changeEnd at %ld", bindingName, self.stimName, self, self.frameCounter);
        }
        restoreFrame = changeFrame = -1;        // reset changeFrame in case it's an abort
   }
    return response;
}

// Prepare to display a Gabor in the next drawable frame
- (void)prepareNextFrame;
{
    long stimFrameCount;
    LLVertex *gVertices, *rVertices, *sVertices;

    [renderLock lock];
    if (kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if (frameToPrepare < 0) {
        if (needsRestore) {
            [self directSetGaborData:self.baseGabor];           // we have to restore ourselves on sequence aborts
            needsRestore = NO;
        }
        [renderLock unlock];
       return;
    }
    if (changeFrame >= 0 && frameToPrepare == changeFrame) {
        [self loadGabor:&restoreGabor];                                 // save the current settings
        [self directSetGaborData:changeGabor];
    }
    if (restoreFrame >= 0 && frameToPrepare == restoreFrame) {
        [self directSetGaborData:restoreGabor];
    }
    long bufferIndex = numBuffersPrepared % kMaxBuffersInFlight;             // index of buffer to load
    if (self.verbose > 2) {
        NSLog(@"%@ %@ (%p) prepareNextFrame: start prep (buffer %ld)", bindingName, self.stimName, self, bufferIndex);
    }
    float set0[3] = {-1.0, -1.0, 1.0};                                  // offsets for quad vertices
    float set1[3] = {-1.0, 1.0, 1.0};
    float set2[3] = {-1.0, 1.0, -1.0};
    [self directSetFrame:[NSNumber numberWithLong:stimFrameCount]];     // set up gabor for drawing
    [self updateCycleTexture:bufferIndex];                              // set up cycle texture for rendering
    float limitedRadiusDeg = MIN(self.radiusDeg, radiusLimitSigma * self.sigmaDeg);   // radius in degrees

    if (self.verbose > 1) {
        NSLog(@"%@ %@ (%p): prepareNextFrame frame %ld sigma %.1f radius %.1f limitedRadius %.2f",
              bindingName, self.stimName, self, stimFrameCount, self.sigmaDeg, self.radiusDeg, limitedRadiusDeg);
    }
    float radiusPeriods = limitedRadiusDeg * self.spatialFreqCPD;             // number of periods in radius
    float directionRad = self.currentDirectionDeg * kRadiansPerDeg;
    float sinRadius = radiusPeriods * sin(directionRad);
    float cosRadius = radiusPeriods * cos(directionRad);
    float phaseOffset = self.currentSpatialPhaseDeg / 360.0;                  // normalized phase offset
    float cornerGaussianCoord = limitedRadiusDeg / self.sigmaDeg / kGaussianSigmaLimit;
    sVertices = _vertices[kCycleLayer][bufferIndex].contents;           // pointers to current cycle, gaussian buffers
    gVertices = _vertices[kGaussianLayer][bufferIndex].contents;
    for (long index = 0; index < 3; index++) {                          // two triangles for complete cycle, gaussian
        sVertices[index].position.x = gVertices[index].position.x =
                        (self.azimuthDeg + set0[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        sVertices[index].position.y = gVertices[index].position.y =
                        (self.elevationDeg + set1[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        sVertices[index + 3].position.x = gVertices[index + 3].position.x =
                        (self.azimuthDeg + set1[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        sVertices[index + 3].position.y = gVertices[index + 3].position.y =
                        (self.elevationDeg + set2[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        sVertices[index].textureCoordinate.x = phaseOffset + set0[index] * cosRadius + set1[index] * sinRadius;
        sVertices[index].textureCoordinate.y = 0.0;
        sVertices[index + 3].textureCoordinate.x = phaseOffset + set1[index] * cosRadius + set2[index] * sinRadius;
        sVertices[index + 3].textureCoordinate.y = 0.0;
        gVertices[index].textureCoordinate.x = 0.5 + ((index < 2) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index].textureCoordinate.y = 0.5 + ((index < 1) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index + 3].textureCoordinate.x = 0.5 + ((index < 1) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index + 3].textureCoordinate.y = 0.5 + ((index == 1) ? cornerGaussianCoord : -cornerGaussianCoord);
    }
    // Set up vertices used for both the radius circle and clear stencil circle
    rVertices = _vertices[kRadiusLayer][bufferIndex].contents;
    for (long element = 0; element < kNumCircleFanElements; element++) {
        rVertices[element * 3].position.x = self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x; // Gabor center
        rVertices[element * 3].position.y = self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
        rVertices[element * 3].textureCoordinate.x = 0.0;
        rVertices[element * 3].textureCoordinate.y = 0.0;
        for (long offset = 1; offset < 3; offset++) {                           // vertices on radius
            float radians = (element + 2 - offset) * k2PI / kNumCircleFanElements;
            rVertices[element * 3 + offset].position.x =
                    (self.azimuthDeg + limitedRadiusDeg * cos(radians)) * pixelsPerDeg + self.viewOffsetPix.x;
            rVertices[element * 3 + offset].position.y =
                    (self.elevationDeg + limitedRadiusDeg * sin(radians)) * pixelsPerDeg + + self.viewOffsetPix.y;
            rVertices[element * 3 + offset].textureCoordinate.x = 0.0;
            rVertices[element * 3 + offset].textureCoordinate.y = 0.0;
        }
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    if (self.verbose > 2) {
        NSLog(@"%@ %@ (%p) prepareNextFrame: prepared frame %ld (buffer %ld; total %ld) dir: %.0f", bindingName,
              self.stimName, self, lastFramePrepared, bufferIndex, numBuffersPrepared, self.currentDirectionDeg);
    }
    [renderLock unlock];
}

- (void)renderingCompleted;
{
    [renderLock lock];
    if (numBuffersSent > numBuffersRendered) {
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p) renderingCompleted: rendered frame %ld (buffer %ld, total %ld)",
                  bindingName, self.stimName, self, self.frameCounter, numBuffersRendered % kMaxBuffersInFlight,
                  numBuffersRendered + 1);
            if (self.verbose > 3) {
                NSLog(@"%@", [self description]);
            }
        }
        numBuffersRendered++;
    }
    [renderLock unlock];
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    [renderLock lock];                                      // must not render during a disable
    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0 || response.state & kStimSequenceDone) {
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag
        [renderLock unlock];                                // have to unlock to permit the disable
        return response;
    }
    if (nextFrameToRender == self.frameCounter) {
        long bufferIndex = numBuffersSent % kMaxBuffersInFlight;
        if (self.verbose >= 3) {
            NSLog(@"%@ about to render frame %ld (buffer %ld)", [self description], nextFrameToRender, bufferIndex);
        }
        for (long layerIndex = kFirstLayer; layerIndex < kGaborLayers; layerIndex++) {
            long numVertices[kGaborLayers] = {kNumCircleVertices, kNumQuadVertices, kNumQuadVertices, kNumCircleVertices};
            [renderEncoder setStencilReferenceValue:0xff];
            [renderEncoder setDepthStencilState:depthStencilState[layerIndex]];
            [renderEncoder setRenderPipelineState:_pipelineState[layerIndex]];
            [renderEncoder setVertexBuffer:_vertices[layerIndex][bufferIndex] offset:0
                                                                            atIndex:LLVertexInputIndexVertices];
            [renderEncoder setFragmentTexture:_texture[layerIndex][bufferIndex] atIndex:LLTextureIndexBaseColor];
            [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:numVertices[layerIndex]];
        }
        numBuffersSent++;
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

- (void)restore;
{
    [self setGaborData:self.baseGabor];
}

- (void)runSettingsDialog;
{
    NSArray *theArray;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLGabor" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Gabor", bindingName];
        }
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setGaborData:(Gabor)g;
{
    if (self.verbose > 2) {
        NSLog(@"LLGabor:setGaborData restoring LLGabor dir to %.0f", g.directionDeg);
    }
    [self setAzimuthDeg:g.azimuthDeg];                              // Center of gabor
    [self setContrast:g.contrast];                                  // Contrast [0:g.1]
    [self setDirectionDeg:g.directionDeg];                          // Direction
    [self setElevationDeg:g.elevationDeg];                          // Center of gabor
    [self setKdlThetaDeg:g.kdlThetaDeg];                            // kdl space (deg)
    [self setKdlPhiDeg:g.kdlPhiDeg];                                // kdl space (deg)
    [self setRadiusDeg:g.radiusDeg];                                // Radius of drawing
    [self setSigmaDeg:g.sigmaDeg];                                  // Gabor standard deviation
    [self setSpatialFreqCPD:g.spatialFreqCPD];                      // Spatial frequency
    [self setSpatialModulation:g.spatialModulation];                // Spatial Modulation:g. SINE, SQUARE, TRIANGLE
    [self setSpatialPhaseDeg:g.spatialPhaseDeg];                    // Spatial Phase
    [self setTemporalFreqHz:g.temporalFreqHz];                      // Temporal frequency
    [self setTemporalModulationParam:g.temporalModulationParam];    // Parameter modulated in time
    [self setTemporalModulation:g.temporalModulation];              // Temporal Modulation:g. COUNTERPHASE, DRIFTING
    [self setTemporalPhaseDeg:g.temporalPhaseDeg];                  // Temporal Phase
}

// Advance the phase of the currently active temporal modulation type (called by setFrame)

- (void)setPhaseDeg:(float)newPhaseDeg;
{
    newPhaseDeg -= floor(newPhaseDeg / 360.0) * 360.0;                    // limit to first cycle
    switch (self.temporalModulationParam) {
        case kDirection:
            [self setDirectionDeg:newPhaseDeg];
            break;
        case kKdlTheta:
            [self setKdlThetaDeg:newPhaseDeg];
            break;
        case kKdlPhi:
            [self setKdlPhiDeg:newPhaseDeg];
            break;
        case kSPhase:
        default:
            [self setSpatialPhaseDeg:newPhaseDeg];
            break;
    }
}

- (void)setRadiusLimitSigma:(float)newLimit;
{
    radiusLimitSigma = newLimit;
    [self makeGaussianImage];
    if (self.verbose > 1) {
        NSLog(@"%@ %@ (%p): setRadiusLimitSigma sigma %.1f radius %.1f", bindingName, self.stimName, self, self.sigmaDeg, self.radiusDeg);
    }
}

- (void)setStimSequence:(NSMutableArray *)theParams;
{
    [self loadGabor:&_baseGabor];               // load baseGabor with current Gabor values
    if (self.verbose > 2) {
        NSLog(@"setStimSequence: store dir as %.0f", self.directionDeg);
    }
    needsRestore = YES;
    [super setStimSequence:theParams];
}

// Save the current settings of the LLGabor so we can restore them after a dynamic presentation.

- (void)store;
{
    [self loadGabor:&_baseGabor];               // load baseGabor with current Gabor values
    if (self.verbose > 2) {
        NSLog(@"LLGabor:store dir as %.0f", self.directionDeg);
    }
}

// Synch with a zero crossing in a counterphasing gabor.  You are allowed to use this with non-counterphasing
// gabors, but the change will occur on the onFrame.  If you want the messages for kStimChangeMinusOne or
// kStimChangeMinusTwo (for triggering the lab IO), you should make sure your onFrame is >= 2 for non-counterphasing
// stimuli.

- (void)syncZeroCrossing:(Gabor *)pData durationFrames:(long)durFrames;
{
    [renderLock lock];
    if (lastFramePrepared < 0) {
        changeFrame = self.onFrame;                                 // none prepared, set up to do the first on frame
    }
    else {                                                          // otherwise, it's just the next frame
        changeFrame = lastFramePrepared + 1;
    }
    // If changeFrame is past the end of the stimulus, we don't need to do anything more.
    if (self.offFrame > self.onFrame && changeFrame >= self.offFrame) {
        changeFrame = -1;
        [renderLock unlock];
        return;
    }
    // If we are counterphasing, force the on and off frames to
    if (self.temporalModulation == kCounterPhase && self.temporalFreqHz > 0) {
        float framesPerHalfCycle = frameRateHz / self.temporalFreqHz / 2.0;
        float halfCycleNum = ceilf(changeFrame / framesPerHalfCycle);
        changeFrame = ceilf(halfCycleNum / 2.0 / self.temporalFreqHz * frameRateHz);
        changeFrame += framesPerHalfCycle / 2.0 * sin(self.temporalPhaseDeg * kRadiansPerDeg);
        // If we don't have enough frames for kStimChangeMinusOne/Two, add a half cycle
        if (changeFrame <= lastFramePrepared + 2) {
            changeFrame += framesPerHalfCycle;
        }
        durFrames = ceilf(durFrames / framesPerHalfCycle) * framesPerHalfCycle;
    }
    restoreFrame = changeFrame + durFrames;
    changeGabor = *pData;                                           // save the description for changed stimulus
    [renderLock unlock];
}

// The cycle texture must be adjusted based on currentContrast. Because the buffers are accessed by the GPU, we
// can't do this at random times.  This method must be called from prepareNextFrame:
- (void)updateCycleTexture:(long)bufferIndex;
{
    LastTexture *pLast = &lastTexture[bufferIndex];
    if (self.currentContrast != pLast->contrast || self.spatialModulation != pLast->spatialMod ||
        self.kdlThetaDeg != pLast->kdlThetaDeg || self.kdlPhiDeg != pLast->kdlPhiDeg) {
        long contrastSign = (self.currentContrast >= 0) ? 1 : -1;
        vector_uchar4 bright;
        if (self.achromatic) {
            bright[0] = bright[1] = bright[2] = 0xff;
        }
        else {
            RGBDouble rgb = [displays RGB:displayIndex kdlTheta:self.kdlThetaDeg kdlPhi:self.kdlPhiDeg];
            bright[0] = 0xff * rgb.red;
            bright[1] = 0xff * rgb.green;
            bright[2] = 0xff * rgb.blue;
        }
        for (NSUInteger j = 0; j < 3; j++) {
            bright[j] -= 0x80;
        }
        u_char contrastValue = fabs(MAX(-1, MIN(1.0, self.currentContrast))) * 255;
        bright[3] = contrastValue;
        for (long index = 0; index < kTextureImageSizePix; index++) {
            float factor;
            switch (self.spatialModulation) {
            case kSineModulation:
            default:
                factor = sin(k2PI * index / kTextureImageSizePix);
                break;
            case kSquareModulation:
                factor = (index < kTextureImageSizePix / 2) ? 1: -1;
                break;
            case kTriangleModulation:
                factor = 1.0 - 2.0 * labs(index - kTextureImageSizePix / 2) / (kTextureImageSizePix / 2.0);
                break;
            }
            for (NSUInteger j = 0; j < 3; j++) {
                cycleImage[index][j] = 0x80 + bright[j] * factor * contrastSign;
            }
            cycleImage[index][3] = contrastValue;
        }
        MTLRegion region = {{0, 0, 0}, {kTextureImageSizePix, 1, 1}};
        [_texture[kCycleLayer][bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&cycleImage
                                             bytesPerRow:kTextureImageSizePix * sizeof(vector_uchar4)];
        pLast->contrast = self.currentContrast;
        pLast->spatialMod = self.spatialModulation;
        pLast->kdlThetaDeg = self.kdlThetaDeg;
        pLast->kdlPhiDeg = self.kdlPhiDeg;
    }
}

@end
