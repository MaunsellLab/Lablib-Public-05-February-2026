//
// LLRandomDots.h
//
// Copyright 2004-2026. All rights reserved.
//

#import <Lablib/LLVisualStimulus.h>

#define kRDImagePix     256         // must be a power of 2

typedef struct {
    BOOL        antialias;          // antialias the dots
    float       azimuthDeg;         // Center of gabor
    RGBFloat    backgroundColor;    // color of background
    float       coherence;          // fractional coherence [0:1]
    float       density;            // Dot Density (per degree squared)
    float       directionDeg;       // Direction of motion
    RGBFloat    dotColor;           // color of dots
    float       dotContrast;        // Contrast [0:1]
    float       dotDiameterDeg;     // Dot diameter in degrees
    float       elevationDeg;       // Center of gabor
    float       kdlPhiDeg;          // kdl space (deg)
    float       kdlThetaDeg;        // kdl space (deg)
    long        lifeFrames;         // Life of each dot
    float       radiusDeg;          // Radius of drawing
    long        randomSeed;         // seed for generating movie
    float       speedDPS;           // Dot speed degrees/s
    long        version;            // version of this structure
} RandomDots;

#define kLLAntialiasKey         @"antialias"
#define kLLCoherenceKey         @"coherence"
#define kLLDensityKey           @"density"
#define kLLDotDiameterDegKey    @"dotDiameterDeg"
#define kLLLifeFramesKey        @"lifeFrames"
#define kLLRandomSeedKey        @"randomSeed"
#define kLLSpeedDPSKey          @"speedDPS"

#define kLLRandomDotsEventDesc\
    {{"boolean", "antialias", 1, offsetof(RandomDots, antialias)},\
    {"float", "azimuthDeg", 1, offsetof(RandomDots, azimuthDeg)},\
    {"float", "backgroundColor.red", 1, offsetof(RandomDots, backgroundColor.red)},\
    {"float", "backgroundColor.green", 1, offsetof(RandomDots, backgroundColor.green)},\
    {"float", "backgroundColor.blue", 1, offsetof(RandomDots, backgroundColor.blue)},\
    {"float", "coherence", 1, offsetof(RandomDots, coherence)},\
    {"float", "density", 1, offsetof(RandomDots, density)},\
    {"float", "directionDeg", 1, offsetof(RandomDots, directionDeg)},\
    {"float", "dotColor.red", 1, offsetof(RandomDots, dotColor.red)},\
    {"float", "dotColor.green", 1, offsetof(RandomDots, dotColor.green)},\
    {"float", "dotColor.blue", 1, offsetof(RandomDots, dotColor.blue)},\
    {"float", "dotContrast", 1, offsetof(RandomDots, dotContrast)},\
    {"float", "dotDiameterDeg", 1, offsetof(RandomDots, dotDiameterDeg)},\
    {"float", "elevationDeg", 1, offsetof(RandomDots, elevationDeg)},\
    {"float", "kdlPhiDeg", 1, offsetof(RandomDots, kdlPhiDeg)},\
    {"float", "kdlThetaDeg", 1, offsetof(RandomDots, kdlThetaDeg)},\
    {"long", "lifeFrames", 1, offsetof(RandomDots, lifeFrames)},\
    {"float", "radiusDeg", 1, offsetof(RandomDots, radiusDeg)},\
    {"long", "randomSeed", 1, offsetof(RandomDots, randomSeed)},\
    {"float", "speedDPS", 1, offsetof(RandomDots, speedDPS)},\
    {"long", "version", 1, offsetof(RandomDots, version)},\
    {nil}}

@interface LLRandomDots : LLVisualStimulus {

    BOOL            antialias;
    RandomDots      baseDots;                        // dot values saved
    RandomDots      dots;                            // dot values to draw
    NSMutableArray  *frameList;
    RGBFloat        oldBackgroundColor;
    float           oldDotDiameterDeg;
    float           oldPatchRadiusDeg;
    float           oldSpeedDPS;
@protected                                          // We need the following to make the ivar available to subclasses
    float           _coherence;
    float           _density;
    float           _dotDiameterDeg;
    long            _lifeFrames;
    long            numDots;
    long            _randomSeed;
    float           _speedDPS;
    long            _version;
}

@property (strong) NSArray *dotsFunction;          // array of NSPoints giving coherence (x = timeMS y = cohPC)
@property (nonatomic) float coherence;
@property (nonatomic) float density;
@property (nonatomic) float dotContrast;
@property (readonly) RandomDots *dotsData;
@property (nonatomic) float dotDiameterDeg;
@property long firstStepFrame;
@property (nonatomic) long frame;
@property (nonatomic) long lifeFrames;
@property (nonatomic) long randomSeed;
@property (nonatomic) float speedDPS;
@property long version;

- (void)directSetCoherence:(float)newCoherence;
- (void)directSetDensity:(float)newDensity;
- (void)directSetSpeedDPS:(float)newSpeed;
- (void)dumpFrame:(long)frame;
- (instancetype) init NS_UNAVAILABLE;
- (void)loadDots:(RandomDots *)pDots;
- (void)makeMovie:(long)durationMS;
- (void)makeMovieFrames:(long)frames;
- (void)restore;
- (void)setAntialias:(BOOL)antialias;
- (void)setBackgroundColorRed:(float)red green:(float)green blue:(float)blue; 
- (void)setCoherence:(float)newCoherence;
- (void)setDotData:(RandomDots)d;
- (void)setDotColorRed:(float)red green:(float)green blue:(float)blue;
- (void)setSpeedDPS:(float)newSpeed;
- (void)store;

@end

