//
// LLRDKUniform.m
// Subclass of RDK that supports coherence-based RDKs (classic)
//
// Copyright 2004-2026. All rights reserved.

#import <Lablib/LLRDKUniform.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

@interface LLRDKUniform()

@property (retain) IBOutlet NSTextField *lifeTextField;
@property (retain) IBOutlet NSTextField *eccTextField;
@property (retain) IBOutlet NSTextField *versionTextField;
@property long vertexBufferLengthDots;

@end

@implementation LLRDKUniform
{
}

+ (NSString *)RDKNibName;                                  // string for accessing nib file
{
    return @"LLRDKUniform";
}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)params;
{
    if ((self = [super initWithStimDeviceParams:params]) != nil) {
        _type = kRDKUniform;
        _stimName = @"RDKUniform";     // keys different from other LLVisualStimuli
    }
    return self;
}

// The azimuth and elevation offsets (azimuthDeg, elevationDeg) are put into the vertex coordinates.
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
    numRDKDots = fieldWidthDeg * fieldWidthDeg * self.density;            // number of dots to fill the field
    [self makeDotVertexBuffers];                                            // make sure vertex buffers are big enough

    // Calculate the number of coherent dots for each frame. This can be done using either a single step
    // from a base level to another level at a particular frame, or, more generally, can be done using
    // a function that specifies dot coherence and other parameters as a function of time.  In the latter case, a
    // function must be supplied using dotsFunction.  If the dotsFunction nil, a single coherence is used for all
    // frames.  Otherwise, it must be an NSArray of LLDotFuncSteps, each loaded with informationfor a transition.
    // Information includes a time in ms from the start of the movie and other parameters. Time values must increase
    // monotonically within the function.
    long *numCohByFrame = malloc(frames * sizeof(long));
    numCohByFrame[0] = 0;                                               // prevent analysis complaint
    float *speedDPSByFrame = malloc(frames * sizeof(float));
    self.firstStepFrame = -1;
    if (self.dotsFunction == nil) {                                     // all frames same parameters
        alphaByFrame = nil;
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            numCohByFrame[theFrame] = numRDKDots * self.coherence;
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
        float frameAlpha = self.foreColor.alphaComponent;
        float nextAlpha = self.foreColor.alphaComponent;
        alphaByFrame = [[NSMutableArray alloc] init];
        NSEnumerator *enumerator = [self.dotsFunction objectEnumerator];
        if ((funcStep = [enumerator nextObject]) == nil) {              // empty function, all default coherence
            limitFrame = frames + 1;
        }
        else {
            limitFrame = self.firstStepFrame = funcStep.timeMS / 1000.0 * frameRateHz;
            nextAlpha = MAX(0, MIN(1.0, funcStep.alpha));
            nextCoherence = MAX(0, MIN(1.0, funcStep.coherence));
            if (funcStep.speedDPS >= 0) {
                nextSpeedDPS = funcStep.speedDPS;
            }
            if (funcStep.timeMS == 0 && limitFrame != 0) {
                NSLog(@"Oh no!");
            }
        }
        for (long theFrame = 0; theFrame < frames; theFrame++) {
            if (theFrame >= limitFrame) {                               // advance to next coherence
                frameCoherence = nextCoherence;
                frameSpeedDPS = nextSpeedDPS;
                frameAlpha = nextAlpha;
                if ((funcStep = [enumerator nextObject]) == nil) {     // no more steps, no changes to end
                    limitFrame = frames + 1;
                }
                else {
                    limitFrame = funcStep.timeMS / 1000.0 * frameRateHz;
                    nextAlpha = MAX(0, MIN(1.0, funcStep.alpha));
                    nextCoherence = MAX(0, MIN(1.0, funcStep.coherence));
                    if (funcStep.speedDPS >= 0) {
                        nextSpeedDPS = funcStep.speedDPS;
                    }
                }
            }
            numCohByFrame[theFrame] = numRDKDots * frameCoherence;
            speedDPSByFrame[theFrame] = frameSpeedDPS;
            [alphaByFrame addObject:[NSNumber numberWithFloat:frameAlpha]];
        }
    }

    // Create and initialize an array containing information about each dot.  Dots are divided
    // into two sequential groups: coherence and non-coherent.
    NSMutableData *dotVertices = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(LLPointVertex)];
    NSMutableData *dotDesc = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(DotDesc)];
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
    if (numCoh < numRDKDots) {
        for (long dotCount = numCoh; dotCount < numRDKDots; dotCount++) {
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
        for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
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
    [self directSetRandomSeed:LLGetRandomSeed()];
}

- (void)setCoherence:(float)newCoherence;
{
    _coherence = MAX(0, MIN(newCoherence, 1.0));
    [self updateFloatDefault:_coherence key:kLLCoherenceKey];
}

@end
