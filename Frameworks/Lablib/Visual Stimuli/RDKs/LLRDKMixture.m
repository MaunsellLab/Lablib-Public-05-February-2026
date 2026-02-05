//
// LLRDKMixture.m
// Subclass of RDK that supports RDKs with specified direction distributions
//
// Copyright 2025-2026. All rights reserved.
/*
 
 LLRDKMixture allows specification of the dot probability associated with each of 360 (kNumDirBins) directions.  It
 supports the use of dot functions (made of LLDotFunctionSteps) that change the dot distribution and other parameters
 at specified times within a stimulus presentation. It was developed to support IDKernel, which does simulataneous,
 independent white noise perturbations of signals at different directions.
 
 Distributing the dots arbitrarily is achieved using a 360 array of probabilities.  THis array is converted into
 a PDF, that is used in conjunction with LLRandom to assign new directions. The biggest challenge comes when the
 dots change to a new direction distribution.  For LLRDKUniform or LLRDKRange, a change in coherences is done by
 changing dot directions to move them between two pools: coherence and non-coherent. For LLRDKMixture, the entire
 distribution needs to be rebalanced when the probabilities change.  It is not acceptable to simply wait for dots
 to get reborn under the new distribution -- at the limit of infinite lifetimes the change would never occur.
 
 In practise, transitions are handled by counting the number of unique probabilities in the distribution. Typically
 there will be only 2-5 unique probabilities. Dots are grouped into probabilities bins, each associated with some number
 of directions. These are sorted to find the probability bin that has the greatest excess of dots above the number
 expected. A count equal to the number of excess dots is then reassigned to the other probability bins using a PDF
 that prevents reassignment back to the original bin.  Once the first probabiity bin is balanced in this way, the
 process is repeated with the remaining bin that has the greatest excess until the bins are balanced.  With 2-5
 probability bins, this involves 1-4 rounds.
 
 Note that transitions involve changes in direction, but no change in the lifetime of any dot.  THis ensures that
 mean dot density will not fluctuate, and that there will be no burst of dot offsets at the transition.
 
 */

#import <Lablib/LLRDKMixture.h>
#import <Lablib/LLRDKProbData.h>
#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLMultiplierTransformer.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

typedef struct {
    long dirDeg;
    long numDots;
} DotData;

int compareFloats(const void *a, const void *b) {
    float fa = *(const float *)a;
    float fb = *(const float *)b;
    return (fa > fb) - (fa < fb);   // returns 1, 0, or -1
}

@interface LLRDKMixture()

@end

@implementation LLRDKMixture
{
}

+ (NSString *)RDKNibName;                                  // string for accessing nib file
{
    return @"LLRDKMixture";
}

//- (void)displayPDF:(float *)pPDF;
//{
//    long index = 0;
//    NSLog(@"  %ld: %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f", index,
//          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
//          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
//    index = 80;
//    NSLog(@"  %ld: %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f", index,
//          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
//          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
//    index = 90;
//    NSLog(@"  %ld: %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f", index,
//          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
//          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
//    index = 350;
//    NSLog(@"  %ld: %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f %.3f", index,
//          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
//          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
//}
//
//- (void)displayProbs:(long)numProbs probData:(NSMutableArray<LLRDKProbData *> *)probData;
//{
//    for (long index = 0; index < numProbs; index++) {
//        NSLog(@"   %.2ld: prob %0.4f, numDirs = %ld, numDots = %ld -- numExcess %ld",
//              index, probData[index].prob, probData[index].numDirs, probData[index].numDots,
//              probData[index].numExcess);
//    }
//}

- (instancetype)initWithStimDeviceParams:(LLVisualStimDeviceParams)deviceParams;
{
    if ((self = [super initWithStimDeviceParams:deviceParams]) != nil) {
        _type = kRDKMixture;
        _stimName = @"RDKMixture";     // keys different from other LLVisualStimuli
        alphaByFrame = nil;
    }
    return self;
}

- (void)loadNextDirBin:(long)arrayDots dotDescArray:(NSMutableArray *)dotDescArray pDotData:(DotData *)pDotData;
{
    if (arrayDots > 0) {
        NSValue *dotStruct = dotDescArray[0];
        [dotDescArray removeObjectAtIndex:0];
        [dotStruct getValue:&(pDotData->numDots)];
    }
    else {
        pDotData->numDots = 0;
    }
}

// Dot azimuth and elevation offsets (azimuthDeg, elevationDeg) are put into the vertex coordinates.
- (void)makeDot:(LLPointVertex *)pVertex descriptor:(DotDesc *)pDotDesc fieldWidthDeg:(float)fieldWidthDeg
                                                                        pdf:(float *)pdf age:(long)age;
{
    pVertex->position.x = (self.azimuthDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + self.viewOffsetPix.x;
    pVertex->position.y = (self.elevationDeg + LLRandom() * fieldWidthDeg / (double)0x7fffffff - fieldWidthDeg / 2.0) *
        pixelsPerDeg + self.viewOffsetPix.y;
    pVertex->textureCoordinate.x = pVertex->textureCoordinate.y = 0.0;
    pVertex->pointSizePix = self.dotDiameterDeg * pixelsPerDeg;
    pDotDesc->coherent = -1;            // coherence is undefined for RDKMixture
    pDotDesc->age = age;                // assign age
    [self randomDotDir:pDotDesc pdf:pdf];
}

// Make a random dot movie based on current settings in the structure dots and info in the array dotsFunction.
// After the movie is made, the randomSeed in dots is updated.
- (void)makeMovieFrames:(long)frames;
{
    if (self.dotsFunction == nil || [self.dotsFunction count] == 0) {
        return;
    }
    if (frames == 0) {
        return;
    }
    // Precompute constants
    LLSeedRandom(self.randomSeed);                                              // seed the random number generator
    float fieldWidthDeg = 2.0 * (self.radiusDeg + self.speedDPS / frameRateHz); // extra width for frame movement
    numRDKDots = fieldWidthDeg * fieldWidthDeg * self.density;                     // number of dots to fill the field
    [self makeDotVertexBuffers];                                                // make vertex buffers big enough
    
    // Allocate memory
    numCohSteps = self.dotsFunction.count;
    stepFirstFrames = malloc(numCohSteps * sizeof(long));
    stepMinProb = malloc(numCohSteps * sizeof(long));
    cohStepProbs = malloc(numCohSteps * sizeof(float *));
    stepPDFs = malloc(numCohSteps * sizeof(float *));
    stepSpeedsDPS = malloc(numCohSteps * sizeof(float *));
    
    // Load the entries for each step
    for (long eIndex = 0; eIndex < numCohSteps; eIndex++) {
        LLDotFuncStep *funcStep = self.dotsFunction[eIndex];
        stepFirstFrames[eIndex] = (eIndex == 0) ? 0 : funcStep.timeMS / 1000.0 * frameRateHz;
        stepSpeedsDPS[eIndex] = (funcStep.speedDPS >= 0) ? funcStep.speedDPS : self.speedDPS;
        cohStepProbs[eIndex] = [funcStep stepProb];
        stepPDFs[eIndex] = [funcStep stepPDF];
        NSAssert(stepPDFs[eIndex][359] >= 1, @"PDF doesn't reach 1.0");
        stepMinProb[eIndex] = FLT_MAX;
        for (long dIndex = 0; dIndex < kNumDegBins; dIndex++) {
            stepMinProb[eIndex] = MIN(stepMinProb[eIndex], cohStepProbs[eIndex][dIndex]);
        }
    }

    // Create and initialize an array containing information about each dot.  Dots are divided
    // into two sequential groups: coherence and non-coherent.
    NSMutableData *dotVertices = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(LLPointVertex)];
    NSMutableData *dotDesc = [[NSMutableData alloc] initWithLength:numRDKDots * sizeof(DotDesc)];
    DotDesc *pDotDesc = (DotDesc *)dotDesc.bytes;
    LLPointVertex *pDotVertex = (LLPointVertex *)dotVertices.bytes;

    // Make the dots. A 0 lifeFrames specifies infinite dot life.  Otherwise, stagger dot ages evenly over the
    // during of a over dot lifetime.
    long ageInc = (self.lifeFrames == 0) ? 0 : ceil((float)self.lifeFrames / (float)numRDKDots);     // 0 means infinite life
    long age = 0;
    for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
        [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg pdf:stepPDFs[0] age:age];
        pDotVertex++;
        pDotDesc++;
        age = ((age + ageInc) % MAX(1, self.lifeFrames));
    }
    
    // Store the individual frames as arrays of points in frameList.  Each frame is made by converting the current dots
    // into an NSData object
    [frameListLock lock];
    [frameList removeAllObjects];                            // purge any existing movie
    long maxAzimuthPix = (self.azimuthDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.x;
    long minAzimuthPix = (self.azimuthDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.x;
    long maxElevationPix = (self.elevationDeg + fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.y;
    long minElevationPix = (self.elevationDeg - fieldWidthDeg / 2.0) * pixelsPerDeg + self.viewOffsetPix.y;
    long fieldWidthPix = fieldWidthDeg * pixelsPerDeg;

    cohStepIndex = 0;
    [self loadPixelIncrements:stepSpeedsDPS[cohStepIndex]  mustLoad:YES];
    for (long theFrame = 0; theFrame < frames; theFrame++) {
        
        // First save the current dots as one frame in the movie.
        [frameList addObject:[NSData dataWithData:dotVertices]];
        if (theFrame == frames - 1) {                       // no updating needed after last frame
            continue;
        }
        
        // Replace dots that have aged out
        if (self.lifeFrames > 0) {
            pDotDesc = (DotDesc *)dotDesc.bytes;
            pDotVertex = (LLPointVertex *)dotVertices.bytes;
            for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
                if (++pDotDesc->age >= self.lifeFrames) {            // end of life, create a new dot
                    [self makeDot:pDotVertex descriptor:pDotDesc fieldWidthDeg:fieldWidthDeg
                                        pdf:stepPDFs[cohStepIndex] age:0];
                }
                pDotDesc++;
                pDotVertex++;
            }
        }
        
        // If the next frame will step to a new mixture, we need to make the display compatible by changing
        // the direction, but not the age, of dots.
        if (cohStepIndex < numCohSteps - 1 && theFrame + 1 >= stepFirstFrames[cohStepIndex + 1]) {
            cohStepIndex++;
            [self loadPixelIncrements:stepSpeedsDPS[cohStepIndex] mustLoad:NO];

            // Find the number of unique direction probabilities in use
            float sortedProbs[kNumDegBins];
            float localProb[kNumDegBins];
            for (long dirIndex = 0; dirIndex < kNumDegBins; dirIndex++) {
                sortedProbs[dirIndex] = localProb[dirIndex] = cohStepProbs[cohStepIndex][dirIndex]; // copy probs
            }
            qsort(sortedProbs, kNumDegBins, sizeof(float), compareFloats);
            long numUniqueProbs = 1;
            float uniqueProbs[kNumDegBins];
            uniqueProbs[0] = sortedProbs[0];
            for (long dirIndex = 1; dirIndex < kNumDegBins; dirIndex++) {
                if (sortedProbs[dirIndex] != uniqueProbs[numUniqueProbs - 1]) {
                    uniqueProbs[numUniqueProbs++] = sortedProbs[dirIndex];
                }
            }
            // Create an LLRDKProbData for each unique probability
            NSMutableArray<LLRDKProbData *> *probData = [NSMutableArray new];
            for (long probIndex = 0; probIndex < numUniqueProbs; probIndex++) {
                [probData addObject:[[LLRDKProbData alloc] initWithProb:uniqueProbs[probIndex]
                                                             numRDKDots:numRDKDots]];
            }

            // Sort the LLRDKProbData from most excess dots to fewest excess dots. Then step through from the
            // LLRDKProbData with the most (positive) excess and reassign some dots to other LLRDKProbData until
            // the excesses are balanced out. For this, we use a re-scaled PDF that excludes all directions
            // associated with current and previously treated LLRDKProbData.

            // Compile numbers for each remaining unique probability
            long sumExcess = 0;
            for (long index = 0; index < numUniqueProbs; index++) {
                [probData[index] doCounts:cohStepProbs[cohStepIndex] allDots:dotDesc];
                sumExcess += probData[index].numExcess;
            }
            NSSortDescriptor *byExcess = [NSSortDescriptor sortDescriptorWithKey:@"numExcess" ascending:NO];
            [probData sortUsingDescriptors:@[byExcess]];

//            [self displayProbs:numUniqueProbs probData:probData];

            // We need to correct for integer rounding on expected probabilities.  The excesses in the different
            // probability groups must sum to 0
            while (sumExcess != 0) {
                long signExcess = (sumExcess > 0) - (sumExcess < 0);        // positive or negative offset?
                for (long index = 0; index < probData.count && sumExcess != 0; index++) {
                    // We cannot adjust the dot numbers when they've been set with probability 0 or 1
                    if (probData[index].prob == 0 || probData[index].prob == 1) {
                        continue;
                    }
                    // Otherwise remove or add excess from excess counts that have the appropriate sign
                    if (signExcess == (probData[index].numToMove > 0) - (probData[index].numToMove < 0)) {
                        while (sumExcess != 0 && probData[index].numToMove != 0) {
                            sumExcess -= signExcess;
                            probData[index].numToMove -= signExcess;
                        }
                    }
                }
            }
            
            // Move dots to correct excesses across all prob groups
            for (long probIndex = 0; probIndex < numUniqueProbs - 1; probIndex++) {
                if (probData[probIndex].numToMove <= 0) {               // nothing to move from the current prob
                    continue;
                }
                float probSum = 0;
                float localPDF[kNumDegBins];
                // Create a modified PDF that only allows reassignment to groups with fewer excess dots
                for (long dirIndex = 0; dirIndex < kNumDegBins; dirIndex++) {
                    if ([probData[probIndex] dirAtIndex:dirIndex]) {
                        localProb[dirIndex] = 0;        // stop any assignment back to our dirs
                    }
                    probSum += localProb[dirIndex];
                }
                localPDF[0] = localProb[0] / probSum;
                for (long dirIndex = 1; dirIndex < kNumDegBins; dirIndex++) {
                    localPDF[dirIndex] = localPDF[dirIndex - 1] + localProb[dirIndex] / probSum;
                }
                for (long dotIndex = 0; dotIndex < probData[probIndex].numToMove; dotIndex++) {
                    DotDesc *pDot = [probData[probIndex].dotDesc pointerAtIndex:0];
                    [self randomDotDir:pDot pdf:localPDF];
                    [probData[probIndex].dotDesc removePointerAtIndex:0];
                    probData[probIndex].numToMove--;
                }
//                [self displayProbs:numUniqueProbs - probIndex probData:probData];
            }
//            [self displayProbs:numUniqueProbs probData:probData];
        }
        
        // Update dot positions for the next frame
        pDotVertex = (LLPointVertex *)dotVertices.bytes;
        pDotDesc = (DotDesc *)dotDesc.bytes;
        for (long dotCount = 0; dotCount < numRDKDots; dotCount++) {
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
            pDotVertex++;
            pDotDesc++;
        }
    }
    // clean up
    [frameListLock unlock];
    free(stepFirstFrames);
    free(stepMinProb);
    free(cohStepProbs);
    free(stepPDFs);
    free(stepSpeedsDPS);
    [self directSetRandomSeed:LLGetRandomSeed()];
}

// Use PDF to assign a random direction according to specified mixture
- (void)randomDotDir:(DotDesc *)pDotDesc pdf:(float *)pdf;
{
    float p = (LLRandom() % 1000) / 1000.0;
    pDotDesc->directionDeg = 0;
    while (pdf[pDotDesc->directionDeg] <= p) {          // mest be <= to handle the zero case
        pDotDesc->directionDeg++;
    }
    NSAssert(pDotDesc->directionDeg <= 359, @"dot directionDeg > 359");
}

//NSComparator structComparator = ^NSComparisonResult(NSValue *a, NSValue *b)
//{
//    DotData sa, sb;
//    [a getValue:&sa];
//    [b getValue:&sb];
//    if (sa.numDots < sb.numDots) return NSOrderedAscending;
//    if (sa.numDots > sb.numDots) return NSOrderedDescending;
//    return NSOrderedSame;
//};

@end
