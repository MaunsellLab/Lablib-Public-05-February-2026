//
//  LLRDKProbData.m
//  Lablib
//
//  Created by John Maunsell on 11/3/25.
//

#import <Foundation/Foundation.h>
#import <Lablib/LLRDK.h>
#import <Lablib/LLRDKProbData.h>

@interface LLRDKProbData()

@end

@implementation LLRDKProbData
{
    BOOL dirs[kNumDegBins];                         // directions that have been assigned this probability
}

- (BOOL)dirAtIndex:(long)i {
    NSAssert(i < kNumDegBins, @"index out of range");
    return dirs[i];
}

- (void)doCounts:(float *)dirProbs allDots:(NSData *)allDotDesc;
{
    self.numDirs = self.numDots = 0;                    // clear counts
    for (long dirIndex = 0; dirIndex < kNumDegBins; dirIndex++) {
        [self setDir:(self.prob == dirProbs[dirIndex]) atIndex:dirIndex];
        self.numDirs += (self.prob == dirProbs[dirIndex]);
    }
    DotDesc *pDotDesc = (DotDesc *)allDotDesc.bytes;
    long numAllDots = allDotDesc.length / sizeof(DotDesc);
    for (long dotCount = 0; dotCount < numAllDots; dotCount++, pDotDesc++) {
        if ([self dirAtIndex:pDotDesc->directionDeg]) {
            [self.dotDesc addPointer:pDotDesc];
            self.numDots++;
        }
    }
    self.numToMove = self.numExcess;
    if (self.numDirs == 0) {
        NSLog(@"LLRDKProbData Error: Found not directions for probability %.5f", self.prob);
    }
}

- (instancetype)initWithProb:(float)theProb numRDKDots:(long)numTotalDots;
{
    if ((self = [super init]) != nil) {
        _prob = theProb;
        _numRDKDots = numTotalDots;
        _dotDesc = [[NSPointerArray alloc] initWithOptions:NSPointerFunctionsOpaqueMemory];
    }
    return self;
}

// numExcess is a simple calculation of the deviation from the expected number. It is not always the number that
// wil get moved, because integer rounding can cause the excess across probabilities to not match the deficit
// across probabilities.
- (long)numExcess;
{
    return self.numDots - round(self.numRDKDots * self.prob * self.numDirs);
}

- (void)setDir:(BOOL)val atIndex:(long)i {
    NSAssert(i < kNumDegBins, @"index out of range");
    dirs[i] = val;
}
- (void)setDirsFromBuffer:(const BOOL [kNumDegBins])buf {
    memcpy(dirs, buf, sizeof(dirs));
}

@end

