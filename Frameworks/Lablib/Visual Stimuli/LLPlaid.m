//
// LLPlaid.m
//
// Copyright 2003-2026. All rights reserved.
//
// Plaid rendering:
// 1. One-dimension cycles (sine, triangle, & square), a 2-D Gaussian, and a 2-D circular aperture are
//        computed (make* methods) in [LLPlaid init].
// 2. The 1-D cycle (sine, triangle or square) is mapped along RGB color space 
//        [LLPlaid updateCycleTexture]
// 3. This cycle is applied to 2-D space using spatial phase, frequency and position 
//        [LLPlaid drawTextures]
// 4. The Gaussian envelope is applied according to the desired sigma 
//        and position [LLPlaid drawTextures].
// 5. The circular aperture is applied according to the desired radius 
//        and position ([LLPlaid drawTextures] or [LLPlaid drawCircle]).
// Temporal updating can be done by the setFrame method. Three types of updating
// are available: counterphase, drift, and random. Updating can be applied to any
// circular parameter: spatial phase, direction, and kdl angles. Note that the order
// of messages to Plaid can be critical. For example, if you want to suddenly change
// the contrast of a Plaid that has been setup for counter-phasing (which affects
// contrast) that the setContrast message must follow the setFrame message.
// Also note that setFrame need not be called at all: all temporal changes can be
// accomplished by manually setting parameters. Note that setFrame takes an object so
// as to ease the simultaneous updating of an array of Plaids.

// GMG 05/05
// Modified so that list of active Plaid variables is stored within a Plaid data structure (Plaid).
// Moved numTextureUnits out of Plaid object and made a class variable.
// Made statics globals so that subclasses (LLNoise) can use
// Cleaned up drawTexturesGL and drawCircleGL code (vertex loops)
// Contrast now goes from -1 to 1 to allow straight-forward counter-phasing
// makeDisplayLists now also sets basePlaid

#import <Lablib/LLPlaid.h>
#import <Lablib/LLShaderTypes.h>
#import <Lablib/LLTextUtil.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLMultiplierTransformer.h>

#define kBytesPerRow            (4 * kTextureImageSizePix)
#define kGaussianSigmaLimit     3
#define kNumQuadVertices        6
#define kRadiusLimitSigma       3.0                        // maximum radius relative to sigma

typedef struct {
    float contrast;
    LLSpatialModulation spatialMod;
    float kdlThetaDeg;
    float kdlPhiDeg;
} LastTexture;

typedef NS_ENUM(unsigned int, PlaidLayer) {kRadiusLayer = 0, kCycleLayer0, kCycleLayer1, kGaussianLayer, kClearStencilLayer};
#define kFirstPlaidLayer (PlaidLayer)0
#define kPlaidLayers    ((PlaidLayer)kClearStencilLayer + 1)

NSString *plaidLayerNames[] = {@"Radius", @"Cycle0", @"Cycle1", @"Gaussian", @"(not used)"};
BOOL plaidRenderWarned = NO;

@implementation LLPlaid
{
    vector_uchar4 cycleImage[kTextureImageSizePix];              // Image backing the cycle texture
    id<MTLDepthStencilState> depthStencilState[kPlaidLayers];
    id<MTLDevice> _device;
    vector_uchar4 gaussianImage[kTextureImageSizePix][kTextureImageSizePix];    // image backing the gaussian texture
    LastTexture lastTexture[2][kMaxBuffersInFlight];
    float oldKdlPhiDeg0;
    float oldKdlPhiDeg1;
    float oldKdlThetaDeg0;
    float oldKdlThetaDeg1;
    id<MTLRenderPipelineState> _pipelineState[kPlaidLayers]; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kPlaidLayers][kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kPlaidLayers][kMaxBuffersInFlight]; // triple buffering for each layer of Plaid
}

// Do setFrame without being key-value compliant.  Changes will not be reflected by observers (defaults, dialog, etc).
// This runs faster than setFrame because no observers are notified of changes to the Plaid values.

- (void)directSetFrame:(NSNumber *)frameNumber;
{
    [self directSetFrameParameters:kPlaid0Param frameNumber:frameNumber];
    [self directSetFrameParameters:kPlaid1Param frameNumber:frameNumber];
}

- (NSString *)description;
{
    return[NSString stringWithFormat:@"\n\tLLPlaid (0x%p): Az = %.1f, El = %.1f Rad = %.1f, Sig = %.1f, \n\
           \tDir = %.1f Cont = %.2f\tSF = %.1f\n\
           \tDir = %.1f Cont = %.2f\tSF = %.1f\n",
           self, self.azimuthDeg, self.elevationDeg, self.radiusDeg, self.sigmaDeg, self.directionDeg0, self.contrast0,
           self.spatialFreqCPD0, self.directionDeg1, self.contrast1, self.spatialFreqCPD1];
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
    // Set the default values.  Do not use -set*, because that will overwrite the defaults settings.
    // If we do this directly here, the value will be updated if there are default values.

    self.stimName = @"Plaid";                    // make our keys different from other LLVisualStimuli
    [keys addObjectsFromArray:@[kLLAchromaticKey, kLLSigmaDegKey,
                kLLContrast0Key, kLLDirectionDeg0Key, kLLSpatialFreqCPD0Key, kLLSpatialModulation0Key,
                kLLSpatialPhaseDeg0Key, kLLTemporalFreqHz0Key, kLLTemporalModulation0Key,
                kLLTemporalModulationParam0Key, kLLTemporalPhaseDeg0Key,
                kLLContrast1Key, kLLDirectionDeg1Key, kLLSpatialFreqCPD1Key, kLLSpatialModulation1Key,
                kLLSpatialPhaseDeg1Key, kLLTemporalFreqHz1Key, kLLTemporalModulation1Key,
                kLLTemporalModulationParam1Key, kLLTemporalPhaseDeg1Key]];
    if (![NSValueTransformer valueTransformerForName:@"MultiplierTransformer"]) {
        transformPC = [[LLMultiplierTransformer alloc] init];
        transformPC.multiplier = 100.0;
        [NSValueTransformer setValueTransformer:transformPC forName:@"MultiplierTransformer"];
    }
    frameRateHz = params.frameRateHz;
    pixelsPerDeg = params.pixelsPerDeg;
    achromatic = YES;
    self.contrast0 = self.contrast1 = 0.5;                                    // default Plaid parameters
    self.directionDeg0 = 45.0;
    self.directionDeg1 = self.directionDeg0 + 90.0;
    self.spatialFreqCPD0 = self.spatialFreqCPD1 = 0.5;
    self.spatialPhaseDeg0 = self.spatialPhaseDeg1 = 0.0;
    self.temporalFreqHz0 = self.temporalFreqHz1 = 0.0;
    self.temporalPhaseDeg0 = self.temporalPhaseDeg1 = 0.0;
    self.sigmaDeg = 1.0;
    self.radiusDeg = 2.0;
    self.self.spatialModulation0 = self.spatialModulation1 = kSineModulation;
    self.temporalModulation0 = self.temporalModulation1 = kDrifting;
    self.self.temporalModulationParam0 = self.temporalModulationParam1 = kSPhase;
    self.kdlThetaDeg0 = self.kdlThetaDeg1 = 90.0;
    self.kdlPhiDeg0 = self.kdlPhiDeg1 = 0.0;

    radiusLimitSigma = kRadiusLimitSigma;

    // Create the vertex buffers.  The buffers needed for setting and clearing the stencil layer are identical.
    // We save some time and memory by using the same buffer for both

    for (NSUInteger layerIndex = kFirstPlaidLayer; layerIndex < kPlaidLayers; layerIndex++) {
        NSUInteger numVertices = (layerIndex == kRadiusLayer) ? kNumCircleVertices : kNumQuadVertices;
        for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
            if (layerIndex == kClearStencilLayer) {
                _vertices[layerIndex][bufferIndex] = _vertices[kRadiusLayer][bufferIndex];
            }
            else {
               _vertices[layerIndex][bufferIndex] = [params.stimView.device newBufferWithLength:numVertices * sizeof(LLVertex)
                                                                          options:MTLResourceStorageModeShared];
                _vertices[layerIndex][bufferIndex].label = [NSString stringWithFormat:@"Vertex Buffer %@ %lu",
                                                           plaidLayerNames[layerIndex], (unsigned long)bufferIndex];
                for (long index = 0; index < 2; index++) {
                    lastTexture[index][bufferIndex].contrast = -1;
                    lastTexture[index][bufferIndex].spatialMod = -1;
                    lastTexture[index][bufferIndex].kdlThetaDeg = -1;
                    lastTexture[index][bufferIndex].kdlPhiDeg = -1;

                }
            }
       }
    }

    // Make the texture buffers for each layer

    MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
    textureDescriptor.textureType = MTLTextureType2D;               // default value
    textureDescriptor.pixelFormat = MTLPixelFormatBGRA8Unorm;
    textureDescriptor.height = 1;
    textureDescriptor.depth = 1;                                    // default value
    textureDescriptor.mipmapLevelCount = 1;                         // default value
    textureDescriptor.usage = MTLTextureUsageShaderRead;

    [self makeGaussianImage];
    [self makeRadiusImage];
    for (NSUInteger bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        textureDescriptor.width = region.size.width = kOnePixelTextureImageSizePix;           // radius (0D)
        textureDescriptor.height = region.size.height = kOnePixelTextureImageSizePix;
        _texture[kRadiusLayer][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
        [_texture[kRadiusLayer][bufferIndex] replaceRegion:region mipmapLevel:0
                                                 withBytes:&radiusImageBytes bytesPerRow:sizeof(radiusImageBytes)];

        textureDescriptor.width = region.size.width = kTextureImageSizePix;                 // cycles (1D)
        for (long index = kCycleLayer0; index <= kCycleLayer1; index++) {
            _texture[index][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
            [self updateCycleTexture:bufferIndex forIndex:index - kCycleLayer0];
        }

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

    // For the depthStencilStates, we need one per Plaid layer.  This is unlike the cycle and Gaussian textures
    // where we need one for each buffer value

    for (long layer = kFirstPlaidLayer; layer < kPlaidLayers; layer++) {
        switch (layer) {
            case kRadiusLayer:
                stencilDesc.stencilCompareFunction = MTLCompareFunctionNever;       // no drawing to screen
                stencilDesc.stencilFailureOperation = MTLStencilOperationReplace;   // replace hit stencil bits
                stencilDesc.depthFailureOperation = MTLStencilOperationReplace;
                break;
            case kCycleLayer0:
            case kCycleLayer1:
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
        dsDesc.label = [NSString stringWithFormat:@"LLPlaid MTLDepthStencilState %@", plaidLayerNames[layer]];
        depthStencilState[layer] = [params.stimView.device newDepthStencilStateWithDescriptor:dsDesc];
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
    id<MTLLibrary>defaultLibrary = [self defaultMetalLibraryForDevice:params.stimView.device];    // load shaders from .metal file
    id<MTLFunction> repeatFragmentFunction = [defaultLibrary newFunctionWithName:@"repeatFragmentShader"];
    id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
    id<MTLFunction> vertexFunction = [defaultLibrary newFunctionWithName:@"vertexShader"];
    pipelineStateDescriptor.vertexFunction = vertexFunction;

    // Create our render pipeline states.
    // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the Plaid

    for (long layer = kFirstPlaidLayer; layer < kPlaidLayers; layer++) {
        error = NULL;
        pipelineStateDescriptor.label = [NSString stringWithFormat:@"Pipeline for %@", plaidLayerNames[layer]];
        pipelineStateDescriptor.colorAttachments[0].blendingEnabled = (layer != kRadiusLayer);
        pipelineStateDescriptor.fragmentFunction = (layer == kCycleLayer0 || layer == kCycleLayer1) ?
                        repeatFragmentFunction : clampfragmentFunction;
        _pipelineState[layer] = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
        if (!_pipelineState[layer]) {
            NSLog(@"Failed to created pipeline state, error %@", error);
        }
    }
    return self;
}

// Load a plaid structure with the current settings

- (void)loadPlaid:(Plaid *)pPlaid;
{
    pPlaid->azimuthDeg = self.azimuthDeg;                               // Center of plaid
    pPlaid->elevationDeg = self.elevationDeg;                           // Center of plaid
    pPlaid->radiusDeg = self.radiusDeg;                                 // Radius of drawing
    pPlaid->sigmaDeg = self.sigmaDeg;                                   // Plaid standard deviation
    pPlaid->contrast0 = self.contrast0;                                 // Contrast [0:1]
    pPlaid->contrast1 = self.contrast1;                                 // Contrast [0:1]
    pPlaid->directionDeg0 = self.directionDeg0;                         // Direction
    pPlaid->directionDeg1 = self.directionDeg1;                         // Direction
    pPlaid->kdlThetaDeg0 = self.kdlThetaDeg0;                           // kdl space (deg)
    pPlaid->kdlThetaDeg1 = self.kdlThetaDeg1;                           // kdl space (deg)
    pPlaid->kdlPhiDeg0 = self.kdlPhiDeg0;                               // kdl space (deg)
    pPlaid->kdlPhiDeg1 = self.kdlPhiDeg1;                               // kdl space (deg)
    pPlaid->spatialFreqCPD0 = self.spatialFreqCPD0;                     // Spatial frequency
    pPlaid->spatialFreqCPD1 = self.spatialFreqCPD1;                     // Spatial frequency
    pPlaid->spatialModulation0 = self.spatialModulation0;               // Spatial Mod: SINE, SQUARE, TRIANGLE
    pPlaid->spatialModulation1 = self.spatialModulation1;               // Spatial Mod: SINE, SQUARE, TRIANGLE
    pPlaid->spatialPhaseDeg0 = self.spatialPhaseDeg0;                   // Spatial Phase
    pPlaid->spatialPhaseDeg1 = self.spatialPhaseDeg1;                   // Spatial Phase
    pPlaid->temporalFreqHz0 = self.temporalFreqHz0;                     // Temporal frequency
    pPlaid->temporalFreqHz1 = self.temporalFreqHz1;                     // Temporal frequency
    pPlaid->temporalModulationParam0 = self.temporalModulationParam0;   // Parameter modulated in time
    pPlaid->temporalModulationParam1 = self.temporalModulationParam1;   // Parameter modulated in time
    pPlaid->temporalModulation0 = self.temporalModulation0;             // Temporal Mod: counterphase, drifting...
    pPlaid->temporalModulation1 = self.temporalModulation1;             // Temporal Mod: counterphase, drifting...
    pPlaid->temporalPhaseDeg0 = self.temporalPhaseDeg0;                 // Temporal Phase
    pPlaid->temporalPhaseDeg1 = self.temporalPhaseDeg1;
}

// Make the image for the Gaussian texture

- (void)makeGaussianImage;
{
    long xside, yside, x, xc, y, halfWidthPix;
    float g, squared, sigmaPix, term1;

    halfWidthPix = kTextureImageSizePix / 2;
    sigmaPix = halfWidthPix / kGaussianSigmaLimit;
    term1 = -2.0 * sigmaPix * sigmaPix;
    for (x = 0; x < halfWidthPix; x++) {
        for (xside = -1; xside < 2; xside += 2) {
            xc = halfWidthPix + x * xside;
            for (y = 0; y < halfWidthPix; y++) {
                squared = x * x + y * y;
                g = exp(squared / term1);
                for (yside = -1; yside < 2; yside += 2) {
                    gaussianImage[xc][halfWidthPix + y * yside][3] = 255 * (1.0 - g);
                    gaussianImage[xc][halfWidthPix + y * yside][0] = 0x80;
                    gaussianImage[xc][halfWidthPix + y * yside][1] = 0x80;
                    gaussianImage[xc][halfWidthPix + y * yside][2] = 0x80;
                }
            }
        }
    }

    // Make sure that the edges all have alpha == 0 so that the gaussian image edge clamps correctly

    for (x = 0; x < kTextureImageSizePix; x++) {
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

- (Plaid *)plaidData;
{
    [self loadPlaid:&plaid];
    return &plaid;
}

// Update the current vertex buffer to correctly draw the radius, cycle(s) and gaussian layers.

- (void)prepareNextFrame;
{
    long bufferIndex;
    float radiusPeriods, directionRad, limitedRadiusDeg, cornerGaussianCoord;
    float sinRadius[2], cosRadius[2], phaseOffset[2];

    [renderLock lock];
    long stimFrameCount;
    long frameToPrepare = [self nextFrameToPrepare:&stimFrameCount];
    if ((frameToPrepare < 0) || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    bufferIndex = numBuffersPrepared % kMaxBuffersInFlight;             // index of buffer to load
    float set0[3] = {-1.0, -1.0, 1.0};
    float set1[3] = {-1.0, 1.0, 1.0};
    float set2[3] = {-1.0, 1.0, -1.0};
    [self directSetFrame:[NSNumber numberWithLong:frameToPrepare]];
    [self updateCycleTexture:bufferIndex forIndex:0];
    [self updateCycleTexture:bufferIndex forIndex:1];
    limitedRadiusDeg = MIN(self.radiusDeg, radiusLimitSigma * self.sigmaDeg);    // radius in degrees
    cornerGaussianCoord = limitedRadiusDeg / self.sigmaDeg / kGaussianSigmaLimit;
    for (long index = 0; index < 2; index++) {
        radiusPeriods = limitedRadiusDeg * ((index == 0) ? self.spatialFreqCPD0 : self.spatialFreqCPD1);
        directionRad = kRadiansPerDeg * ((index == 0) ? self.currentDirectionDeg0 : self.currentDirectionDeg1);
        phaseOffset[index] = ((index == 0) ? self.currentSpatialPhaseDeg0 : self.currentSpatialPhaseDeg1) / 360.0;
        sinRadius[index] = radiusPeriods * sin(directionRad);
        cosRadius[index] = radiusPeriods * cos(directionRad);
    }
    LLVertex *gVertices = _vertices[kGaussianLayer][bufferIndex].contents;
    LLVertex *rVertices = _vertices[kRadiusLayer][bufferIndex].contents;
    LLVertex *c0Vertices = _vertices[kCycleLayer0][bufferIndex].contents;
    LLVertex *c1Vertices = _vertices[kCycleLayer1][bufferIndex].contents;
    LLVertex *cVertices[2] = {c0Vertices, c1Vertices};
    for (long index = 0; index < 3; index++) {                                   // two triangles for complete Plaid
        c0Vertices[index].position.x = c1Vertices[index].position.x = gVertices[index].position.x =
        (self.azimuthDeg + set0[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        c0Vertices[index].position.y = c1Vertices[index].position.y = gVertices[index].position.y =
        (self.elevationDeg + set1[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        c0Vertices[index + 3].position.x = c1Vertices[index + 3].position.x = gVertices[index + 3].position.x =
        (self.azimuthDeg + set1[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.x;
        c0Vertices[index + 3].position.y = c1Vertices[index + 3].position.y = gVertices[index + 3].position.y =
        (self.elevationDeg + set2[index] * limitedRadiusDeg) * pixelsPerDeg + self.viewOffsetPix.y;
        for (long j = 0; j < 2; j++) {
            cVertices[j][index].textureCoordinate.x = phaseOffset[j] + set0[index] * cosRadius[j] + set1[index] * sinRadius[j];
            cVertices[j][index + 3].textureCoordinate.x = phaseOffset[j] + set1[index] * cosRadius[j] + set2[index] * sinRadius[j];
            cVertices[j][index].textureCoordinate.y = cVertices[j][index + 3].textureCoordinate.y = 0.0;
        }
        gVertices[index].textureCoordinate.x = 0.5 + ((index < 2) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index].textureCoordinate.y = 0.5 + ((index < 1) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index + 3].textureCoordinate.x = 0.5 + ((index < 1) ? -cornerGaussianCoord : cornerGaussianCoord);
        gVertices[index + 3].textureCoordinate.y = 0.5 + ((index == 1) ? cornerGaussianCoord : -cornerGaussianCoord);
    }

    // Set up vertices for the radius circle.  The circle is made of a triangle fan

    for (long element = 0; element < kNumCircleFanElements; element++) {
        rVertices[element * 3].position.x = self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x;      // Plaid center
        rVertices[element * 3].position.y = self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
        rVertices[element * 3].textureCoordinate.x = 0.0;
        rVertices[element * 3].textureCoordinate.y = 0.0;
        for (long offset = 1; offset < 3; offset++) {                    // vertices on radius
            float radians = (element + 2 - offset) * k2PI / kNumCircleFanElements;
            rVertices[element * 3 + offset].position.x =
                (self.azimuthDeg + limitedRadiusDeg * cos(radians)) * pixelsPerDeg + self.viewOffsetPix.x;
            rVertices[element * 3 + offset].position.y =
                (self.elevationDeg + limitedRadiusDeg * sin(radians)) * pixelsPerDeg + self.viewOffsetPix.y;
            rVertices[element * 3 + offset].textureCoordinate.x = 0.0;
            rVertices[element * 3 + offset].textureCoordinate.y = 0.0;
        }
    }
    lastFramePrepared = frameToPrepare;
    numBuffersPrepared++;
    [renderLock unlock];
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    long numVertices[kPlaidLayers] =
                {kNumCircleVertices, kNumQuadVertices, kNumQuadVertices, kNumQuadVertices, kNumCircleVertices};

    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0) {
        return response;
    }
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        lastFramePrepared = nextFrameToRender = -1;
        [self restore];
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag(
        return response;
    }
    [renderLock lock];                                      // must not render during a disable
    if (nextFrameToRender == self.frameCounter) {
        for (long layer = kFirstPlaidLayer; layer < kPlaidLayers; layer++) {
            [renderEncoder setStencilReferenceValue:0xff];
            [renderEncoder setDepthStencilState:depthStencilState[layer]];
            [renderEncoder setRenderPipelineState:_pipelineState[layer]];
            [renderEncoder setVertexBuffer:_vertices[layer][numBuffersSent % kMaxBuffersInFlight] offset:0
                                   atIndex:LLVertexInputIndexVertices];
            [renderEncoder setFragmentTexture:_texture[layer][numBuffersSent % kMaxBuffersInFlight]
                                      atIndex:LLTextureIndexBaseColor];
            [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0 vertexCount:numVertices[layer]];
        }
        nextFrameToRender = [self nextFrameToRender:nextFrameToRender];
        numBuffersSent++;
        numBuffersRendered++;
    }
    self.frameCounter++;
    [renderLock unlock];                                    // have to unlock to permit the disable
    return response;
}

- (void)restore;
{
    [self setPlaidData:basePlaid];
}

- (void)restore:(long)gratingNum;
{
    Plaid *pPlaid = &basePlaid;

    [self setAzimuthDeg:pPlaid->azimuthDeg];                                // Center of plaid
    [self setElevationDeg:pPlaid->elevationDeg];                            // Center of plaid
    [self setRadiusDeg:pPlaid->radiusDeg];                                  // Radius of drawing
    [self setSigmaDeg:pPlaid->sigmaDeg];                                    // Plaid    standard deviation
    switch (gratingNum) {
        case 0:
            [self setContrast0:pPlaid->contrast0];                                // Contrast [0:1]
            [self setDirectionDeg0:pPlaid->directionDeg0];
            self.kdlThetaDeg0 = pPlaid->kdlThetaDeg0;
            self.kdlPhiDeg0 = pPlaid->kdlPhiDeg0;
            self.spatialFreqCPD0 = pPlaid->spatialFreqCPD0;
            [self setSpatialModulation0:pPlaid->spatialModulation0];
            [self setSpatialPhaseDeg0:pPlaid->spatialPhaseDeg0];                    // Spatial Phase
            [self setTemporalFreqHz0:pPlaid->temporalFreqHz0];                    // Temporal frequency
            [self setTemporalModulationParam0:pPlaid->temporalModulationParam0];    // Parameter modulated in time
            [self setTemporalModulation0:pPlaid->temporalModulation0];            // Temporal Modulation: COUNTERPHASE, DRIFTING
            [self setTemporalPhaseDeg0:pPlaid->temporalPhaseDeg0];                // Temporal Phase
            break;
        case 1:
            [self setContrast1:pPlaid->contrast1];                                // Contrast [0:1]
            [self setDirectionDeg1:pPlaid->directionDeg1];
            self.kdlThetaDeg1 = pPlaid->kdlThetaDeg1;
            self.kdlPhiDeg1 = pPlaid->kdlPhiDeg1;
            self.spatialFreqCPD1 = pPlaid->spatialFreqCPD1;
            [self setSpatialModulation1:pPlaid->spatialModulation1];
            [self setSpatialPhaseDeg1:pPlaid->spatialPhaseDeg1];                    // Spatial Phase
            [self setTemporalFreqHz1:pPlaid->temporalFreqHz1];                    // Temporal frequency
            [self setTemporalModulationParam1:pPlaid->temporalModulationParam1];    // Parameter modulated in time
            [self setTemporalModulation1:pPlaid->temporalModulation1];            // Temporal Modulation: COUNTERPHASE, DRIFTING
            [self setTemporalPhaseDeg1:pPlaid->temporalPhaseDeg1];                // Temporal Phase
            break;
    }
}

- (void)rotateDirDeg:(float)deltaDeg;
{
    float absDeltaDeg = fabs(deltaDeg);

    float rotatedDirDeg = (((long)(self.directionDeg0 / absDeltaDeg)) * absDeltaDeg + deltaDeg);
    while (rotatedDirDeg >= 360.0) {
        rotatedDirDeg -= 360.0;
    }
    while (self.directionDeg < 0.0) {
        rotatedDirDeg += 360.0;
    }
    self.directionDeg0 = rotatedDirDeg;
    
    rotatedDirDeg = (((long)(self.directionDeg1 / absDeltaDeg)) * absDeltaDeg + deltaDeg);
    while (rotatedDirDeg >= 360.0) {
        rotatedDirDeg -= 360.0;
    }
    while (self.directionDeg < 0.0) {
        rotatedDirDeg += 360.0;
    }
    self.directionDeg1 = rotatedDirDeg;
}

- (void)runSettingsDialog;
{
    NSArray *theArray;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLPlaid" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Plaid", bindingName];
        }
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setPlaidData:(Plaid)p;
{
    [self setAzimuthDeg:p.azimuthDeg];                              // Center of plaid
    [self setElevationDeg:p.elevationDeg];                          // Center of plaid
    [self setRadiusDeg:p.radiusDeg];                                // Radius of drawing
    [self setSigmaDeg:p.sigmaDeg];                                  // Plaid    standard deviation
    [self setContrast0:p.contrast0];                                // Contrast [0:1]
    [self setContrast1:p.contrast1];                                // Contrast [0:1]
    [self setDirectionDeg0:p.directionDeg0];
    [self setDirectionDeg1:p.directionDeg1];
    self.kdlThetaDeg0 = p.kdlThetaDeg0;
    self.kdlThetaDeg1 = p.kdlThetaDeg1;
    self.kdlPhiDeg0 = p.kdlPhiDeg0;
    self.kdlPhiDeg1 = p.kdlPhiDeg1;
    self.spatialFreqCPD0 = p.spatialFreqCPD0;
    self.spatialFreqCPD1 = p.spatialFreqCPD1;
    [self setSpatialModulation0:p.spatialModulation0];
    [self setSpatialModulation1:p.spatialModulation1];
    [self setSpatialPhaseDeg0:p.spatialPhaseDeg0];                  // Spatial Phase
    [self setSpatialPhaseDeg1:p.spatialPhaseDeg1];                  // Spatial Phase
    [self setTemporalFreqHz0:p.temporalFreqHz0];                    // Temporal frequency
    [self setTemporalFreqHz1:p.temporalFreqHz1];                    // Temporal frequency
    [self setTemporalModulationParam0:p.temporalModulationParam0];  // Parameter modulated in time
    [self setTemporalModulationParam1:p.temporalModulationParam1];  // Parameter modulated in time
    [self setTemporalModulation0:p.temporalModulation0];            // Temporal Modulation: COUNTERPHASE, DRIFTING
    [self setTemporalModulation1:p.temporalModulation1];            // Temporal Modulation: COUNTERPHASE, DRIFTING
    [self setTemporalPhaseDeg0:p.temporalPhaseDeg0];                // Temporal Phase
    [self setTemporalPhaseDeg1:p.temporalPhaseDeg1];                // Temporal Phase
}

- (void)setRadiusLimitSigma:(float)newLimit;
{
    radiusLimitSigma = newLimit;
    [self makeGaussianImage];
}

// Set up the vertices to appropriately reflect the current settings of the Plaid.

- (void)store;
{
    [self loadPlaid:&basePlaid];
}

- (void)store:(long)gratingNum;
{
    Plaid *pPlaid = &basePlaid;

    pPlaid->azimuthDeg = self.azimuthDeg;                                       // Center of plaid
    pPlaid->elevationDeg = self.elevationDeg;                                   // Center of plaid
    pPlaid->radiusDeg = self.radiusDeg;                                         // Radius of drawing
    pPlaid->sigmaDeg = self.sigmaDeg;                                           // Plaid standard deviation
    switch (gratingNum) {
        case 0:
            pPlaid->contrast0 = self.contrast0;                                 // Contrast [0:1]
            pPlaid->directionDeg0 = self.directionDeg0;                         // Direction
            pPlaid->kdlThetaDeg0 = self.kdlThetaDeg0;                           // kdl space (deg)
            pPlaid->kdlPhiDeg0 = self.kdlPhiDeg0;                               // kdl space (deg)
            pPlaid->spatialFreqCPD0 = self.spatialFreqCPD0;                     // Spatial frequency
            pPlaid->spatialModulation0 = self.spatialModulation0;               // Spatial Modulation:component. SINE, SQUARE, TRIANGLE
            pPlaid->spatialPhaseDeg0 = self.spatialPhaseDeg0;                   // Spatial Phase
            pPlaid->temporalFreqHz0 = self.temporalFreqHz0;                     // Temporal frequency
            pPlaid->temporalModulationParam0 = self.temporalModulationParam0;   // Parameter modulated in time
            pPlaid->temporalModulation0 = self.temporalModulation0;             // Temporal Modulation:basePlaid. COUNTERPHASE, DRIFTING
            pPlaid->temporalPhaseDeg0 = self.temporalPhaseDeg0;                 // Temporal Phase
            break;
        case 1:
            pPlaid->contrast1 = self.contrast1;                                 // Contrast [0:1]
            pPlaid->directionDeg1 = self.directionDeg1;                         // Direction
            pPlaid->kdlThetaDeg1 = self.kdlThetaDeg1;                           // kdl space (deg)
            pPlaid->kdlPhiDeg1 = self.kdlPhiDeg1;                               // kdl space (deg)
            pPlaid->spatialFreqCPD1 = self.spatialFreqCPD1;                     // Spatial frequency
            pPlaid->spatialModulation1 = self.spatialModulation1;               // Spatial Modulation:component. SINE, SQUARE, TRIANGLE
            pPlaid->spatialPhaseDeg1 = self.spatialPhaseDeg1;                   // Spatial Phase
            pPlaid->temporalFreqHz1 = self.temporalFreqHz1;                        // Temporal frequency
            pPlaid->temporalModulationParam1 = self.temporalModulationParam1;   // Parameter modulated in time
            pPlaid->temporalModulation1 = self.temporalModulation1;             // Temporal Modulation:basePlaid. COUNTERPHASE, DRIFTING
            pPlaid->temporalPhaseDeg1 = self.temporalPhaseDeg1;                 // Temporal Phase
            break;
    }
}

// We need to update the cycle texture for the current contrast. Because the buffers are accessed by the GPU, we
// can't do this at random times.  This method must be called from renderUsingEncoder with a reference to the
// available bufferIndex.

- (void)updateCycleTexture:(long)bufferIndex forIndex:(long)cIndex;
{
    float newContrast = (cIndex == 0) ? self.currentContrast0 : self.currentContrast1;
    LastTexture *pLast = &lastTexture[cIndex][bufferIndex];
    if (newContrast != pLast->contrast|| self.spatialModulation != pLast->spatialMod ||
                        self.kdlThetaDeg != pLast->kdlThetaDeg || self.kdlPhiDeg != pLast->kdlPhiDeg) {
        long contrastSign = (newContrast >= 0) ? 1 : -1;
        vector_uchar4 bright;
        if (achromatic) {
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
        u_char contrastValue = fabs(MAX(-1, MIN(1.0, newContrast))) * 255;
        bright[3] = contrastValue;
        float factor;
        LLSpatialModulation spatialModulation = (cIndex == 0) ? self.spatialModulation0 : self.spatialModulation1;
        for (long index = 0; index < kTextureImageSizePix; index++) {
            switch (spatialModulation) {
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
        [_texture[kCycleLayer0 + cIndex][bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&cycleImage
                                             bytesPerRow:kTextureImageSizePix * sizeof(vector_uchar4)];
        pLast->contrast = newContrast;
        pLast->spatialMod = spatialModulation;
        pLast->kdlThetaDeg = self.kdlThetaDeg;
        pLast->kdlPhiDeg = self.kdlPhiDeg;
    }
}

@end
