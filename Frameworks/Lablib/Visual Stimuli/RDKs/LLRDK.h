//
// LLRDK.h
// Random dots base class
//
// Copyright 2004-2026. All rights reserved.

#import <Lablib/LLVisualStimulus.h>
#import <Lablib/LLDotFuncStep.h>

typedef NS_ENUM(unsigned int, DotsLayer) {kRadiusLayer = 0, kDotsLayer, kClearStencilLayer};
#define kFirstLayer         (DotsLayer)0
#define kDotsLayers         ((DotsLayer)kClearStencilLayer + 1)
#define kRDImagePix         256         // must be a power of 2

typedef struct {
    BOOL        antialias;          // antialias the dots
    float       azimuthDeg;         // center of RDK
    RGBFloat    backgroundColor;    // color of background
    float       coherence;          // fractional coherence [0:1] for RDK
    float       density;            // dot Density (per degree squared)
    float       directionDeg;       // drift direction for uniform and band RDKs
    RGBFloat    dotColor;           // color of dots
    float       dotContrast;        // contrast [0:1]
    float       dotDiameterDeg;     // Dot diameter in degrees
    float       elevationDeg;       // center of RDK
    float       kdlPhiDeg;          // kdl space (deg)
    float       kdlThetaDeg;        // kdl space (deg)
    long        lifeFrames;         // life of each dot
    float       radiusDeg;          // radius of dot patch
    long        randomSeed;         // seed for generating movie
    float       rangeDeg;           // range for band RDK
    float       speedDPS;           // dot speed degrees/s
    long        type;               // type of dots
    long        version;            // version of this structure
} RDKData;

typedef struct {
    long    directionDeg;       // used as an index to direction increments
    long    age;                // age in frames
    BOOL    coherent;           // member of cohernent group?
} DotDesc;

#define kLLAntialiasKey         @"antialias"
#define kLLRangeDegKey          @"rangeDegKey"
#define kLLDensityKey           @"density"
#define kLLDotDiameterDegKey    @"dotDiameterDeg"
#define kLLLifeFramesKey        @"lifeFrames"
#define kLLRandomSeedKey        @"randomSeed"
#define kLLSpeedDPSKey          @"speedDPS"

#define kLLRDKEventDesc\
    {{"boolean", "antialias", 1, offsetof(RDKData, antialias)},\
    {"float", "azimuthDeg", 1, offsetof(RDKData, azimuthDeg)},\
    {"float", "backgroundColor.red", 1, offsetof(RDKData, backgroundColor.red)},\
    {"float", "backgroundColor.green", 1, offsetof(RDKData, backgroundColor.green)},\
    {"float", "backgroundColor.blue", 1, offsetof(RDKData, backgroundColor.blue)},\
    {"float", "coherence", 1, offsetof(RDKData, coherence)},\
    {"float", "density", 1, offsetof(RDKData, density)},\
    {"float", "directionDeg", 1, offsetof(RDKData, directionDeg)},\
    {"float", "dotColor.red", 1, offsetof(RDKData, dotColor.red)},\
    {"float", "dotColor.green", 1, offsetof(RDKData, dotColor.green)},\
    {"float", "dotColor.blue", 1, offsetof(RDKData, dotColor.blue)},\
    {"float", "dotContrast", 1, offsetof(RDKData, dotContrast)},\
    {"float", "dotDiameterDeg", 1, offsetof(RDKData, dotDiameterDeg)},\
    {"float", "elevationDeg", 1, offsetof(RDKData, elevationDeg)},\
    {"float", "kdlPhiDeg", 1, offsetof(RDKData, kdlPhiDeg)},\
    {"float", "kdlThetaDeg", 1, offsetof(RDKData, kdlThetaDeg)},\
    {"long", "lifeFrames", 1, offsetof(RDKData, lifeFrames)},\
    {"float", "radiusDeg", 1, offsetof(RDKData, radiusDeg)},\
    {"long", "randomSeed", 1, offsetof(RDKData, randomSeed)},\
    {"float", "speedDPS", 1, offsetof(RDKData, speedDPS)},\
    {"long", "version", 1, offsetof(RDKData, version)},\
    {nil}}

@interface LLRDK : LLVisualStimulus {

    BOOL            antialias;
    RDKData         baseDots;                        // dot values saved
    RDKData         dots;                            // dot values to draw
    NSMutableArray  *frameList;
    RGBFloat        oldBackgroundColor;
    float           oldDotDiameterDeg;
    float           oldPatchRadiusDeg;
    float           oldSpeedDPS;
@protected                                          // We need the following to make the ivar available to subclasses
    NSMutableArray<NSNumber *>  *alphaByFrame;
    float           _coherence;
    float           _density;
    float           _dotDiameterDeg;
    long            _firstStepFrame;
    long            _lifeFrames;
    long            numRDKDots;
    long            _randomSeed;
    NSArray         *_RDKLayerNames;
    float           _speedDPS;
    long            _type;
    long            _version;
    
    id<MTLDepthStencilState> depthStencilState[kDotsLayers];
    id<MTLDevice> _device;
    NSLock *frameListLock;
    id<MTLRenderPipelineState> _pipelineState[kDotsLayers]; // render pipelines (vertex & fragment shaders from .metal
    id<MTLTexture> _texture[kDotsLayers][kMaxBuffersInFlight]; // The Metal texture objectss
    id<MTLBuffer> _vertices[kDotsLayers][kMaxBuffersInFlight]; // triple buffering for each layer of the random dots
    float xIncPix[360];
    float yIncPix[360];
}

@property (strong) NSArray <LLDotFuncStep *>*dotsFunction; // array of LLDotFuncStep specifying dot changes
@property (nonatomic) float coherence;
@property (nonatomic) float density;
@property (nonatomic) float dotContrast;
@property (readonly) RDKData *dotsData;
@property (nonatomic) float dotDiameterDeg;
@property long firstStepFrame;
@property (nonatomic) long frame;
@property (nonatomic) long lifeFrames;
@property (nonatomic) long randomSeed;
@property long rangeDeg;
@property (nonatomic) float speedDPS;
@property long version;

+ (NSString *)RDKNibName;

- (void)directSetCoherence:(float)newCoherence;
- (void)directSetDensity:(float)newDensity;
- (void)directSetRandomSeed:(long)newSeed;
- (void)directSetSpeedDPS:(float)newSpeed;
- (void)dumpFrame:(long)frame;
- (instancetype) init NS_UNAVAILABLE;
- (void)loadDots:(RDKData *)pDots;
- (void)loadPixelIncrements:(float)speedDPS mustLoad:(BOOL)mustLoad;
- (void)makeMovie:(long)durationMS;
- (void)makeMovieFrames:(long)frames;
- (void)makeDotVertexBuffers;
- (void)restore;
- (void)setAntialias:(BOOL)antialias;
- (void)setBackgroundColorRed:(float)red green:(float)green blue:(float)blue; 
- (void)setCoherence:(float)newCoherence;
- (void)setDotData:(RDKData)d;
- (void)setDotColorRed:(float)red green:(float)green blue:(float)blue;
- (void)setSpeedDPS:(float)newSpeed;
- (void)store;

u_long  LLGetRandomSeed(void);
u_long  LLRandom(void);
void    LLSeedRandom(u_long seed);

@end

