//
// LLRDK.m
// Random dots base class
//
// Copyright 2004-2026. All rights reserved.

// There are some LLVisualStimulus parameters that aren't relevant to random dots.  For example, contrast isn't
// relevant because we don't vary contrast dynamically

#import <Lablib/LLRDK.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLMathUtil.h>

@interface LLRDK()

@property (retain) IBOutlet NSTextField *lifeTextField;
@property (retain) IBOutlet NSTextField *eccTextField;
@property (strong, retain) NSArray *RDKLayerNames;
@property (retain) IBOutlet NSTextField *versionTextField;
@property long vertexBufferLengthDots;

@end

@implementation LLRDK
{
}

+ (NSString *)RDKNibName;                                  // string for accessing subclass nib files
{
    return nil;
}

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

- (void)directSetRandomSeed:(long)newSeed;
{
    _randomSeed = newSeed;
}

- (void)directSetSpeedDPS:(float)newSpeed;
{
    _speedDPS = newSpeed;
}

- (RDKData *)dotsData;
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

    if ((self = [super init]) == nil) {
        return nil;
    }
    _stimName = @"RDK";                                    // keys different from other LLVisualStimuli
    _RDKLayerNames = [NSArray arrayWithObjects:@"Set/Clear Stencil", @"Dots", @"", @"(not used)", nil];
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
    _rangeDeg = 0.0;
    _dotDiameterDeg = 0.1;
    _directionDeg = 0;
    _radiusDeg = 1.5;
    _density = 15.0;
    _speedDPS = 1.0;
    _lifeFrames = 30;
    
    // Create the vertex buffers.  The buffers needed for setting and clearing the stencil layer are identical.
    // We save some time and memory by using the same buffer for both
    numRDKDots = 100;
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
                                _RDKLayerNames[layerIndex], (unsigned long)bufferIndex];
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
        dsDesc.label = [NSString stringWithFormat:@"LLRDK MTLDepthStencilState %@", _RDKLayerNames[layer]];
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
        pipelineStateDescriptor.label = [NSString stringWithFormat:@"Pipeline for %@", _RDKLayerNames[layer]];
        pipelineStateDescriptor.colorAttachments[0].blendingEnabled = (layer != kRadiusLayer);
        pipelineStateDescriptor.fragmentFunction = clampfragmentFunction;
        _pipelineState[layer] = [params.stimView.device newRenderPipelineStateWithDescriptor:pipelineStateDescriptor error:&error];
        if (!_pipelineState[layer]) {
            NSLog(@"Failed to created pipeline state, error %@", error);
        }
    }
    return self;
}

// Load a random dot structure with the current settings
- (void)loadDots:(RDKData *)pDots;
{
    if (pDots->version != self.version) {
        return;
    }
    pDots->antialias = antialias;
    pDots->lifeFrames = self.lifeFrames;
    pDots->randomSeed = self.randomSeed;
    pDots->azimuthDeg = self.azimuthDeg;
    pDots->coherence = _coherence;
    pDots->density = self.density;
    pDots->directionDeg = self.directionDeg;
    pDots->dotContrast = self.dotContrast;
    pDots->dotDiameterDeg = self.dotDiameterDeg;
    pDots->elevationDeg = self.elevationDeg;
    pDots->kdlPhiDeg = self.kdlPhiDeg;
    pDots->kdlThetaDeg = self.kdlThetaDeg;
    pDots->radiusDeg = self.radiusDeg;
    pDots->rangeDeg = _rangeDeg;
    pDots->speedDPS = self.speedDPS;
    pDots->type = _type;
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

- (void)makeDot:(LLPointVertex *)pVertex descriptor:(DotDesc *)pDotDesc fieldWidthDeg:(float)fieldWidthDeg
                                                                        coherent:(BOOL)coherent age:(long)age;
{
}

- (void)makeDotVertexBuffers;
{
    if (numRDKDots > _vertexBufferLengthDots) {
        for (long bufferIndex = 0; bufferIndex < kMaxBuffersInFlight; bufferIndex++) {
            _vertices[kDotsLayer][bufferIndex] = [_device newBufferWithLength:numRDKDots * sizeof(LLPointVertex)
                                                    options:MTLResourceStorageModeShared];
            _vertices[kDotsLayer][bufferIndex].label = [NSString stringWithFormat:@"Vertex Buffer %@ %lu",
                                                        _RDKLayerNames[kDotsLayer], (unsigned long)bufferIndex];
        }
        _vertexBufferLengthDots = numRDKDots;
    }
}

- (void)makeMovie:(long)durationMS;
{
    [self makeMovieFrames:(durationMS / 1000.0 * frameRateHz)];
}

// Make a random dot movie based on current settings in the structure dots and info in the array dotsFunction.
// After the movie is made, the randomSeed in dots should be updated.
- (void)makeMovieFrames:(long)frames;
{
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
              bindingName, _stimName, self, lastFramePrepared, frameToPrepare);
    }
    if (stimSeqFrame >= frameList.count) {
        NSLog(@"%@ %@ (%p): prepareNextFrame error: Frame %ld of %ld requested. Reverting to frame 0",
              bindingName, _stimName, self, stimSeqFrame + 1, frameList.count);
        stimSeqFrame = 0;
    }
    NSData *frameData = frameList[stimSeqFrame];
    long bufferIndex = numBuffersPrepared % kMaxBuffersInFlight;    // index of buffer to load
    [self makeDotVertexBuffers];                                    // make sure vertex buffers are big enough
    [frameData getBytes:_vertices[kDotsLayer][bufferIndex].contents length:numRDKDots * sizeof(LLPointVertex)];
    [frameListLock unlock];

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
        if (nextFrameToRender == _firstStepFrame) {
            response.stimulus = self;
            response.state |= kStimChangeStart;
        }
        if (alphaByFrame != nil &&  [alphaByFrame[nextFrameToRender] floatValue] >= 0 &&
                                    [alphaByFrame[nextFrameToRender] floatValue] <= 1) {
            [self directSetForeColor:
                        [self.foreColor colorWithAlphaComponent:[alphaByFrame[nextFrameToRender] floatValue]]];
        }
        for (long layer = kFirstLayer; layer < kDotsLayers; layer++) {
            [renderEncoder setStencilReferenceValue:0xff];
            [renderEncoder setDepthStencilState:depthStencilState[layer]];
            [renderEncoder setRenderPipelineState:_pipelineState[layer]];
            if (self.verbose > 2) {
                NSLog(@"LLRDK setting vertex buffer to %p", _vertices[layer][numBuffersSent % kMaxBuffersInFlight]);
            }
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
                    if (self.verbose > 2) {
                        NSLog(@"LLRDK renderUsingEncoder frame %ld drawing %ld dots", self.frameCounter, numRDKDots);
                    }
                    [renderEncoder drawPrimitives:MTLPrimitiveTypePoint vertexStart:0 vertexCount:numRDKDots];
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
        [[NSBundle bundleForClass:[self class]] loadNibNamed:self.class.RDKNibName owner:self topLevelObjects:&theArray];
        topLevelObjects = theArray;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ RDK", bindingName];
        }
        self.eccTextField.stringValue = [NSString stringWithFormat:@"Eccenticity %.1f°",
                            sqrt(self.azimuthDeg * self.azimuthDeg + self.elevationDeg * self.elevationDeg)];
        self.versionTextField.stringValue = [NSString stringWithFormat:@"RDK Version %ld", self.version];
        if (self.lifeFrames > 0) {
            self.lifeTextField.stringValue =
            [NSString stringWithFormat:@"Dot Life %.1f ms", self.lifeFrames * 1000 / frameRateHz];
        }
        else {
            self.lifeTextField.stringValue = @"Dot Life Infinite";
        }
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
        self.azimuthDeg = newAzimuthDeg;
        [self updateFloatDefault:self.azimuthDeg key:kLLAzimuthDegKey];
    }
    if (newElevationDeg != self.elevationDeg) {
        dirty = YES;
        self.elevationDeg = newElevationDeg;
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

- (void)setDotColorRed:(float)red green:(float)green blue:(float)blue;
{
    [self setForeOnRed:red green:green blue:blue];
}

- (void)setDotData:(RDKData)d;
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
    if (self.lifeFrames > 0) {
        self.lifeTextField.stringValue =
        [NSString stringWithFormat:@"Dot Life %.1f ms", self.lifeFrames * 1000 / frameRateHz];
    }
    else {
        self.lifeTextField.stringValue = @"Dot Life Infinite";
    }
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

