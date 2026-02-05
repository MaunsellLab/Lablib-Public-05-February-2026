//
// LLVisualStimulus.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

/* 
The LLVisualStimulus implements a complicated case of binding between instance variables, text fields in a settings
dialog, and NSUserDefaults.  The text fields in a setting dialog always wants to be bound to instance variables in 
LLVisualStimulus (their owner), and sometimes we want the instance variables to be bound to NSUserDefaults.  But the 
NSUserDefaults is optional, because we can't have all instances of an LLVisualStimulus bound to the same defaults. If 
the user specifies a prefix for the keys for NSUserDefaults, we activate binding to NSUserDefaults. (Note that the user
might choose to bind multiple instances of LLVisualStimuli to the same keys.) 

If we are bound to NSUserDefaults, the binding must be bi-directional, because the user might want to change the
LLVisualStimulus using either changes to the NSUserDefaults or using  a direct call to the LLVisualStimulus.  Because
the instance variables are bound to both the text fields and NSUserDefaults, there will be infinite loops if we don't
intervene.  A change at any point will lead to calls to -set*, which will generate further calls to -set*.  To prevent
this, we use a flag that causes -set* to do nothing if a -set* call is underway.  This is implements in -updateFloatDefault
for simplicity.

The binding with the textfields is implemented in the xib file.  Note that this binding is automatically
bi-directional.  Binding with NSUserDefaults is more complicated.  We use [self -bind...] to bind to NSUserDefaults.
This binding causes the instance variables to stay in synch with NSUserDefaults, but not the converse.  Keeping
NSUserDefaults synched (with changes from the textFields or -set*) is achieved by direct update calls (when they are not
prevented by the flag).
*/

#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLVisualStimParams.h>

#define kAtCompleteFrame         (offFrame >= 0 && self.frameCounter == offFrame - 1)
#define kAtOffFrame              (offFrame >= 0 && self.frameCounter == offFrame)
#define kAtOnFrame               (self.frameCounter == onFrame)
#define kBeyondOffFrame          (offFrame >= 0 && self.frameCounter > offFrame)

@interface LLVisualStimulus()

@property (strong) NSMutableArray *offFrames;
@property (strong) NSMutableArray *onFrames;
@property (nonatomic) NSMutableArray *stimParams;

@end

@implementation LLVisualStimulus
{
    float currentRandomPhase;
    vector_uchar4 radiusImage[kTextureImageSizePix][kTextureImageSizePix];      // image backing a circle texture
    BOOL  updateUnderway;
}

// The binding will simply fail if the keys have not been registered with user defaults.  We register all the
// prefixed-keys with user defaults before attempting to bind.

- (void)bindValuesToKeysWithPrefix:(NSString *)newPrefix;
{
    NSString *prefixedKey;
    NSUserDefaults *theDefaults = [NSUserDefaults standardUserDefaults];
    
    [self unbindValues];
    bindingName = [NSString stringWithFormat:@"%@%@", newPrefix, _stimName];
    for (NSString *key in keys) {
        prefixedKey = [LLTextUtil capitalize:key prefix:bindingName];
        if ([theDefaults objectForKey:prefixedKey] == nil) {
            [theDefaults setFloat:0.0 forKey:prefixedKey];
        }
        [self bind:key toObject:[NSUserDefaultsController sharedUserDefaultsController]
                withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedKey]
                options:(@{NSContinuouslyUpdatesValueBindingOption:@YES})];
    }
    prefixedKey = [LLTextUtil capitalize:kLLForeColorKey prefix:bindingName];
    [self bind:kLLForeColorKey toObject:[NSUserDefaultsController sharedUserDefaultsController]
                withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedKey]
                options:@{@"NSValueTransformerName":@"DataToColorTransformer",
                NSNullPlaceholderBindingOption:[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0]}];
    prefixedKey = [LLTextUtil capitalize:kLLBackColorKey prefix:bindingName];
    [self bind:kLLBackColorKey toObject:[NSUserDefaultsController sharedUserDefaultsController]
                withKeyPath:[NSString stringWithFormat:@"values.%@", prefixedKey]
                options:@{@"NSValueTransformerName":@"DataToColorTransformer",
                NSNullPlaceholderBindingOption:[NSColor colorWithCalibratedRed:0.0 green:0.0 blue:0.0 alpha:1.0]}];
}

// If we have had values bound to key words, we need to clean up all those bindings.
// -unbindValues will also do the job of releasing the bindingName, so we don't nee
// to do that here.
- (void)dealloc;
{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self unbindValues];
}

// The metal library made from the .metal shader file will be included in the resources of the Lablib framework.
// Unfortunately, apps only look in their main bundles for metal library.  So we need a method to load the metal
// library from the Lablib bundle.
- (id<MTLLibrary>)defaultMetalLibraryForDevice:(id<MTLDevice>)device;
{
    NSError *error = nil;
    NSBundle *frameworkBundle = [NSBundle bundleForClass:[LLVisualStimulus class]];
    NSString *libPath = [frameworkBundle pathForResource:@"default" ofType:@"metallib"];
    NSURL *libURL = [NSURL fileURLWithPath:libPath isDirectory:NO];
    id<MTLLibrary> library = [device newLibraryWithURL:libURL error:&error];
    return library;
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"%@ (%p) enabled %d on: %ld off: %ld azi: %.1f ele: %.1f rad: %.1f dir: %.1f",
            self.className, self, self.enabled, self.onFrame, self.offFrame, self.azimuthDeg, self.elevationDeg,
            self.radiusDeg, self.directionDeg];
}

// We need this to adhere to the LLVisualStimulus protocol, but return zero because we have no direction

- (void)directSetAzimuthDeg:(float)aziDeg elevationDeg:(float)eleDeg;
{
    _azimuthDeg = aziDeg;
    _elevationDeg = eleDeg;
}

- (void)directSetBackColor:(NSColor *)newColor;
{
    _backColor = newColor;
}

- (void)directSetContrast:(float)newContrast;
{
    float limit = (self.achromatic) ? 1.0 : 1.0 / sqrt(2.0);

    _contrast = self.currentContrast = MAX(MIN(newContrast, limit), -limit);
}

- (void)directSetContrast0:(float)newContrast;
{
    float limit = (self.achromatic) ? 1.0 : 1.0 / sqrt(2.0);

    _contrast0 = self.currentContrast0 = MAX(MIN(newContrast, limit), -limit);
}

- (void)directSetContrast1:(float)newContrast;
{
    float limit = (self.achromatic) ? 1.0 : 1.0 / sqrt(2.0);

    _contrast1 = self.currentContrast1 = MAX(MIN(newContrast, limit), -limit);
}

- (void)directSetDirectionDeg:(float)newDirection;
{
    while (newDirection < 0) {                            // direction must be positive
        newDirection += 360.0;
    }
    _directionDeg = self.currentDirectionDeg = newDirection;
}

- (void)directSetDirectionDeg0:(float)newDirection;
{
    while (newDirection < 0) {                            // direction must be positive
        newDirection += 360.0;
    }
    _directionDeg0 = self.currentDirectionDeg0 = newDirection;
}

- (void)directSetDirectionDeg1:(float)newDirection;
{
    while (newDirection < 0) {                            // direction must be positive
        newDirection += 360.0;
    }
    _directionDeg1 = self.currentDirectionDeg1 = newDirection;
}

- (void)directSetForeColor:(NSColor *)newColor;
{
    _foreColor = newColor;
}

- (void)directSetFrameParameters:(FrameParamType)paramType frameNumber:(NSNumber *)frameNumber;
{
    long  frame, *pTempModParam;
    float framesPerHalfCycle, tempFreqHz, tempModulation, tempPhaseDeg, newContrast;
    float currentPhase = 0;
    float *pDirectionDeg, *pKDLThetaDeg, *pKDLPhiDeg, *pSpatialPhaseDeg;

    if (frameRateHz <= 0.0) {                                   // can't modulate if there's not frame rate
        return;
    }
    // Set up variables for dynamic updates, depending on which parameter types we are handling.  Additionally,
    // we force all dynamic variables to their base state, in case the dynamic variable has changed since the
    // last call
    switch (paramType) {
        case kGaborParam:
            self.currentContrast = self.contrast;
            self.currentDirectionDeg = self.directionDeg;
            self.currentKdlPhiDeg = self.kdlPhiDeg;
            self.currentKdlThetaDeg = self. kdlThetaDeg;
            self.currentSpatialPhaseDeg = self.spatialPhaseDeg;
            tempFreqHz = self.temporalFreqHz;
            tempModulation = self.temporalModulation;
            tempPhaseDeg = self.temporalPhaseDeg;
            pDirectionDeg = &_currentDirectionDeg;
            pKDLThetaDeg = &_currentKdlThetaDeg;
            pKDLPhiDeg = &_currentKdlPhiDeg;
            pSpatialPhaseDeg = &_currentSpatialPhaseDeg;
            pTempModParam = &_temporalModulationParam;
            break;
        case kPlaid0Param:
            self.currentContrast0 = self.contrast0;
            self.currentDirectionDeg0 = self.directionDeg0;
            self.currentKdlPhiDeg0 = self.kdlPhiDeg0;
            self.currentKdlThetaDeg0 = self.kdlThetaDeg0;
            self.currentSpatialPhaseDeg0 = self.spatialPhaseDeg0;
            tempFreqHz = self.temporalFreqHz0;
            tempModulation = self.temporalModulation0;
            tempPhaseDeg = self.temporalPhaseDeg0;
            pDirectionDeg = &_currentDirectionDeg0;
            pKDLThetaDeg = &_currentKdlThetaDeg0;
            pKDLPhiDeg = &_currentKdlPhiDeg0;
            pSpatialPhaseDeg = &_currentSpatialPhaseDeg0;
            pTempModParam = &_temporalModulationParam0;
            break;
        case kPlaid1Param:
            self.currentContrast1 = self.contrast1;
            self.currentDirectionDeg1 = self.directionDeg1;
            self.currentKdlPhiDeg1 = self.kdlPhiDeg1;
            self.currentKdlThetaDeg1 = self. kdlThetaDeg1;
            self.currentSpatialPhaseDeg1 = self.spatialPhaseDeg1;
            tempFreqHz = self.temporalFreqHz1;
            tempModulation = self.temporalModulation1;
            tempPhaseDeg = self.temporalPhaseDeg1;
            pDirectionDeg = &_currentDirectionDeg1;
            pKDLThetaDeg = &_currentKdlThetaDeg1;
            pKDLPhiDeg = &_currentKdlPhiDeg1;
            pSpatialPhaseDeg = &_currentSpatialPhaseDeg1;
            pTempModParam = &_temporalModulationParam1;
            break;
    }
    if (tempFreqHz <= 0.0) {
        return;
    }
    frame = frameNumber.longValue - self.onFrame;
    framesPerHalfCycle = frameRateHz / tempFreqHz / 2.0;
    switch ((int)tempModulation) {
        case kCounterPhase:
            newContrast = sin(frame / framesPerHalfCycle * kPI + tempPhaseDeg * kRadiansPerDeg);
            if (paramType == kGaborParam) {
                self.currentContrast = newContrast * self.contrast;
            }
            else if (paramType == kPlaid0Param) {
                self.currentContrast0 = newContrast * self.contrast0;

            }
            else if (paramType == kPlaid1Param) {
                self.currentContrast1 = newContrast * self.contrast1;
            }
            break;
        case kRandom:
            if ((frame % (long)ceil(framesPerHalfCycle)) == 0) {
                currentRandomPhase = rand() % 360;
            }
            currentPhase = currentRandomPhase;
            break;
        case kDrifting:
            currentPhase = tempPhaseDeg + frame / framesPerHalfCycle * 180.0;
            currentPhase -= floorl(currentPhase / 360.0) * 360.0;
            break;
    }
    if (tempModulation != kCounterPhase) {
        switch (*pTempModParam) {
            case kDirection:
                *pDirectionDeg = currentPhase;
                break;
            case kKdlTheta:
                *pKDLThetaDeg = currentPhase;
                break;
            case kKdlPhi:
                *pKDLPhiDeg = currentPhase;
                break;
            case kSPhase:
            default:
                *pSpatialPhaseDeg = currentPhase;
                break;
        }
    }
}

- (void)directSetRadiusDeg:(float)newRadius;
{
    _radiusDeg = newRadius;
}

- (void)directSetSigmaDeg:(float)newSigma;
{
    _sigmaDeg = newSigma;
}

- (void)directSetSpatialFreqCPD:(float)newSF;
{
    _spatialFreqCPD = newSF;
}

- (void)directSetSpatialFreqCPD0:(float)newSF;
{
    _spatialFreqCPD0 = newSF;
}

- (void)directSetSpatialFreqCPD1:(float)newSF;
{
    _spatialFreqCPD1 = newSF;
}

- (void)directSetSpatialPhaseDeg:(float)newSPhase;
{
    _spatialPhaseDeg = self.currentSpatialPhaseDeg = newSPhase;
}

- (void)directSetSpatialPhaseDeg0:(float)newSPhase;
{
    _spatialPhaseDeg0 = self.currentSpatialPhaseDeg0 = newSPhase;
}

- (void)directSetSpatialPhaseDeg1:(float)newSPhase;
{
    _spatialPhaseDeg1 = self.currentSpatialPhaseDeg0 = newSPhase;
}

- (void)directSetTemporalFreqHz:(float)newTF;
{
    _temporalFreqHz = newTF;
}

- (void)directSetTemporalFreqHz0:(float)newTF;
{
    _temporalFreqHz0 = newTF;
}

- (void)directSetTemporalFreqHz1:(float)newTF;
{
    _temporalFreqHz1 = newTF;
}

- (void)directSetTemporalPhaseDeg:(float)newTPhase;
{
    _temporalPhaseDeg = newTPhase;
}

- (void)directSetTemporalPhaseDeg0:(float)newTPhase;
{
    _temporalPhaseDeg0 = newTPhase;
}

- (void)directSetTemporalPhaseDeg1:(float)newTPhase;
{
    _temporalPhaseDeg1 = newTPhase;
}

// Handle any clean up that is needed in casess where the LLVisualStimController terminates a display sequenc.
// Thie method is called with the renderLock locked
- (void)endDisplay;
{
}

- (id)init;
{
    if ((self = [super init]) != nil) {
        _viewOffsetPix.x = _viewOffsetPix.y = _viewOffsetDeg.x = _viewOffsetDeg.y = 0.0;
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(viewOriginChanged:)
                    name:kViewOriginChangedNotification object:nil];
        keys = [[NSMutableArray alloc] initWithObjects:kLLAzimuthDegKey, kLLDirectionDegKey, kLLElevationDegKey,
                kLLKdlPhiDegKey, kLLKdlThetaDegKey, kLLRadiusDegKey, nil];

        // Create the fore and back colors, coercing them because they default to the simplest space that can hold them
        _foreColor = [[NSColor colorWithCalibratedRed:1.0 green:1.0 blue:1.0 alpha:1.0]
                     colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
        _backColor = [[NSColor colorWithCalibratedRed:0.5 green:0.5 blue:0.5 alpha:1.0]
                      colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
        _enabled = NO;
        _onFrames = _offFrames = nil;
        _frameCounter = numBuffersPrepared = numBuffersSent = numBuffersRendered = 0;
        nextFrameToRender = lastFramePrepared = _offFrame = _onFrame = -1;
        renderLock = [[NSLock alloc] init];
        renderLock = [[NSLock alloc] init];
    }
    return self;
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    return nil;
}

- (void)loadStimParams;
{
    if (self.verbose > 4) {
        NSLog(@"%@ loadStimParams", self.stimName);
    }
    if (self.stimParams.count == 0) {
        self.onFrame = -1;                  // flag the end of the stimulus sequence
    }
    else {
        LLVisualStimParams *stimParam = (LLVisualStimParams *)self.stimParams[0];
        [self.stimParams removeObjectAtIndex:0];
        if (!isnan(stimParam.onFrame)) {
            self.onFrame = stimParam.onFrame;
            if (self.verbose > 4) {
                NSLog(@"%@ loadStimParams set onFrame to %ld", self.stimName, self.onFrame);
            }
       }
        if (!isnan(stimParam.offFrame)) {
            self.offFrame = stimParam.offFrame;
        }
        if (!isnan(stimParam.azimuthDeg)) {
            _azimuthDeg = stimParam.azimuthDeg;
        }
        if (!isnan(stimParam.elevationDeg)) {
            _elevationDeg = stimParam.elevationDeg;
        }
        if (!isnan(stimParam.contrast)) {
            _contrast = stimParam.contrast;
        }
        if (!isnan(stimParam.directionDeg)) {
            _directionDeg = stimParam.directionDeg;
        }
        if (stimParam.foreColor != nil) {
            [self directSetForeColor:stimParam.foreColor];
       }
        if (!isnan(stimParam.sigmaDeg)) {
            _sigmaDeg = stimParam.sigmaDeg;
        }
        if (!isnan(stimParam.radiusDeg)) {
            _radiusDeg = stimParam.radiusDeg;
        }
        if (!isnan(stimParam.spatialPhaseDeg)) {
            _spatialPhaseDeg = stimParam.spatialPhaseDeg;
        }
        if (!isnan(stimParam.temporalFreqHz)) {
            _temporalFreqHz = stimParam.temporalFreqHz;
        }
        
        // Setting the offFrame to -1 at any point in a sequence terminates the sequence
        if (self.offFrame < 0) {
            self.stimParams = self.offFrames = self.onFrames = nil;
        }
    }
}

// Before makeFrameResponse returns a response it checks the stimulus sequence and performs any needed updating
- (LLVisualStimResponse)makeFrameResponse;
{
    LLVisualStimResponse stimResponse = {nil, 0};
    if (self.verbose > 5) {
        NSLog(@"%@ %@ (%p): makeFrameResponse now at %ld", bindingName, _stimName, self, self.frameCounter);
    }
    // We cannot make decisions based on self.onFrame and self.offFrame, because those might be advanced to the next
    // stimulus before we finish rendering the previous stimulus (particularly self.offFrame). Instead, we work
    // off of the lists of on and off frames: self.onFrames and self.offFrames
    long onFrame, offFrame;
    
    // 230325 the following was based on the condition self.offFrame < 0.  This seemed to be wrong, because
    // with a self.onFrame == 0, we are just asking for indefinite display.  Having on and off both less than 0
    // would allow indefinite display when the stimulus was enabled, but it would stop the posting of the kStimOn
    // event, which we will sometimes want. I'm making this note because it's possible that this change will
    // affect other code I'm not aware of.
    
    if (self.offFrames == nil) {               // no lists of onFrames or offFrames, use our property values
        offFrame = self.offFrame;
        onFrame = self.onFrame;
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): makeFrameResponse no self.offFrames set offFrame to %ld",
                  bindingName, _stimName, self, offFrame);
        }
    }
    else {                                          // use the lists of onFrames and offFrames
        long index = 0;
        do {
            offFrame = [self.offFrames[index++] longValue];
        } while (self.frameCounter > offFrame && index < self.offFrames.count);
        if (self.frameCounter < offFrame || index == self.offFrames.count) {
            index--;
        }
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): makeFrameResponse we have self.offFrames -- set offFrame to %ld",
                  bindingName, _stimName, self, offFrame);
        }
        onFrame = [self.onFrames[index] longValue];
    }
    // First check whether we have finished one stimulus presentation.  If so, we need to determine whether there
    // will be additional stimulus presentations
    if (kAtOffFrame || (kBeyondOffFrame && self.enabled)) {
        stimResponse.stimulus = self;
        stimResponse.state |= kStimOff;                 // record that we hit the off
        if ([self nextFrameToRender:self.frameCounter] < 0) {   // no more stimuli to draw?
            stimResponse.state |= kStimSequenceDone;
            self.enabled = NO;
            if (self.verbose > 2) {
                NSLog(@"%@ %@ (%p): makeFrameResponse disabling stimulus on frame %ld",
                      bindingName, _stimName, self, self.frameCounter);
            }
            return stimResponse;
        }
        if (self.debug) {
            NSLog(@"atOffFrame: frame %ld onFrame %ld offFrame %ld", self.frameCounter, onFrame, offFrame);
        }
    }
    if (kAtOnFrame) {
        stimResponse.stimulus = self;
        stimResponse.state |= kStimOn;
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): makeFrameResponse hit onFrame at %ld",
                  bindingName, _stimName, self, self.frameCounter);
        }
        if (self.debug) {
            NSLog(@"atOnFrame: frame %ld response %ld onFrame %ld offFrame %6.0f",
                  self.frameCounter, stimResponse.state, onFrame, (double)offFrame);
        }
    }
    if (kAtCompleteFrame) {
        stimResponse.stimulus = self;
        stimResponse.state |= kStimComplete;
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): makeFrameResponse complete frame at %ld",
                  bindingName, _stimName, self, self.frameCounter);
        }
        if (self.debug) {
            NSLog(@"kAtCompleteFrame: frame %ld response %ld onFrame %ld offFrame %ld",
                  self.frameCounter, stimResponse.state, onFrame, offFrame);
        }
    }
    if (self.verbose > 2 && stimResponse.state != 0) {
        NSLog(@"%@ %@ (%p): makeFrameResponse response for frame %ld is %ld, onFrame %ld offFrame %6.0f enabled %d",
              bindingName, _stimName, self, self.frameCounter, stimResponse.state, self.onFrame,
              (double)self.offFrame, self.enabled);
    }
   return stimResponse;
}

// Make the image for a circular texture. Used by visual stimuli that use a circular stencil to mask stimuli.
// These include LLGabor, LLPlaid and LLRDK.

- (void)makeRadiusImage;
{
    unsigned char value;
    long xside, yside, x, xc, y, halfWidthPix;
    float squared, radiusSquared;

    halfWidthPix = kTextureImageSizePix / 2;
    radiusSquared = halfWidthPix * halfWidthPix;
    for (x = 0; x < halfWidthPix; x++) {
        for (xside = -1; xside < 2; xside += 2) {
            xc = halfWidthPix + x * xside;
            for (y = 0; y < halfWidthPix; y++) {
                squared = x * x + y * y;
                for (yside = -1; yside < 2; yside += 2) {
                    value = (squared >= radiusSquared) ? 0x00 : 0xff;
                    radiusImage[xc][halfWidthPix + y * yside][3] = value;
                    radiusImage[xc][halfWidthPix + y * yside][0] = value;
                    radiusImage[xc][halfWidthPix + y * yside][1] = value;
                    radiusImage[xc][halfWidthPix + y * yside][2] = value;
                }
            }
        }
    }
    // make sure the edges do not draw
    value = 0x00;
    y = kTextureImageSizePix - 1;
    for (x = 0; x < kTextureImageSizePix; x++) {
        radiusImage[x][y][0] = radiusImage[x][y][1] = radiusImage[x][y][2] = value;
        radiusImage[x][y][3] = value;
    }
    x = kTextureImageSizePix - 1;
    for (y = 0; y < kTextureImageSizePix; y++) {
        radiusImage[x][y][0] = radiusImage[x][y][1] = radiusImage[x][y][2] = value;
        radiusImage[x][y][3] = value;
    }
}

- (simd_float3x3)makeRotationMatrix:(float)angleDeg xOffsetDeg:(float)xDeg yOffsetDeg:(float)yDeg;
{
    float angleRad = angleDeg * kRadiansPerDeg;
    float sinAngle = sin(angleRad);
    float cosAngle = cos(angleRad);

    simd_float3x3 rows = {
        simd_make_float3(cosAngle, sinAngle, 0),
        simd_make_float3(-sinAngle, cosAngle, 0),
        simd_make_float3(xDeg * pixelsPerDeg + self.viewOffsetPix.x, yDeg * pixelsPerDeg + self.viewOffsetPix.y, 1)
    };
    return rows;
}

- (LLVisualStimResponse)makeStimResponse;
{
    LLVisualStimResponse stimResponse = {nil, 0};

    if (self.verbose > 5) {
        NSLog(@"%@ %@ (%p): makeStimResponse now at %ld", bindingName, _stimName, self, self.frameCounter);
    }
    if (atOnFrame || atCompleteFrame || atOffFrame || (beyondOffFrame && self.enabled)) {
        stimResponse.stimulus = self;
        if (atOnFrame) {
            stimResponse.state |= kStimOn;
            if (self.verbose > 2) {
                NSLog(@"%@ %@ (%p): makeStimResponse onFrame at %ld", bindingName, _stimName, self, self.frameCounter);
            }
        }
        if (atCompleteFrame) {
            stimResponse.state |= kStimComplete;
            if (self.verbose > 2) {
                NSLog(@"%@ %@ (%p): makeStimResponse complete frame at %ld", bindingName, _stimName, self, self.frameCounter);
            }
        }
        if (atOffFrame || beyondOffFrame) {
            stimResponse.state |= kStimOff;                            // return kStimOff when off == on
            if (self.verbose > 2) {
                NSLog(@"LLVisualStimulus %@ %@ (%p): makeStimResponse hit off on frame %ld%@",
                      bindingName, _stimName, self, self.frameCounter,
                      (self.frameCounter == self.offFrame) ? @"":
                      [NSString stringWithFormat:@" (offFrame %ld)", self.offFrame]);
            }
        }
    }
    else if (self.verbose > 2) {
        NSLog(@"%@ %@ (%p): makeStimResponse nil response for frae %ld", bindingName, _stimName, self, self.frameCounter);
    }
    return stimResponse;
}

// Return the index for the next frame that should be prepared. Preparing means that the stimulus will eventually
// be rendered on the display. pStimFrame is used to report the frame relative to stimulus onset
- (long)nextFrameToPrepare:(long *)pStimFrame;
{
    long nextFrame;
    
    // At the first frame, so just return the onFrame.
    if (lastFramePrepared < 0) {
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): nextFrameToPrepare: first frame: lastFramePrepared %ld next %ld",
                  bindingName, _stimName, self, lastFramePrepared, self.onFrame);
        }
        *pStimFrame = 0;                                        // start of a stimulus in the sequence
        return self.onFrame;                                    // start of sequence, return the first on frame
    }
    // No stimulus list, so we just need to see where we are relative to the onFrame and offFrame
    if (self.stimParams == nil) {                               // no stimulus sequence
        nextFrame = (self.offFrame > self.onFrame && lastFramePrepared >= self.offFrame - 1) ? -1 : lastFramePrepared + 1;
        *pStimFrame = nextFrame - self.onFrame;                 // the frame relative to the presentation
        return nextFrame;
    }
    // We have a stimulus list, but are not yet at the offFrame. Just increment, and return that (or the onFrame).
    if (self.offFrame < self.onFrame || lastFramePrepared < self.offFrame - 1) { // next frame in this stimulus
        *pStimFrame = lastFramePrepared + 1 - self.onFrame;          // frame count within the current stimulus
        nextFrame = MAX(lastFramePrepared + 1, self.onFrame);
        return nextFrame;
    }
    // We've hit an offFrame. Check whether there are more stimuli in the sequence
    if (self.stimParams.count == 0) {                           // no stim left in sequence
        if (self.verbose > 2) {
            NSLog(@"%@ %@ (%p): nextFrameToPrepare: off frame: nothing left in stimParams",
                  bindingName, _stimName, self);
        }
        *pStimFrame = -1;
        return -1;
    }
    [self loadStimParams];                                      // advance to next stimulus
    nextFrame = self.onFrame;
    *pStimFrame = 0;
    if (self.verbose > 2) {
        NSLog(@"%@ %@ (%p): nextFrameToPrepare: did loadStimParams: onFrame %ld lastFramePrepared %ld",
              bindingName, _stimName, self, self.onFrame, lastFramePrepared);
    }
    return nextFrame;
}

// Return the index for the next frame that should be rendered.  Rendering doesn't ever change the onFrame and offFrame
// for the stimulus.  That is done by nextFrameToPrepare.  Because nextFrameToPrepare can advance those counters,
// we work off of self.onFrames and self.offFrames for determining the next frame to render.
- (long)nextFrameToRender:(long)lastPrepared;
{
    // At the first frame, initialize and return the onFrame.
    if (lastPrepared < 0) {
        return self.onFrame;                                    // start of sequence, return the first on frame
    }
    if (self.stimParams == nil) {                               // no stimulus sequence, just use on and off frames
        long nextFrame = (self.offFrame > self.onFrame && lastPrepared + 1 >= self.offFrame) ? -1 : lastPrepared + 1;
        return nextFrame;
    }
    // If we have a stimulus list, we need to do some processing.  We can't use self.onFrame and self.offFrame,
    // because they might have been advanced to the limits of the next stimulus in the sequence (by prepareNextFrame).
    // Instead, we need to use the lists of on and off times that we stored when in setStimSequence
    long index = 0;
    long nextFrame = -1;
    do {
        if (lastPrepared < [self.onFrames[index] longValue]) {
            nextFrame = [self.onFrames[index] longValue];
            break;
        }
        if (lastPrepared < [self.offFrames[index] longValue] - 1) {
            nextFrame = lastPrepared + 1;
            break;
        }
    } while (self.onFrames.count > ++index);
    return nextFrame;
}

- (void)offAtNextFrame;
{
    if (!self.enabled) {
        return;
    }
    [renderLock lock];
    self.offFrame = self.frameCounter;
    [renderLock unlock];
}

// If the on and off frames need to be offset (to accommodate a photodiode stimulus, this method will take
// care of setting either the stimOn and stimOff values, or going through the stim sequences changing all the
// upcoming frame offsets

- (void)offsetFrames:(long)frameOffset;
{
    if (self.stimParams.count == 0) {
        self.onFrame += frameOffset;
        self.offFrame += frameOffset;
    }
    else {
        NSMutableArray *offsetOnFrames = [[NSMutableArray alloc] init];
        for (NSNumber *frame in self.onFrames) {
            [offsetOnFrames addObject:[NSNumber numberWithLong:[frame longValue] + frameOffset]];
        }
        self.onFrames = offsetOnFrames;
        NSMutableArray *offsetOffFrames = [[NSMutableArray alloc] init];
        for (NSNumber *frame in self.offFrames) {
            [offsetOffFrames addObject:[NSNumber numberWithLong:[frame longValue] + frameOffset]];
        }
        self.offFrames = offsetOffFrames;
    }
}

- (void)prepareNextFrame;
{
}

- (void)removeKeyFromBinding:(NSString *)key;
{
    long index = [keys indexOfObject:key];
    if (index == NSNotFound) {
        NSLog(@"LLVisualStimulus: removeKeyFromBinding failed to find key %@ in keys", key);
    }
    else {
        [self unbindValues];
        [keys removeObjectAtIndex:index];
    }
}

- (void)removeKeysFromBinding:(NSArray *)removeKeys;
{
    for (NSString *key in removeKeys) {
        [self removeKeyFromBinding:key];
    }
}

- (void)renderingCompleted;
{
}

- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
{
    self.enabled = NO;
    LLVisualStimResponse response = {nil, 0};
    return response;
}

- (void)resetCounters;
{
    [self resetCountersWithFrameOffset:0L];
}

- (void)resetCountersWithFrameOffset:(long)frameOffset;
{
    [renderLock lock];
    self.frameCounter = frameOffset;
    self.onFrame += frameOffset;
    self.offFrame += frameOffset;
    if (self.verbose > 3) {
        NSLog(@"%@ %@ (%p) reset from: frameCounter %ld, nextRender %ld, lastPrepared %ld",
              bindingName, _stimName, self, self.frameCounter, nextFrameToRender, lastFramePrepared);
    }
    else if (self.verbose > 2) {
        NSLog(@"LLVisualStimulus: %@ %@ (%p) resetCountersWithFrameOffset set frameCounter to %ld, offFrame %.0f",
              bindingName, _stimName, self, frameOffset, (double)self.offFrame);
    }
    lastFramePrepared = self.onFrame - 1;
    nextFrameToRender = self.onFrame;          // none prepared, we're doing the first frame
    numBuffersPrepared = numBuffersSent = numBuffersRendered = 0;
    [renderLock unlock];
}

- (void)rotateDirDeg:(float)deltaDeg;
{
    float absDeltaDeg = fabs(deltaDeg);
    float rotatedDirDeg = (((long)(self.directionDeg / absDeltaDeg)) * absDeltaDeg + deltaDeg);
    while (rotatedDirDeg >= 360.0) {
        rotatedDirDeg -= 360.0;
    }
    while (self.directionDeg < 0.0) {
        rotatedDirDeg += 360.0;
    }
    self.directionDeg = rotatedDirDeg;
}


- (void)runSettingsDialog;
{
    NSArray *topLevel;

    if (dialogWindow == nil) {
        [[NSBundle bundleForClass:[self class]] loadNibNamed:@"LLVisualStimulus"
                                        owner:self topLevelObjects:&topLevel];
        topLevelObjects = topLevel;
        if (bindingName != nil) {
            dialogWindow.title = [NSString stringWithFormat:@"%@ Visual Stimulus", bindingName];
        }
    }
    [dialogWindow makeKeyAndOrderFront:self];
}

- (void)setAchromatic:(BOOL)newState;
{
    static float oldKdlThetaDeg;
    static float oldKdlPhiDeg;

    if (newState & !self.achromatic) {
        _achromatic = newState;
        oldKdlThetaDeg = self.kdlThetaDeg;
        oldKdlPhiDeg = self.kdlPhiDeg;
        [self setKdlThetaDeg:90.0];
        [self setKdlPhiDeg:0.0];
        self.contrast = MIN(1.0, self.contrast * sqrt(2.0));
        [self updateIntegerDefault:self.achromatic key:kLLAchromaticKey];
    }
    else if (!newState && self.achromatic) {
        _achromatic = newState;
        [self setKdlThetaDeg:oldKdlThetaDeg];
        [self setKdlPhiDeg:oldKdlPhiDeg];
        [self setContrast:MIN(_contrast, 1.0 / sqrt(2.0))];
        [self updateIntegerDefault:self.achromatic key:kLLAchromaticKey];
    }
}

- (void)setAzimuthDeg:(float)azimuth;
{
    _azimuthDeg = azimuth;
    [self updateFloatDefault:_azimuthDeg key:kLLAzimuthDegKey];
}

- (void)setAzimuthDeg:(float)aziDeg elevationDeg:(float)eleDeg;
{
    [self setAzimuthDeg:aziDeg];
    [self setElevationDeg:eleDeg];
}

// Do not synthesize _backColor in subclasses, or you will create setter/accessers that will preempt those in
// LLVisualStimuli. If you create a setter that doesn't handle NSUserDefaults, you should call super from that
// setter.

- (void)setBackColor:(NSColor *)newColor;
{
    _backColor = [newColor colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
   if (bindingName != nil) {
        NSError *error;
        [[NSUserDefaults standardUserDefaults] setObject:[NSKeyedArchiver archivedDataWithRootObject:_backColor
            requiringSecureCoding:YES error:&error]
            forKey:[LLTextUtil capitalize:kLLBackColorKey prefix:bindingName]];
    }
}

- (void)setBackOnRed:(float)red green:(float)green blue:(float)blue;
{
    [self setBackColor:[NSColor colorWithCalibratedRed:red green:green blue:blue alpha:1.0]];
}

- (void)setContrast:(float)newContrast;
{
    [self directSetContrast:newContrast];
    [self updateFloatDefault:_contrast key:kLLContrastKey];
}

- (void)setContrast0:(float)newContrast;
{
    [self directSetContrast0:newContrast];
    [self updateFloatDefault:self.contrast0 key:kLLContrast0Key];
}

- (void)setContrast1:(float)newContrast;
{
    [self directSetContrast1:newContrast];
    [self updateFloatDefault:self.contrast1 key:kLLContrast1Key];
}

- (void)setDirectionDeg:(float)newDirection;
{
    [self directSetDirectionDeg:newDirection];
    [self updateFloatDefault:_directionDeg key:kLLDirectionDegKey];
}

- (void)setDirectionDeg0:(float)newDirection;
{
    [self directSetDirectionDeg0:newDirection];
    [self updateFloatDefault:_directionDeg0 key:kLLDirectionDeg0Key];
}

- (void)setDirectionDeg1:(float)newDirection;
{
    [self directSetDirectionDeg1:newDirection];
    [self updateFloatDefault:_directionDeg1 key:kLLDirectionDeg1Key];
}

- (void)setDisplays:(LLDisplays *)newDisplays displayIndex:(long)index;
{
    displays = newDisplays;
    displayIndex = index;
}

- (void)setDisplayUnits:(long)newUnits;
{
    _displayUnits = newUnits;
    [self updateIntegerDefault:_displayUnits key:kLLDisplayUnitsKey];
}

- (void)setElevationDeg:(float)elevation;
{
    _elevationDeg = elevation;
    [self updateFloatDefault:_elevationDeg key:kLLElevationDegKey];
}

// Do not synthesize _foreColor in subclasses, or you will create setter/accessers that will preempt those in
// LLVisualStimuli.  If you create a setter that doesn't handle NSUserDefaults, you should call super from that
// setter.

- (void)setForeColor:(NSColor *)newColor;
{
    _foreColor = [newColor colorUsingColorSpace:[NSColorSpace deviceRGBColorSpace]];
    if (bindingName != nil) {
        NSError *error;
        [[NSUserDefaults standardUserDefaults] setObject:[NSKeyedArchiver
              archivedDataWithRootObject:_foreColor requiringSecureCoding:YES error:&error]
              forKey:[LLTextUtil capitalize:kLLForeColorKey prefix:bindingName]];
    }
}

- (void)setForeOnRed:(float)red green:(float)green blue:(float)blue;
{
    [self setForeColor:[NSColor colorWithCalibratedRed:red green:green blue:blue alpha:1.0]];
}

- (void)setGridSpacingDeg:(float)newSpacing;
{
    _gridSpacingDeg = newSpacing;
    [self updateFloatDefault:_gridSpacingDeg key:kLLGridSpacingDegKey];
}

- (void)setKdlThetaDeg:(float)newKdltheta;
{
    _kdlThetaDeg = self.currentKdlThetaDeg = newKdltheta;
    [self updateFloatDefault:_kdlThetaDeg key:kLLKdlThetaDegKey];
}

- (void)setKdlPhiDeg:(float)newKdlphi;
{
    _kdlPhiDeg = self.currentKdlPhiDeg = newKdlphi;
    [self updateFloatDefault:_kdlPhiDeg key:kLLKdlPhiDegKey];
}

- (void)setInnerRadiusDeg:(float)newRadius;
{
    _innerRadiusDeg = newRadius;
    [self updateFloatDefault:_innerRadiusDeg key:kLLInnerRadiusDegKey];
}

- (void)setLengthDeg:(float)length;
{
    _lengthDeg = length;
    [self updateFloatDefault:_lengthDeg key:kLLLengthDegKey];
}

- (void)setOuterRadiusDeg:(float)newRadius;
{
    _outerRadiusDeg = newRadius;
    [self updateFloatDefault:_outerRadiusDeg key:kLLOuterRadiusDegKey];
}

- (void)setRadiusDeg:(float)newRadius;
{
    _radiusDeg = newRadius;
    [self updateFloatDefault:_radiusDeg key:kLLRadiusDegKey];
}

- (void)setSigmaDeg:(float)newSigma;
{
    _sigmaDeg = newSigma;
    [self updateFloatDefault:_sigmaDeg key:kLLSigmaDegKey];
}

- (void)setShape:(long)newShape;
{
    _shape = newShape;
    [self updateIntegerDefault:_shape key:kLLShapeKey];
}

- (void)setSpatialFreqCPD:(float)newSF;
{
    _spatialFreqCPD = newSF;
    [self updateFloatDefault:_spatialFreqCPD key:kLLSpatialFreqCPDKey];
}

- (void)setSpatialFreqCPD0:(float)newSF;
{
    _spatialFreqCPD0 = newSF;
    [self updateFloatDefault:self.spatialFreqCPD0 key:kLLSpatialFreqCPD0Key];
}

- (void)setSpatialFreqCPD1:(float)newSF;
{
    _spatialFreqCPD1 = newSF;
    [self updateFloatDefault:self.spatialFreqCPD1 key:kLLSpatialFreqCPD1Key];
}

- (void)setSpatialPhaseDeg:(float)newSPhase;
{
    _spatialPhaseDeg = self.currentSpatialPhaseDeg = newSPhase;
    [self updateFloatDefault:_spatialPhaseDeg key:kLLSpatialPhaseDegKey];
}

- (void)setSpatialPhaseDeg0:(float)newSPhase;
{
    _spatialPhaseDeg0 = self.currentSpatialPhaseDeg0 = newSPhase;
    [self updateFloatDefault:self.spatialPhaseDeg0 key:kLLSpatialPhaseDeg0Key];
}

- (void)setSpatialPhaseDeg1:(float)newSPhase;
{
    _spatialPhaseDeg1 = self.currentSpatialPhaseDeg1 = newSPhase;
    [self updateFloatDefault:_spatialPhaseDeg1 key:kLLSpatialPhaseDeg1Key];
}

- (void)setSpatialModulation:(long)newSMod;
{
    _spatialModulation = newSMod;
    [self updateIntegerDefault:_spatialModulation key:kLLSpatialModulationKey];
}

- (void)setSpatialModulation0:(long)newSMod;
{
    _spatialModulation0 = newSMod;
    [self updateIntegerDefault:_spatialModulation0 key:kLLSpatialModulation0Key];
}

- (void)setSpatialModulation1:(long)newSMod;
{
    _spatialModulation1 = newSMod;
    [self updateIntegerDefault:_spatialModulation1 key:kLLSpatialModulation1Key];
}

- (void)setStimSequence:(NSMutableArray *)theParams;
{
    if (theParams == nil || theParams.count < 1) {
        self.stimParams = _offFrames = _onFrames = nil;
        return;
    }
    long lastOffFrame = 0;
    self.offFrames = [[NSMutableArray alloc] init];
    self.onFrames = [[NSMutableArray alloc] init];
    for (LLVisualStimParams *params in theParams) {
        NSAssert(params.onFrame >= lastOffFrame, @"LLVisualStimulus:setStimParams: invalid onFrame value");
        NSAssert(params.offFrame > params.onFrame || params.offFrame == -1,
                                                    @"LLVisualStimulus:setStimParams: invalid offFrame value");
        [self.onFrames addObject:[NSNumber numberWithLong:params.onFrame]];
        [self.offFrames addObject:[NSNumber numberWithLong:params.offFrame]];
        lastOffFrame = params.offFrame;
        if (!isnan(params.directionDeg)) {
            NSAssert(params.directionDeg >= 0 && params.directionDeg < 360.00,
                                        @"LLVisualStimulus:setStimParams: invalid direction value");
        }
        if (!isnan(params.contrast)) {
            NSAssert(params.contrast >= 0 && params.contrast <= 1,
                                        @"LLVisualStimulus:setStimParams: invalid contrast value");
        }
        if (!isnan(params.radiusDeg)) {
            NSAssert(params.radiusDeg >= 0, @"LLVisualStimulus:setStimParams: invalid radius value");
        }
        if (!isnan(params.sigmaDeg)) {
            NSAssert(params.sigmaDeg >= 0, @"LLVisualStimulus:setStimParams: invalid sigma value");
        }
    }
    self.stimParams = theParams;
    numBuffersPrepared = numBuffersRendered = numBuffersSent = 0;
    [self loadStimParams];
}

- (void)setTemporalFreqHz:(float)newTF;
{
    _temporalFreqHz = newTF;
    [self updateFloatDefault:_temporalFreqHz key:kLLTemporalFreqHzKey];
}

- (void)setTemporalFreqHz0:(float)newTF;
{
    _temporalFreqHz0 = newTF;
    [self updateFloatDefault:_temporalFreqHz0 key:kLLTemporalFreqHz0Key];
}

- (void)setTemporalFreqHz1:(float)newTF;
{
    _temporalFreqHz1 = newTF;
    [self updateFloatDefault:_temporalFreqHz1 key:kLLTemporalFreqHz1Key];
}

- (void)setTemporalModulation:(long)newTMod;
{
    _temporalModulation = newTMod;
    [self updateIntegerDefault:_temporalModulation key:kLLTemporalModulationKey];
}

- (void)setTemporalModulation0:(long)newTMod;
{
    _temporalModulation0 = newTMod;
    [self updateIntegerDefault:_temporalModulation0 key:kLLTemporalModulation0Key];
}

- (void)setTemporalModulation1:(long)newTMod;
{
    _temporalModulation1 = newTMod;
    [self updateIntegerDefault:_temporalModulation1 key:kLLTemporalModulation1Key];
}

- (void)setTemporalModulationParam:(long)newTParam;
{
    _temporalModulationParam = newTParam;
    [self updateIntegerDefault:_temporalModulationParam key:kLLTemporalModulationParamKey];
}

- (void)setTemporalModulationParam0:(long)newTParam;
{
    _temporalModulationParam0 = newTParam;
    [self updateIntegerDefault:_temporalModulationParam0 key:kLLTemporalModulationParam0Key];
}

- (void)setTemporalModulationParam1:(long)newTParam;
{
    _temporalModulationParam1 = newTParam;
    [self updateIntegerDefault:_temporalModulationParam1 key:kLLTemporalModulationParam1Key];
}

- (void)setTemporalPhaseDeg:(float)newTPhase;
{
    _temporalPhaseDeg = newTPhase;
    [self updateFloatDefault:_temporalPhaseDeg key:kLLTemporalPhaseDegKey];
}

- (void)setTemporalPhaseDeg0:(float)newTPhase;
{
    _temporalPhaseDeg0 = newTPhase;
    [self updateFloatDefault:_temporalPhaseDeg0 key:kLLTemporalPhaseDeg0Key];
}

- (void)setTemporalPhaseDeg1:(float)newTPhase;
{
    _temporalPhaseDeg1 = newTPhase;
    [self updateFloatDefault:_temporalPhaseDeg1 key:kLLTemporalPhaseDeg1Key];
}

- (void)setWidthDeg:(float)width;
{
    _widthDeg = width;
    [self updateFloatDefault:_widthDeg key:kLLWidthDegKey];
}

- (void)unbindValues;
{
    if (bindingName != nil) {
        for (NSString *theKey in keys) {
            [self unbind:theKey];
        }
        [self unbind:kLLForeColorKey];
        [self unbind:kLLBackColorKey];
        bindingName = nil;
    }
}

- (void)updateFloatDefault:(float)value key:(NSString *)key;
{
    if (bindingName != nil && !updateUnderway) {
        updateUnderway = YES;
        [[NSUserDefaults standardUserDefaults] setFloat:value forKey:[LLTextUtil capitalize:key prefix:bindingName]];
        updateUnderway = NO;
    }
}

- (void)updateIntegerDefault:(long)value key:(NSString *)key;
{
    if (bindingName != nil && !updateUnderway) {
        updateUnderway = YES;
        [[NSUserDefaults standardUserDefaults] setInteger:value forKey:[LLTextUtil capitalize:key prefix:bindingName]];
        updateUnderway = NO;
    }
}

- (void)viewOriginChanged:(NSNotification *)notification;
{
    _viewOffsetPix.x = [[notification.userInfo objectForKey:kLLViewOriginXPixKey] floatValue];
    _viewOffsetPix.y = [[notification.userInfo objectForKey:kLLViewOriginYPixKey] floatValue];
    _viewOffsetDeg.x = [[notification.userInfo objectForKey:kLLViewOriginXDegKey] floatValue];
    _viewOffsetDeg.y = [[notification.userInfo objectForKey:kLLViewOriginYDegKey] floatValue];
}

@end
