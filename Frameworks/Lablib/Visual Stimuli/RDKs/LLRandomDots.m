//
// LLRandomDots.m
//
// Created by John Maunsell Thu June 10 2004.
// Copyright 2004-2026. All rights reserved.
//

// There are some LLVisualStimulus parameters that aren't relevant to random dots.  For example, contrast isn't
// relevant because we don't vary contrast dynamically

#import <Lablib/LLRandomDots.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

// The DotDesc structure maintains information about a dot.  The actual position of the dot
// is kept in a parallel structure for convenience in creating movie frames.

typedef struct {
    long    directionDeg;       // used as an index to direction increments
    long    age;                // age in frames
    BOOL    coherent;           // member of cohernent group?
} DotDesc;

typedef NS_ENUM(unsigned int, DotsLayer) {kRadiusLayer = 0, kDotsLayer, kClearStencilLayer};
#define kFirstLayer         (DotsLayer)0
#define kDotsLayers         ((DotsLayer)kClearStencilLayer + 1)

NSString *dotsLayerNames[] = {@"Set/Clear Stencil", @"Dots", @"", @"(not used)"};

u_long  LLGetRandomSeed(void);
u_long  LLRandom(void);
void    LLSeedRandom(u_long seed);

@interface LLRandomDots()

@property (retain) IBOutlet NSTextField *lifeTextField;
@property (retain) IBOutlet NSTextField *eccTextField;
@property (retain) IBOutlet NSTextField *versionTextField;
@property long vertexBufferLengthDots;

@end

@implementation LLRandomDots
{
    id<MTLDepthStencilState> depthStencilState[kDotsLayers];
    id<MTLDevice> _device;
    NSLock *frameListLock;
    id<MTLRenderPipelineState> _pipelineState[kDotsLayers]; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kDotsLayers][kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kDotsLayers][kMaxBuffersInFlight]; // triple buffering for each layer of the random dots
    float xIncPix[360];
    float yIncPix[360];
}

@dynamic azimuthDeg;

- (void)abortSequence;
{
    [renderLock lock];
    if (self.enabled) {
        self.enabled = NO;
    }
    [renderLock unlock];
}

- (NSString *)description;
{
    return[NSString stringWithFormat:@"\tAzi = %f, Ele = %f, Diam = %f\nDir: %f, Speed: %f, Coherence: %f",
           self.azimuthDeg, self.elevationDeg, self.radiusDeg, self.directionDeg, self.speedDPS, self.coherence];
}

- (void)directSetCoherence:(float)newCoherence;
{
   _coherence = MAX(0, MIN(newCoherence, 1.0));
}

- (void)directSetDensity:(float)newDensity;
{    
    _density = newDensity;
}

- (void)directSetForeColor:(NSColor *)newColor;
{
    vector_uchar4 textureImageBytes = {newColor.blueComponent * 0xff, newColor.greenComponent * 0xff,
        newColor.redComponent * 0xff, newColor.alphaComponent * 0xff};
    MTLRegion region = {{0, 0, 0}, {kOnePixelTextureImageSizePix, kOnePixelTextureImageSizePix, 1}};
    
    for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
        [_texture[kDotsLayer][bufferIndex] replaceRegion:region mipmapLevel:0 withBytes:&textureImageBytes
                                              bytesPerRow:sizeof(textureImageBytes)];
    }
    [super directSetForeColor:newColor];
}

- (void)directSetSpeedDPS:(float)newSpeed;
{
    _speedDPS = newSpeed;
}

- (RandomDots *)dotsData;
{
    dots.version = self.version;
    [self loadDots:&dots];
    return &dots;
}

- (void)dumpFrame:(long)theFrame;
{
    NSData *frameData;
    long index;

    if (theFrame > frameList.count) {
        return;
    }
    frameData = frameList[theFrame];
    NSLog(@"Frame %ld, %lu bytes, length %lu", theFrame, frameData.length, frameData.length / sizeof(LLPointVertex));
    for (index = 0; index < frameData.length / sizeof(NSPoint); index++) {
        NSLog(@"%2ld: %.2f %.2f", index, ((LLPointVertex *)frameData.bytes)[index].position.x,
                                                    ((LLPointVertex *)frameData.bytes)[index].position.y);
    }
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    DotsLayer layer;
    NSError *error;
    MTLRegion region = {{ 0, 0, 0 }, {1, 1, 1}};
    LLMultiplierTransformer *transformPC;

    if ((self = [super init]) != nil) {
        self.stimName = @"Dots";                                    // keys different from other LLVisualStimuli
        [keys addObjectsFromArray:@[kLLAntialiasKey, kLLCoherenceKey, kLLDensityKey,
                    kLLDotDiameterDegKey, kLLLifeFramesKey, kLLRandomSeedKey, kLLSpeedDPSKey]];
        if (![NSValueTransformer valueTransformerForName:@"MultiplierTransformer"]) {
            transformPC = [[LLMultiplierTransformer alloc] init];
            transformPC.multiplier = 100.0;
            [NSValueTransformer setValueTransformer:transformPC forName:@"MultiplierTransformer"];
        }
        frameRateHz = params.frameRateHz;
        pixelsPerDeg = params.pixelsPerDeg;
        frameList = [[NSMutableArray alloc] init];
        frameListLock = [[NSLock alloc] init];

        _version = 4;
        _coherence = 1.0;
        _dotDiameterDeg = 0.1;
        self.directionDeg = 0;
        self.radiusDeg = 1.5;
        _density = 15.0;
        _speedDPS = 1.0;
        _lifeFrames = 30;
        
        // Create the vertex buffers.  The buffers needed for setting and clearing the stencil layer are identical.
        // We save some time and memory by using the same buffer for both
        numDots = 100;
        _device = params.stimView.device;
        for (long layerIndex = kFirstLayer; layerIndex < kDotsLayers; layerIndex++) {
            if (layerIndex == kDotsLayer) {
                [self makeDotVertexBuffers];
            }
            else {
                for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
                    if (layerIndex == kClearStencilLayer) {
                        _vertices[layerIndex][bufferIndex] = _vertices[kRadiusLayer][bufferIndex];
                    }
                    else {
                        _vertices[layerIndex][bufferIndex] =
                                    [_device newBufferWithLength:kNumCircleVertices * sizeof(LLPointVertex)
                                    options:MTLResourceStorageModeShared];
                        _vertices[layerIndex][bufferIndex].label = [NSString stringWithFormat:@"Vertex Buffer %@ %lu",
                                    dotsLayerNames[layerIndex], (unsigned long)bufferIndex];
                    }
                }
            }
        }
        MTLTextureDescriptor *textureDescriptor = [[MTLTextureDescriptor alloc] init];
        textureDescriptor.pixelFormat = params.pixelFormat;
        textureDescriptor.textureType = MTLTextureType2D;               // default value
        textureDescriptor.depth = 1;                                    // default value
        textureDescriptor.mipmapLevelCount = 1;                         // default value
        textureDescriptor.usage = MTLTextureUsageShaderRead;
        textureDescriptor.width = region.size.width = kOnePixelTextureImageSizePix;           // radius (0D)
        textureDescriptor.height = region.size.height = kOnePixelTextureImageSizePix;

        // Set up the textures for the radius stencil and dots layer, both use a single-pixel texture
        [self makeRadiusImage];
        vector_uchar4 radiusImageBytes = {0xff, 0xff, 0xff, 0xff};
        for (long layerIndex = kFirstLayer; layerIndex < kDotsLayers; layerIndex++) {
            for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
                _texture[layerIndex][bufferIndex] = [params.stimView.device newTextureWithDescriptor:textureDescriptor];
                [_texture[layerIndex][bufferIndex] replaceRegion:region mipmapLevel:0
                                        withBytes:&radiusImageBytes bytesPerRow:sizeof(radiusImageBytes)];
            }
        }

        // Set up the stencil descriptors
        MTLStencilDescriptor *stencilDesc = [[MTLStencilDescriptor alloc] init];
        stencilDesc.readMask = 0xff;                                    // 0xff unchanged, 0x00 to blank
        stencilDesc.writeMask = 0xff;                                   // create stencil during radius draw
        MTLDepthStencilDescriptor *dsDesc = [[MTLDepthStencilDescriptor alloc] init];
        dsDesc.depthWriteEnabled = NO;                                  // no depth testing
                                                                        //        dsDesc.depthCompareFunction = MTLCompareFunctionAlways;

        // For the depthStencilStates, we need only one per dots layer, unlike the cycle and Gaussian textures
        // that need one per currentBuffer value
        for (layer = kFirstLayer; layer < kDotsLayers; layer++) {
            switch (layer) {
            case kRadiusLayer:
                stencilDesc.stencilCompareFunction = MTLCompareFunctionNever;       // no drawing to screen
                stencilDesc.stencilFailureOperation = MTLStencilOperationReplace;   // replace hit stencil bits
                stencilDesc.depthFailureOperation = MTLStencilOperationReplace;
                break;
            case kDotsLayer:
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
            dsDesc.label = [NSString stringWithFormat:@"LLRandomDots MTLDepthStencilState %@", dotsLayerNames[layer]];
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
        id<MTLFunction> clampfragmentFunction = [defaultLibrary newFunctionWithName:@"clampFragmentShader"];
        id<MTLFunction> pointVertexFunction = [defaultLibrary newFunctionWithName:@"pointVertex"];
        pipelineStateDescriptor.vertexFunction = pointVertexFunction;

        // Create our render pipeline states.
        // The pipelineStates are the final product.  They will be used by renderWithEncoder to render the dots

        for (layer = kFirstLayer; layer < kDotsLayers; layer++) {
            error = NULL;
            pipelineStateDescriptor.label = [NSString stringWithFormat:@"Pipeline for %@", dotsLayerNames[layer]];
            pipelineStateDescriptor.colorAttachments[0].blendingEnabled = (layer != kRadiusLayer);
            pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
            _pipelineState[layer] = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
            if (!_pipelineState[layer]) {
                NSLog(@"Failed to created pipeline state, error %@", error);
            }
        }
    }
    return self;
}

// Load a random dot structure with the current settings
- (void)loadDots:(RandomDots *)pDots;
{
    if (pDots->version != self.version) {
        return;
    }
    pDots->antialias = antialias;
    pDots->lifeFrames = self.lifeFrames;
    pDots->randomSeed = self.randomSeed;
    pDots->azimuthDeg = self.azimuthDeg;
    pDots->coherence = self.coherence;
    pDots->density = self.density;
    pDots->directionDeg = self.directionDeg;
    pDots->dotContrast = self.dotContrast;
    pDots->dotDiameterDeg = self.dotDiameterDeg;
    pDots->elevationDeg = self.elevationDeg;
    pDots->kdlPhiDeg = self.kdlPhiDeg;
    pDots->kdlThetaDeg = self.kdlThetaDeg;
    pDots->radiusDeg = self.radiusDeg;
    pDots->speedDPS = self.speedDPS;
    pDots->backgroundColor.red = self.backColor.redComponent;
    pDots->backgroundColor.green = self.backColor.greenComponent;
    pDots->backgroundColor.blue = self.backColor.blueComponent;
    pDots->dotColor.red = self.foreColor.redComponent;
    pDots->dotColor.green = self.foreColor.greenComponent;
    pDots->dotColor.blue = self.foreColor.blueComponent;
}

- (void)loadPixelIncrements:(float)speedDPS mustLoad:(BOOL)mustLoad;
{
    static float lastSpeedDPS = -1;
    
    if (!mustLoad && speedDPS == lastSpeedDPS) {
        return;
    }
    float degreesPerFrame = speedDPS / frameRateHz;
    for (long dir = 0; dir < 360; dir++) {                                       // precompute sines and cosines
        xIncPix[dir] = (cos(dir * kRadiansPerDeg) * degreesPerFrame) * pixelsPerDeg;
        yIncPix[dir] = (sin(dir * kRadiansPerDeg) * degreesPerFrame) * pixelsPerDeg;
    }
    lastSpeedDPS = speedDPS;
}

// In version 3, dot coordinates were centered at (0, 0), and the draw function was responsible
// for drawing them with an offset of (azimuthDeg, elevationDeg).  With Version 4, the offset
// is put into the vertex coordinates.
- (void)makeDot:(LLPointVertex *)pVertex descriptor:(DotDesc *)pDotDesc fieldWidthDeg:(float)fieldWidthDeg
                                                                        coherent:(BOOL)coherent age:(long)age;
{
    pVertex->position.x = (self.azimuthDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + self.viewOffsetPix.x;
    pVertex->position.y = (self.elevationDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + self.viewOffsetPix.y;
    pVertex->textureCoordinate.x = pVertex->textureCoordinate.y = 0.0;
    pVertex->pointSizePix = self.dotDiameterDeg * pixelsPerDeg;
    pDotDesc->directionDeg = (coherent) ? ((long)self.directionDeg) % 360 : LLRandom() % 360;
    pDotDesc->coherent = coherent;
    pDotDesc->age = age;
}

- (void)makeDotVertexBuffers;
{
    if (numDots > _vertexBufferLengthDots) {
        for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
            _vertices[kDotsLayer][bufferIndex] = [_device newBufferWithLength:numDots * sizeof(LLPointVertex)
                                                    options:MTLResourceStorageModeShared];
            _vertices[kDotsLayer][bufferIndex].label = [NSString stringWithFormat:@"Vertex Buffer %@ %lu",
                                                    dotsLayerNames[kDotsLayer], (unsigned long)bufferIndex];
        }
        _vertexBufferLengthDots = numDots;
    }
}

- (void)makeMovie:(long)durationMS;
{
    [self makeMovieFrames:(durationMS / 1000.0 * frameRateHz)];
}

// Make a random dot movie based on current settings in the structure dots and info in the array dotsFunction.
// After the movie is made, the randomSeed in dots is updated.
- (void)makeMovieFrames:(long)frames;
{
    if (frames == 0) {
        return;
    }
    // Precompute constants
    LLSeedRandom(self.randomSeed);                                          // seed the random number generator
    float fieldWidthDeg = 2.0 * (self.radiusDeg + self.speedDPS / frameRateHz);   // extra width for frame movement
    numDots = fieldWidthDeg * fieldWidthDeg * self.density;                // number of dots to fill the field
    [self makeDotVertexBuffers];                                            // make sure vertex buffers are big enough

    // Calculate the number of coherent dots for each frame. This can be done using either a single step
    // from a base level to another level at a particular frame, or, more generally, can be done using
    // a function that specifies dot coherence and other parameters as a function of time.  In the latter case, a
    // function must be supplied using dotsFunction.  If the dotsFunction nil, a single coherence is used for all
    // frames.  Otherwise, it must be an NSArray of LLDotFuncSteps, each loaded with informationfor a transition.
    // Information includes a time in ms from the start of the movie and other parameters. Time values must increase
    // monotonically within the function.
    long *numCohByFrame = malloc(frames * sizeof(long));
    float *speedDPSByFrame = malloc(frames * sizeof(float));
    self.firstStepFrame = -1;
    if (self.dotsFunction == nil) {                                     // all frames same parameters
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            numCohByFrame[theFrame] = numDots * self.coherence;
            speedDPSByFrame[theFrame] = self.speedDPS;
        }
    }
    else {                                                              // function dictates changes
        long limitFrame;
        LLDotFuncStep *funcStep;
        float frameCoherence = self.coherence;
        float nextCoherence = self.coherence;
        float frameSpeedDPS = self.speedDPS;
        float nextSpeedDPS = self.speedDPS;
        NSEnumerator *enumerator = [self.dotsFunction objectEnumerator];
        if ((funcStep = [enumerator nextObject]) == nil) {              // empty function, all default coherence
            limitFrame = frames + 1;
        }
        else {
            limitFrame = self.firstStepFrame = funcStep.timeMS / 1000.0 * frameRateHz;
            nextCoherence = MAX(0, MIN(1.0, funcStep.coherence));
            if (funcStep.speedDPS >= 0) {
                nextSpeedDPS = funcStep.speedDPS;
            }
        }
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            if (theFrame >= limitFrame) {                               // advance to next coherence
                frameCoherence = nextCoherence;
                frameSpeedDPS = nextSpeedDPS;
                if ((funcStep = [enumerator nextObject]) == nil) {      // no more elements, no changes to end
                    limitFrame = frames + 1;
                }
                else {
                    limitFrame = funcStep.timeMS / 1000.0 * frameRateHz;
                    nextCoherence = MAX(0, MIN(1.0, funcStep.coherence));
                    if (funcStep.speedDPS >= 0) {
                        nextSpeedDPS = funcStep.speedDPS;
                    }
                }
            }
            numCohByFrame[theFrame] = numDots * frameCoherence;
            speedDPSByFrame[theFrame] = frameSpeedDPS;
        }
    }

    // Create and initialize an array containing information about each dot.  Dots are divided
    // into two sequential groups: coherence and non-coherent.
    NSMutableData *dotVertices = [[NSMutableData alloc] initWithLength:numDots * sizeof(LLPointVertex)];
    NSMutableData *dotDesc = [[NSMutableData alloc] initWithLength:numDots * sizeof(DotDesc)];
    LLPointVertex *pDotVertex = (LLPointVertex *)dotVertices.bytes;
    DotDesc *pDotDesc = (DotDesc *)dotDesc.bytes;
    long numCoh = numCohByFrame[0];

    // Make the coherent dots. Initial dot ages increment by 1 for each new dot.  This ensures
    // an even balance of lifetimes in the coherence and non-coherent groups, even after a
    // change in the number of coherent   This does not work properly if the number
    // of dots is smaller than the number of lifetimes, but that condition should not generally occur.
    long age = 0;
    if (numCoh > 1) {
        for (long dotCount = 0; dotCount < numCoh; dotCount++) {
            [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg coherent:YES age:age];
            pDotVertex++;
            pDotDesc++;
            age = ((age + 1) % MAX(1, self.lifeFrames));
        }
    }
    // Make the non-coherent dots. They are also uniformly distributed among possible dot ages
    if (numCoh < numDots) {
        for (long dotCount = numCoh; dotCount < numDots; dotCount++) {
            [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg coherent:NO age:age];
            pDotVertex++;
            pDotDesc++;
            age = ((age + 1) % MAX(1, self.lifeFrames));        // assign staggered ages to new dots
        }
    }
    
    // Store the individual frames as arrays of points in frameList.  Each frame is made by converting the current dots
    // into an NSData object
    [frameListLock lock];
    [frameList removeAllObjects];                            // purge any existing movie
    long maxAzimuthPix = (self.azimuthDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.x;
    long minAzimuthPix = (self.azimuthDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.x;
    long maxElevationPix = (self.elevationDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.y;
    long minElevationPix = (self.elevationDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.y;
    [self loadPixelIncrements:speedDPSByFrame[0] mustLoad:YES];
    long fieldWidthPix = fieldWidthDeg * pixelsPerDeg;
    for (long theFrame = 0; theFrame < frames; theFrame++) {
        // Load the current dots as one frame in the movie.
        [frameList addObject:[NSData dataWithData:dotVertices]];
        if (theFrame == frames - 1) {                       // no updating need after last frame
            continue;
        }
        // Before updating dot positions, change the number of coherent dots if needed
        long numCohNextFrame = numCohByFrame[theFrame + 1];
        if (numCohNextFrame > numCoh) {
            pDotDesc = &((DotDesc *)dotDesc.bytes)[numCoh];
            for (long dotCount = numCoh; dotCount < numCohNextFrame; dotCount++) {
                pDotDesc->coherent = YES;
                pDotDesc->directionDeg = self.directionDeg;
                pDotDesc++;
            }
            numCoh = numCohNextFrame;
        }
        else if (numCohNextFrame < numCoh) {
           pDotDesc = &((DotDesc *)dotDesc.bytes)[numCohNextFrame];
            for (long dotCount = numCohNextFrame; dotCount < numCoh; dotCount++) {
                pDotDesc->coherent = NO;
                pDotDesc->directionDeg = LLRandom() % 360;
                pDotDesc++;
            }
            numCoh = numCohNextFrame;
        }
        // Now update every dot position
        pDotVertex = (LLPointVertex *)dotVertices.bytes;
        pDotDesc = (DotDesc *)dotDesc.bytes;
        [self loadPixelIncrements:speedDPSByFrame[theFrame] mustLoad:NO];
        for (long dotCount = 0; dotCount < numDots; dotCount++) {
            if (++(pDotDesc->age) >= self.lifeFrames) {            // end of life, create a new dot
                [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg coherent:pDotDesc->coherent age:0];
            }
            else {
                pDotVertex->position.x += xIncPix[pDotDesc->directionDeg];
                if (pDotVertex->position.x > maxAzimuthPix) {
                    pDotVertex->position.x -= fieldWidthPix;
                }
                else if (pDotVertex->position.x < minAzimuthPix) {
                    pDotVertex->position.x += fieldWidthPix;
                }
                pDotVertex->position.y += yIncPix[pDotDesc->directionDeg];
                if (pDotVertex->position.y > maxElevationPix) {
                    pDotVertex->position.y -= fieldWidthPix;
                }
                else if (pDotVertex->position.y < minElevationPix) {
                    pDotVertex->position.y += fieldWidthPix;
                }
            }
            pDotVertex++;
            pDotDesc++;
        }
    }
    [frameListLock unlock];
    free(numCohByFrame);
    free(speedDPSByFrame);
    self.randomSeed = LLGetRandomSeed();
}

- (long)movieFrames;
{
    return frameList.count;
}

// Update the current vertex buffer to correctly draw the radius, sine and gaussian layers.
- (void)prepareNextFrame;
{
    [renderLock lock];
    long stimSeqFrame;
    long frameToPrepare = [self nextFrameToPrepare:&stimSeqFrame];
    if ((frameToPrepare < 0) || kNoBuffersAvailable) {
        [renderLock unlock];
        return;
    }
    [frameListLock lock];
    if (self.verbose > 2) {
        NSLog(@"%@ %@ (%p): prepareNextFrame lastPrepared %ld; from nextFrameToPrepare: %ld",
              bindingName, self.stimName, self, lastFramePrepared, frameToPrepare);
    }
    if (stimSeqFrame >= frameList.count) {
        NSLog(@"%@ %@ (%p): prepareNextFrame error: Frame %ld of %ld requested. Reverting to frame 0",
              bindingName, self.stimName, self, stimSeqFrame + 1, frameList.count);
        stimSeqFrame = 0;
    }
    NSData *frameData = frameList[stimSeqFrame];
    long bufferIndex = numBuffersPrepared % kMaxBuffersInFlight;    // index of buffer to load
    [self makeDotVertexBuffers];                                    // make sure vertex buffers are big enough
//    LLPointVertex *dVertices = _vertices[kDotsLayer][bufferIndex].contents;
    [frameData getBytes:_vertices[kDotsLayer][bufferIndex].contents length:numDots * sizeof(LLPointVertex)];
    [frameListLock unlock];
    
    
    // FIXME: When using dots in RFMap, every frame needs to have the dot positions updated by the current
    // azimuth and elevation. This is fine if the dots were created at the origin, but if you have a set
    // of dots created with an offset, you don't want to move them (again) to their offset (e.g., DotRFMap)
    
//    for (long d = 0; d < numDots; d++) {
//        dVertices[d].position.x += self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x;
//        dVertices[d].position.y += self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
//    }
    

    // Set up vertices for the stencil circle.  Note that the same vertex buffer is used for the setting and clearing
    // layers, so we only need to update that one
    LLPointVertex *rVertices = _vertices[kRadiusLayer][bufferIndex].contents;
    for (long element = 0; element < kNumCircleFanElements; element++) {
        rVertices[element * 3].position.x = self.azimuthDeg * pixelsPerDeg + self.viewOffsetPix.x; // dots center
        rVertices[element * 3].position.y = self.elevationDeg * pixelsPerDeg + self.viewOffsetPix.y;
        rVertices[element * 3].textureCoordinate.x = 0.0;
        rVertices[element * 3].textureCoordinate.y = 0.0;
        for (long offset = 1; offset < 3; offset++) {                    // vertices on radius
            float radians = (element + 2 - offset) * k2PI / kNumCircleFanElements;
            rVertices[element * 3 + offset].position.x =
                    (self.azimuthDeg + self.radiusDeg * cos(radians)) * pixelsPerDeg + self.viewOffsetPix.x;
            rVertices[element * 3 + offset].position.y =
                    (self.elevationDeg + self.radiusDeg * sin(radians)) * pixelsPerDeg + self.viewOffsetPix.y;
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
    LLVisualStimResponse response = [self makeFrameResponse];
    if (nextFrameToRender < 0) {
        return response;
    }
    if (response.state & kStimSequenceDone) {               // if we've reached the off frame, disable and return
        self.enabled = NO;                                  // don't increment frameCounter after disabling
        lastFramePrepared = nextFrameToRender = -1;
        [self restore];
        response.state &= ~kStimSequenceDone;               // strip out the sequence done flag
        return response;
    }
    [renderLock lock];                                      // must not render during a disable
    if (nextFrameToRender == self.frameCounter) {
        if (nextFrameToRender == self.firstStepFrame) {
// FIXME: Need to get LLRandomDots working with StimSequences
            response.stimulus = self;
            response.state |= kStimChangeStart;
        }
        for (long layer = kFirstLayer; layer < kDotsLayers; layer++) {
            [renderEncoder setStencilReferenceValue:0xff];
            [renderEncoder setDepthStencilState:depthStencilState[layer]];
            [renderEncoder setRenderPipelineState:_pipelineState[layer]];
            [renderEncoder setVertexBuffer:_vertices[layer][numBuffersSent % kMaxBuffersInFlight]
                                        offset:0 atIndex:LLVertexInputIndexVertices];
            [renderEncoder setFragmentTexture:_texture[layer][numBuffersSent % kMaxBuffersInFlight]
                                        atIndex:LLTextureIndexBaseColor];
            switch (layer) {
                case kRadiusLayer:
                case kClearStencilLayer:
                    [renderEncoder drawPrimitives:MTLPrimitiveTypeTriangle vertexStart:0
                                        vertexCount:kNumCircleVertices];
                    break;
                case kDotsLayer:
                    [renderEncoder drawPrimitives:MTLPrimitiveTypePoint vertexStart:0 vertexCount:numDots];
                   break;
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

- (void)restore;
{
    [self setDotData:baseDots];
}

- (void)runSettingsDialog;
{
    NSArray *theArray;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLRandomDots" owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Random Dots", bindingName];
        }
        self.eccTextField.stringValue = [NSString stringWithFormat:@"Eccenticity %.1f°",
                            sqrt(self.azimuthDeg * self.azimuthDeg + self.elevationDeg * self.elevationDeg)];
        self.lifeTextField.stringValue =
                            [NSString stringWithFormat:@"Dot Life %.1f ms", self.lifeFrames * 1000 / frameRateHz];
        self.versionTextField.stringValue = [NSString stringWithFormat:@"Random Dots Version %ld", self.version];
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setAntialias:(BOOL)newState {

    antialias = newState;
    [self updateIntegerDefault:antialias key:kLLAntialiasKey];
}

- (void)setAzimuthDeg:(float)newAzimuth;
{
    if (newAzimuth != _azimuthDeg) {
        _azimuthDeg = newAzimuth;
        self.eccTextField.stringValue = [NSString stringWithFormat:@"Eccenticity %.1f°",
                            sqrt(self.azimuthDeg * self.azimuthDeg + self.elevationDeg * self.elevationDeg)];
        [self updateFloatDefault:self.azimuthDeg key:kLLAzimuthDegKey];
        [self makeMovieFrames:frameList.count];
    }
}

- (void)setAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
{
    BOOL dirty = NO;

    if (newAzimuthDeg != self.azimuthDeg) {
        dirty = YES;
        _azimuthDeg = newAzimuthDeg;
        [self updateFloatDefault:self.azimuthDeg key:kLLAzimuthDegKey];
    }
    if (newElevationDeg != self.elevationDeg) {
        dirty = YES;
        _elevationDeg = newElevationDeg;
        [self updateFloatDefault:self.elevationDeg key:kLLElevationDegKey];
    }
    if (dirty) {
        self.eccTextField.stringValue = [NSString stringWithFormat:@"Eccenticity %.1f°",
                            sqrt(self.azimuthDeg * self.azimuthDeg + self.elevationDeg * self.elevationDeg)];
        [self makeMovieFrames:frameList.count];
    }
}

- (void)setBackgroundColorRed:(float)red green:(float)green blue:(float)blue;
{
    [self setBackOnRed:red green:green blue:blue];
}

- (void)setCoherence:(float)newCoherence;
{
    _coherence = MAX(0, MIN(newCoherence, 1.0));
    [self updateFloatDefault:_coherence key:kLLCoherenceKey];
}

- (void)setDotColorRed:(float)red green:(float)green blue:(float)blue;
{
    [self setForeOnRed:red green:green blue:blue];
}

- (void)setDotData:(RandomDots)d;
{
    [self setAntialias:d.antialias];
    [self setLifeFrames:d.lifeFrames];    
    [self setRandomSeed:d.randomSeed];
    self.version = d.version;
    [self setAzimuthDeg:d.azimuthDeg];
    [self setCoherence:d.coherence];
    [self setDirectionDeg:d.directionDeg];
    [self setDotContrast:d.dotContrast];
    [self setDotDiameterDeg:d.dotDiameterDeg];
    [self setElevationDeg:d.elevationDeg];
    [self setKdlPhiDeg:d.kdlPhiDeg];
    [self setKdlThetaDeg:d.kdlThetaDeg];
    [self setRadiusDeg:d.radiusDeg];
    [self setSpeedDPS:d.speedDPS];
    [self setForeOnRed:d.dotColor.red green:d.dotColor.green blue:d.dotColor.blue];
    [self setBackOnRed:d.backgroundColor.red green:d.backgroundColor.green blue:d.backgroundColor.blue];
}

- (void)setDotDiameterDeg:(float)newDotDiameter {

    _dotDiameterDeg = newDotDiameter;
    [self updateFloatDefault:_dotDiameterDeg key:kLLDotDiameterDegKey];
}

- (void)setDensity:(float)newDensity;
{
    _density = newDensity;
    [self updateFloatDefault:_density key:kLLDensityKey];
}

- (void)setElevationDeg:(float)newElevationDeg;
{
    if (newElevationDeg != self.elevationDeg) {
        _elevationDeg = newElevationDeg;
        self.eccTextField.stringValue = [NSString stringWithFormat:@"Eccenticity %.1f°",
                            sqrt(self.azimuthDeg * self.azimuthDeg + self.elevationDeg * self.elevationDeg)];
        [self updateFloatDefault:self.elevationDeg key:kLLElevationDegKey];
        [self makeMovieFrames:frameList.count];
    }
}

- (void)setForeColor:(NSColor *)newColor;
{
    [self directSetForeColor:newColor];
    [super setForeColor:newColor];
}

- (void)setLifeFrames:(long)newLife;
{
    _lifeFrames = newLife;
    [self updateIntegerDefault:_lifeFrames key:kLLLifeFramesKey];
    self.lifeTextField.stringValue =
                        [NSString stringWithFormat:@"Dot Life %.1f ms", self.lifeFrames * 1000 / frameRateHz];
}

- (void)setRandomSeed:(long)newSeed;
{
    _randomSeed = newSeed;
    [self updateIntegerDefault:_randomSeed key:kLLRandomSeedKey];
}

- (void)setSpeedDPS:(float)newSpeed;
{
    _speedDPS = newSpeed;
    [self updateFloatDefault:_speedDPS key:kLLSpeedDPSKey];
}

- (void)store;
{
    baseDots.version = self.version;
    [self loadDots:&baseDots];
}

- (void)viewOriginChanged:(NSNotification *)notification;
{
    [super viewOriginChanged:notification];
}

@end

// Copyright 1992, 1993
//      The Regents of the University of California.  All rights reserved.
//
// Redistribution and use in source and binary forms, with or without
// modification, are permitted provided that the following conditions
// are met:
// 1. Redistributions of source code must retain the above copyright
//    notice, this list of conditions and the following disclaimer.
// 2. Redistributions in binary form must reproduce the above copyright
//    notice, this list of conditions and the following disclaimer in the
//    documentation and/or other materials provided with the distribution.
// 4. Neither the name of the University nor the names of its contributors
//    may be used to endorse or promote products derived from this software
//    without specific prior written permission.
//
// THIS SOFTWARE IS PROVIDED BY THE REGENTS AND CONTRIBUTORS ``AS IS'' AND
// ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
// IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE
// ARE DISCLAIMED.  IN NO EVENT SHALL THE REGENTS OR CONTRIBUTORS BE LIABLE
// FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
// DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS
// OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
// HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT
// LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY
// OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF
// SUCH DAMAGE.
//
//      @(#)random.c    8.1 (Berkeley) 6/10/93
//
  
#define NSHUFF 50                        // to drop some "seed -> 1st value" linearity

static u_long randseed = 937186357;        // after srandom(1), NSHUFF counted

u_long LLGetRandomSeed(void) {

    return(randseed);
}

void LLSeedRandom(u_long seed) {

    int i;

    randseed = seed;
    for (i = 0; i < NSHUFF; i++) {
        LLRandom();
    }
}

// Pseudo-random number generator.  The result is uniform on [0, 2^31 - 1].

u_long LLRandom(void) {

    register long x, hi, lo, t;

// Compute x[n + 1] = (7^5 * x[n]) mod (2^31 - 1).
// From "Random number generators: good ones are hard to find",
// Park and Miller, Communications of the ACM, vol. 31, no. 10,
// October 1988, p. 1195.

// Can't be initialized with 0, so use another value.

    if ((x = randseed) == 0) {
        x = 123459876;
    }
    hi = x / 127773;
    lo = x % 127773;
    t = 16807 * lo - 2836 * hi;
    if (t < 0) {
        t += 0x7fffffff;
    }
    randseed = t;
    return (t);
}
