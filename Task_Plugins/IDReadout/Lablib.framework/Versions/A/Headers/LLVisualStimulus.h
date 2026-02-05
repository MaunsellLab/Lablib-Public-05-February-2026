//
//  LLVisualStimulus.h
//  Lablib
//  Protocol for visual stimuli
//
//  Created by John Maunsell on 6/18/05.
//  Copyright 2005-2023 All rights reserved.
//
#ifndef LLVisualStimulus_h
#define LLVisualStimulus_h

@import Metal;
#import <Lablib/LLShaderTypes.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLTextUtil.h>

typedef NS_ENUM(unsigned long, LLVisualStimType) {kFixTarget = 0, kBar, kDiodeStimulus, kGabor, kPlaid, kRandomDots, kDisplayGrid, kNullStimulus};
typedef NS_ENUM(unsigned long, LLSpatialModulation) {kSineModulation = 0, kSquareModulation, kTriangleModulation};
typedef NS_ENUM(unsigned long, LLTemporalModulation) {kCounterPhase = 0, kDrifting, kRandom};
typedef NS_ENUM(unsigned long, LLTemporalModulationParam) {kSPhase = 0, kDirection, kKdlTheta, kKdlPhi};
typedef NS_ENUM(unsigned long, LLTargetShape) {kLLCircle = 0, kLLSquare, kLLDiamond, kLLCross, kLLTargetShapes};
#define kLLFirstTargetShape (LLTargetShape)0

typedef NS_ENUM(unsigned long, FrameParamType) {kGaborParam, kPlaid0Param, kPlaid1Param};

typedef struct {
    id<MTLDevice> device;
    MTLPixelFormat pixelFormat;
    float frameRateHz;
    float pixelsPerDeg;
} LLVisualStimDeviceParams;

typedef struct {
    NSString *name;
    LLVisualStimType type;
    id <LLVisualStimOwner>owner;
    long renderLayer;
} VisualStimDesc;

// Currently only azi, ele, cont, and dir are supported in VisualStimParams.
// This will presumably be expanded as others are needed in the future
//
//typedef struct {
//    long onFrame;
//    long offFrame;
//    float azimuthDeg;
//    float elevationDeg;
//    float contrast;
//    float directionDeg;
//    float temporalFreqHz;
//} VisualStimParams;

// We added support for changeFrame and restoreFrame for IncDec, where we needed to synchronize contrast steps in
// the LLGabor with zero crossings of the counterphasing stimulus.

#define kStimOn             (0x01 << 0)
#define kStimComplete       (0x01 << 1)
#define kStimOff            (0x01 << 2)
#define kStimChangeStart    (0x01 << 3)
#define kStimChangeEnd      (0x01 << 4)
#define kStimChangeMinusOne (0x01 << 5)
#define kStimChangeMinusTwo (0x01 << 6)
#define kStimSequenceDone   (0x01 << 7)

/*
We want to implement triple buffering for graphics display, but there is some strange behavior from Metal.  Even
when we wait until we get notification from a display callback routine, updating the buffer can cause glitches on
the screen.  We avoid this by allocating 4 buffers, and only loading 3.  The extra buffer seems to solve the problem.
 */
#define kMaxBuffersInFlight             4
#define kNoBuffersAvailable             (numBuffersPrepared > numBuffersRendered + kMaxBuffersInFlight - 2)
#define kNumCircleFanElements           24
#define kNumCircleVertices              (3 * kNumCircleFanElements)
#define kNumQuadVertices                6
#define kOnePixelTextureImageSizePix    1
#define kTextureImageSizePix            256

#define kKeyPadPeriodKeyCode    65
#define kKeyPadStarKeyCode      67
#define kKeyPadPlusKeyCode      69
#define kKeyPadClearKeyCode     71
#define kKeyPadSlashKeyCode     75
#define kKeyPadEnterKeyCode     76
#define kKeyPadMinusKeyCode     78
#define kKeyPadEqualsKeyCode    81
#define kKeyPad0KeyCode         82
#define kKeyPad1KeyCode         83
#define kKeyPad2KeyCode         84
#define kKeyPad3KeyCode         85
#define kKeyPad4KeyCode         86
#define kKeyPad5KeyCode         87
#define kKeyPad6KeyCode         88
#define kKeyPad7KeyCode         89
#define kKeyPad8KeyCode         91
#define kKeyPad9KeyCode         92

#define afterOffFrame           (self.offFrame >= 0 && self.frameCounter > self.offFrame)
#define atCompleteFrame         (self.offFrame >= 0 && self.frameCounter == self.offFrame - 1)
#define atOffFrame              (self.offFrame >= 0 && self.frameCounter == self.offFrame)
#define atOnFrame               (self.frameCounter == self.onFrame)
#define atOrAfterOffFrame       (self.offFrame >= 0 && self.frameCounter >= self.offFrame)
#define beforeOnFrame           (self.frameCounter < self.onFrame)
#define beyondOffFrame          (self.offFrame >= 0 && self.frameCounter > self.offFrame)

#define kLLViewOriginXPixKey            @"LLViewOriginXPix"
#define kLLViewOriginYPixKey            @"LLViewOriginYPix"
#define kViewOriginChangedNotification  @"viewOriginChangedNotification"

#define kLLAchromaticKey                @"achromatic"
#define kLLAzimuthDegKey                @"azimuthDeg"
#define kLLBackColorKey                 @"backColor"
#define kLLContrastKey                  @"contrast"
#define kLLContrast0Key                 @"contrast0"
#define kLLContrast1Key                 @"contrast1"
#define kLLDirectionDegKey              @"directionDeg"
#define kLLDirectionDeg0Key             @"directionDeg0"
#define kLLDirectionDeg1Key             @"directionDeg1"
#define kLLElevationDegKey              @"elevationDeg"
#define kLLForeColorKey                 @"foreColor"
#define kLLInnerRadiusDegKey            @"innerRadiusDeg"
#define kLLKdlThetaDegKey               @"kdlThetaDeg"
#define kLLKdlPhiDegKey                 @"kdlPhiDeg"
#define kLLLengthDegKey                 @"lengthDeg"
#define kLLOuterRadiusDegKey            @"outerRadiusDeg"
#define kLLRadiusDegKey                 @"radiusDeg"
#define kLLShapeKey                     @"shape"
#define kLLSigmaDegKey                  @"sigmaDeg"
#define kLLSpatialFreqCPDKey            @"spatialFreqCPD"
#define kLLSpatialFreqCPD0Key           @"spatialFreqCPD0"
#define kLLSpatialFreqCPD1Key           @"spatialFreqCPD1"
#define kLLSpatialModulationKey         @"spatialModulation"
#define kLLSpatialModulation0Key        @"spatialModulation0"
#define kLLSpatialPhaseDegKey           @"spatialPhaseDeg"
#define kLLSpatialPhaseDeg0Key          @"spatialPhaseDeg0"
#define kLLSpatialPhaseDeg1Key          @"spatialPhaseDeg1"
#define kLLTemporalFreqHzKey            @"temporalFreqHz"
#define kLLTemporalFreqHz0Key           @"temporalFreqHz0"
#define kLLTemporalFreqHz1Key           @"temporalFreqHz1"
#define kLLTemporalModulationKey        @"temporalModulation"
#define kLLTemporalModulation0Key       @"temporalModulation0"
#define kLLTemporalModulation1Key       @"temporalModulation1"
#define kLLSpatialModulation1Key        @"spatialModulation1"
#define kLLTemporalModulationParamKey   @"temporalModulationParam"
#define kLLTemporalModulationParam0Key  @"temporalModulationParam0"
#define kLLTemporalModulationParam1Key  @"temporalModulationParam1"
#define kLLTemporalPhaseDegKey          @"temporalPhaseDeg"
#define kLLTemporalPhaseDeg0Key         @"temporalPhaseDeg0"
#define kLLTemporalPhaseDeg1Key         @"temporalPhaseDeg1"
#define kLLWidthDegKey                  @"widthDeg"

#define kLLAntialiasKey                 @"antialias"
#define kLLCoherenceKey                 @"coherence"
#define kLLDensityKey                   @"density"
#define kLLDotContrastKey               @"dotContrast"
#define kLLDotDiameterDegKey            @"dotDiameterDeg"
#define kLLLifeFramesKey                @"lifeFrames"
#define kLLRandomSeedKey                @"randomSeed"
#define kLLSpeedDPSKey                  @"speedDPS"
#define kLLDisplayUnitsKey              @"displayUnits"
#define kLLGridSpacingDegKey            @"gridSpacingDeg"

@interface LLVisualStimulus : NSObject {

    long            displayIndex;
    LLDisplays      *displays;
    NSMutableArray  *keys;
    NSArray         *topLevelObjects;

    IBOutlet NSWindow *dialogWindow;

@protected
    float       _azimuthDeg;
    NSString    *bindingName;
    float       _contrast;
    float       _directionDeg;
    float       _elevationDeg;
    float       frameRateHz;
    float       _kdlPhiDeg;
    float       _kdlThetaDeg;
    float       _radiusDeg;
    long        lastFramePrepared;                  // the number of last frame that has been prepared (-1 for none)
    long        numBuffersSent;                   // number of buffers sent for rendering
    long        numBuffersPrepared;                 // number of buffers prepared for rendering
    long        numBuffersRendered;                 // number of buffers finsihed rendering
    long        nextFrameToRender;                  // next frame that need to be rendered
    float       pixelsPerDeg;
    NSLock      *renderLock;
    float       _sigmaDeg;
    float       _spatialFreqCPD;
    long        _spatialModulation;
    float       _spatialPhaseDeg;
    float       _temporalFreqHz;
    long        _temporalModulationParam;
    long        _temporalModulation;
    float       _temporalPhaseDeg;
}

typedef struct {
    LLVisualStimulus *stimulus;
    long state;
} LLVisualStimResponse;

@property (nonatomic) BOOL achromatic;
@property (nonatomic) float azimuthDeg;
@property (nonatomic, copy) NSColor *backColor;
@property (nonatomic) float contrast;
@property (nonatomic) float contrast0;
@property (nonatomic) float contrast1;
@property (nonatomic) float currentContrast;            // "current" properties are those that change dynamically
@property (nonatomic) float currentContrast0;           // on a frame-by-frame basis through directSetFrame
@property (nonatomic) float currentContrast1;
@property (nonatomic) float currentDirectionDeg;
@property (nonatomic) float currentDirectionDeg0;
@property (nonatomic) float currentDirectionDeg1;
@property (nonatomic) float currentKdlPhiDeg;
@property (nonatomic) float currentKdlPhiDeg0;
@property (nonatomic) float currentKdlPhiDeg1;
@property (nonatomic) float currentKdlThetaDeg;
@property (nonatomic) float currentKdlThetaDeg0;
@property (nonatomic) float currentKdlThetaDeg1;
@property (nonatomic) float currentSpatialPhaseDeg;
@property (nonatomic) float currentSpatialPhaseDeg0;
@property (nonatomic) float currentSpatialPhaseDeg1;
@property (nonatomic) BOOL debug;
@property (nonatomic) float directionDeg;
@property (nonatomic) float directionDeg0;
@property (nonatomic) float directionDeg1;
@property (nonatomic) long displayUnits;
@property (nonatomic) float elevationDeg;
@property (nonatomic) BOOL enabled;
@property long frameCounter;
@property (nonatomic, copy) NSColor *foreColor;
@property (nonatomic) float gridSpacingDeg;
@property (nonatomic) float innerRadiusDeg;
@property (nonatomic) float kdlPhiDeg;
@property (nonatomic) float kdlPhiDeg0;
@property (nonatomic) float kdlPhiDeg1;
@property (nonatomic) float kdlThetaDeg;
@property (nonatomic) float kdlThetaDeg0;
@property (nonatomic) float kdlThetaDeg1;
@property (nonatomic) float lengthDeg;
@property long offFrame;
@property long onFrame;
@property (nonatomic) float outerRadiusDeg;
@property (strong) id<LLVisualStimOwner>owner;
@property (nonatomic) float radiusDeg;
@property long renderLayer;
@property (nonatomic) long shape;
@property (nonatomic) float sigmaDeg;
@property (nonatomic) float spatialFreqCPD;
@property (nonatomic) float spatialFreqCPD0;
@property (nonatomic) float spatialFreqCPD1;
@property (nonatomic) float spatialPhaseDeg;
@property (nonatomic) float spatialPhaseDeg0;
@property (nonatomic) float spatialPhaseDeg1;
@property (nonatomic) long  spatialModulation;
@property (nonatomic) long  spatialModulation0;
@property (nonatomic) long  spatialModulation1;
@property (strong) NSString *stimName;
@property (nonatomic) float temporalFreqHz;
@property (nonatomic) float temporalFreqHz0;
@property (nonatomic) float temporalFreqHz1;
@property (nonatomic) long  temporalModulation;
@property (nonatomic) long  temporalModulation0;
@property (nonatomic) long  temporalModulation1;
@property (nonatomic) long  temporalModulationParam;
@property (nonatomic) long  temporalModulationParam0;
@property (nonatomic) long  temporalModulationParam1;
@property (nonatomic) float temporalPhaseDeg;
@property (nonatomic) float temporalPhaseDeg0;
@property (nonatomic) float temporalPhaseDeg1;
@property long verbose;
@property NSPoint viewOffsetDeg;
@property NSPoint viewOffsetPix;
@property (nonatomic) float widthDeg;

- (void)bindValuesToKeysWithPrefix:(NSString *)newPrefix;
- (id<MTLLibrary>)defaultMetalLibraryForDevice:(id<MTLDevice>)device;
- (void)directSetAzimuthDeg:(float)aziDeg elevationDeg:(float)eleDeg;
- (void)directSetBackColor:(NSColor *)newColor;
- (void)directSetContrast:(float)newContrast;
- (void)directSetContrast0:(float)newContrast;
- (void)directSetContrast1:(float)newContrast;
- (void)directSetDirectionDeg:(float)newDirection;
- (void)directSetForeColor:(NSColor *)newColor;
- (void)directSetFrameParameters:(FrameParamType)paramType frameNumber:(NSNumber *)frameNumber;
- (void)directSetRadiusDeg:(float)newRadius;
- (void)directSetSigmaDeg:(float)newSigma;
- (void)directSetSpatialFreqCPD:(float)newSF;
- (void)directSetSpatialFreqCPD0:(float)newSF;
- (void)directSetSpatialFreqCPD1:(float)newSF;
- (void)directSetSpatialPhaseDeg:(float)newSPhase;
- (void)directSetSpatialPhaseDeg0:(float)newSPhase;
- (void)directSetSpatialPhaseDeg1:(float)newSPhase;
- (void)directSetTemporalFreqHz:(float)newTF;
- (void)directSetTemporalFreqHz0:(float)newTF;
- (void)directSetTemporalFreqHz1:(float)newTF;
- (void)directSetTemporalPhaseDeg:(float)newTPhase;
- (void)directSetTemporalPhaseDeg0:(float)newTPhase;
- (void)directSetTemporalPhaseDeg1:(float)newTPhase;
- (void)endDisplay;
- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
- (void)makeRadiusImage;
- (simd_float3x3)makeRotationMatrix:(float)angleDeg xOffsetDeg:(float)xDeg yOffsetDeg:(float)yDeg;
- (LLVisualStimResponse)makeFrameResponse;
- (LLVisualStimResponse)makeStimResponse;
- (long)nextFrameToPrepare:(long *)pStimFrame;
- (long)nextFrameToRender:(long)lastFramePrepared;
- (void)offAtNextFrame;
- (void)offsetFrames:(long)frameOffset;
- (void)prepareNextFrame;
- (void)removeKeyFromBinding:(NSString *)key;
- (void)removeKeysFromBinding:(NSArray *)keys;
- (void)renderingCompleted;
- (LLVisualStimResponse)renderUsingEncoder:(id<MTLRenderCommandEncoder>)renderEncoder;
- (void)resetCounters;
- (void)resetCountersWithFrameOffset:(long)frameOffset;
- (void)runSettingsDialog;
- (void)setAchromatic:(BOOL)newState;
- (void)setAzimuthDeg:(float)aziDeg elevationDeg:(float)eleDeg;
- (void)setBackOnRed:(float)red green:(float)green blue:(float)blue;
- (void)setDisplays:(LLDisplays *)newDisplays displayIndex:(long)index;
- (void)setForeOnRed:(float)red green:(float)green blue:(float)blue;
- (void)setStimSequence:(NSMutableArray *)theParams;
- (void)unbindValues;
- (void)updateFloatDefault:(float)value key:(NSString *)key;
- (void)updateIntegerDefault:(long)value key:(NSString *)key;
- (void)viewOriginChanged:(NSNotification *)notification;

@end

#endif  /* LLVisualStimulus_h */
