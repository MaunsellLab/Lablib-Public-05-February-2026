//
// LLRDKBand.m
// Subclass of RDK that supports coherence-based RDKs (classic)
//
// Copyright 2004-2026. All rights reserved.

#import <Lablib/LLRDKBand.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

// The DotDesc structure maintains information about a dot.  The actual position of the dot
// is kept in a parallel structure for convenience in creating movie frames.

@interface LLRDKBand()

@property (retain) IBOutlet NSTextField *lifeTextField;
@property (retain) IBOutlet NSTextField *eccTextField;
@property (retain) IBOutlet NSTextField *versionTextField;
@property long vertexBufferLengthDots;

@end

@implementation LLRDKBand
{
}

+ (NSString *)RDKNibName;                                  // string for accessing nib file
{
    return @"LLRDKBand";
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    if ((self = [super initWithStimDeviceParams:params]) != nil) {
        _type = kRDKBand;
        _stimName = @"RDKBand";     // keys different from other LLVisualStimuli
    }
    return self;
}

- (void)assignDotDirections:(DotDesc *)pDotDesc numDots:(long)numAssignDots rangeDeg:(long)rangeDeg;
{
    for (long d = 0; d < numAssignDots; d++) {
        if (rangeDeg == 0) {
            pDotDesc->directionDeg = (long)_directionDeg;
        }
        else if (rangeDeg >= 360) {
            pDotDesc->directionDeg = LLRandom() % 360;
        }
        else {
            pDotDesc->directionDeg = (long)_directionDeg - (rangeDeg + 1) / 2 +
                        (LLRandom() % ((rangeDeg + 1) / 2 * 2 + 1));
            if (pDotDesc->directionDeg < 0) {               // direction is used as an index, so keep in range
                pDotDesc->directionDeg = 360 + (pDotDesc->directionDeg % 360);  // "%" is remainder, not mod
            }
            pDotDesc->directionDeg %= 360;
        }
        pDotDesc++;
    }
}

- (void)makeDot:(LLPointVertex *)pVertex descriptor:(DotDesc *)pDotDesc fieldWidthDeg:(float)fieldWidthDeg
                                                                        age:(long)age;
{
    pVertex->position.x = (_azimuthDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + _viewOffsetPix.x;
    pVertex->position.y = (_elevationDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + _viewOffsetPix.y;
    pVertex->textureCoordinate.x = pVertex->textureCoordinate.y = 0.0;
    pVertex->pointSizePix = _dotDiameterDeg * pixelsPerDeg;
    pDotDesc->coherent = NO;
    pDotDesc->age = age;
}

// Make a random dot movie based on current settings in the structure dots and info in the array dotsFunction.
// After the movie is made, the randomSeed in dots is updated.
- (void)makeMovieFrames:(long)frames;
{
    // Precompute constants
    if (frames == 0) {
        return;
    }
    LLSeedRandom(self.randomSeed);                                      // seed the random number generator
    float fieldWidthDeg = 2.0 * (self.radiusDeg + _speedDPS / frameRateHz);   // extra width for frame movement
    numRDKDots = fieldWidthDeg * fieldWidthDeg * self.density;            // number of dots to fill the field
    [self makeDotVertexBuffers];                                        // make sure vertex buffers are big enough

    // Load the range and speed for each frame. These values can be specified using either a single step
    // from a base level to another level at a particular frame, or, more generally, can be done using
    // a function that specifies range and other parameters as a function of time. In the latter case, a
    // function must be supplied using dotsFunction. If the dotsFunction nil, a single coherence is used for all
    // frames. Otherwise, dotsFunction must be an NSArray of LLDotFuncSteps, each loaded with informationfor a
    // transition. Information includes a time in ms from the start of the movie and other parameters. Time values
    // must increase monotonically within the function.
    long *rangeDegByFrame = malloc(frames * sizeof(long));
    float *speedDPSByFrame = malloc(frames * sizeof(float));
    _firstStepFrame = -1;
    if (self.dotsFunction == nil) {                                     // all frames same parameters
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            rangeDegByFrame[theFrame] = self.rangeDeg;
            speedDPSByFrame[theFrame] = _speedDPS;
        }
    }
    else {                                                              // function dictates changes
        long limitFrame, frameRangeDeg, nextRangeDeg;
        float frameSpeedDPS, nextSpeedDPS;
        LLDotFuncStep *funcStep;
        frameRangeDeg = nextRangeDeg = self.rangeDeg;
        frameSpeedDPS = nextSpeedDPS = _speedDPS;
        NSEnumerator *enumerator = [self.dotsFunction objectEnumerator];
        if ((funcStep = [enumerator nextObject]) == nil) {          // empty function, all frames default value
            limitFrame = frames + 1;
        }
        else {
            limitFrame = _firstStepFrame = funcStep.timeMS / 1000.0 * frameRateHz;
            nextRangeDeg = MAX(0, MIN(360, funcStep.rangeDeg));
            if (funcStep.speedDPS > 0) {
                nextSpeedDPS = funcStep.speedDPS;
            }
        }
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            if (theFrame >= limitFrame) {                               // advance to next coherence
                frameRangeDeg = nextRangeDeg;
                frameSpeedDPS = nextSpeedDPS;
                if ((funcStep = [enumerator nextObject]) == nil) {      // no more steps, no changes to end
                    limitFrame = frames + 1;
                }
                else {
                    limitFrame = funcStep.timeMS / 1000.0 * frameRateHz;
                    nextRangeDeg = MAX(0, MIN(360, funcStep.rangeDeg));
                    if (funcStep.speedDPS > 0) {
                        nextSpeedDPS = funcStep.speedDPS;
                    }
                }
            }
            rangeDegByFrame[theFrame] = frameRangeDeg;
            speedDPSByFrame[theFrame] = frameSpeedDPS;
        }
    }

    // Create and initialize an array containing information about each dot
    NSMutableData *dotVertices = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(LLPointVertex)];
    NSMutableData *dotDesc = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(DotDesc)];
    LLPointVertex *pDotVertex = (LLPointVertex *)dotVertices.bytes;
    DotDesc *pDotDesc = (DotDesc *)dotDesc.bytes;
    long rangeDeg = rangeDegByFrame[0];

    // Initial dot ages increment by 1 for each new dot. This ensures an even balance of lifetimes across
    // all dots. This does not work properly if the number of dots is smaller than the number of lifetimes,
    // but that condition should not generally occur.
    long age = 0;
    for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
        [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg age:age];
        pDotVertex++;
        pDotDesc++;
        age = ((age + 1) % MAX(1, self.lifeFrames));
    }
    [self assignDotDirections:(DotDesc *)dotDesc.bytes numDots:numRDKDots rangeDeg:rangeDeg];
    
    // Store the individual frames as arrays of points in frameList.  Each frame is made by converting the current dots
    // into an NSData object
    [frameListLock lock];
    if (self.verbose > 2) {
        NSLog(@"RDKBand using frameList (%p)", frameList);
    }
    [frameList removeAllObjects];                            // purge any existing movie
    long maxAzimuthPix = (_azimuthDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + _viewOffsetPix.x;
    long minAzimuthPix = (_azimuthDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + _viewOffsetPix.x;
    long maxElevationPix = (_elevationDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + _viewOffsetPix.y;
    long minElevationPix = (_elevationDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + _viewOffsetPix.y;
    [self loadPixelIncrements:speedDPSByFrame[0] mustLoad:YES];
    long fieldWidthPix = fieldWidthDeg * pixelsPerDeg;
    for (long theFrame = 0; theFrame < frames; theFrame++) {
        // Load the current dots as one frame in the movie.
        [frameList addObject:[NSData dataWithData:dotVertices]];
        if (theFrame == frames - 1) {                       // no updating need after last frame
            continue;
        }
        // Before updating dot positions for the next frame, change the direction range if needed
        long rangeDegNextFrame = rangeDegByFrame[theFrame + 1];
        if (rangeDegNextFrame != rangeDeg) {
            rangeDeg = rangeDegNextFrame;
            [self assignDotDirections:(DotDesc *)dotDesc.bytes numDots:numRDKDots rangeDeg:rangeDeg];
        }
        // Now update every dot position (overwriting previous vertices)
        pDotVertex = (LLPointVertex *)dotVertices.bytes;
        pDotDesc = (DotDesc *)dotDesc.bytes;
        [self loadPixelIncrements:speedDPSByFrame[theFrame] mustLoad:NO];
        for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
            if (++(pDotDesc->age) >= self.lifeFrames) {            // end of life, create a new dot
                [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg age:0];
                [self assignDotDirections:pDotDesc numDots:1 rangeDeg:rangeDeg];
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
    free(rangeDegByFrame);
    free(speedDPSByFrame);
    self.randomSeed = LLGetRandomSeed();
}

- (void)setRange:(float)newRange;
{
    self.rangeDeg = MAX(0, MIN(newRange, 360));
    [self updateFloatDefault:self.rangeDeg key:kLLRangeDegKey];
}

@end
