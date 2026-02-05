//
// LLDotFuncStep.m
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//

#import <Lablib/LLDotFuncStep.h>
#import <Lablib/LLSystemUtil.h>

@interface LLDotFuncStep()

@property BOOL warned;

@end

@implementation LLDotFuncStep

+ (instancetype)stepWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS;
{
    return [[LLDotFuncStep alloc] initWithTimeMS:timeMS coherence:coherence speedDPS:speedDPS alpha:-1];
}

+ (instancetype)stepWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS alpha:(float)a;
{
    return [[LLDotFuncStep alloc] initWithTimeMS:timeMS coherence:coherence speedDPS:speedDPS alpha:a];
}

+ (instancetype)stepWithTimeMS:(long)timeMS probByDeg:(float *)pMixture;
{
    return [[LLDotFuncStep alloc] initWithTimeMS:timeMS probByDeg:(float *)pMixture speedDPS:-1];
}

+ (instancetype)stepWithTimeMS:(long)timeMS probByDeg:(float *)pMixture speedDPS:(float)speedDPS;
{
    return [[LLDotFuncStep alloc] initWithTimeMS:timeMS probByDeg:(float *)pMixture speedDPS:speedDPS];
}

+ (instancetype)stepWithTimeMS:(long)timeMS rangeDeg:(long)rangeDeg speedDPS:(float)speedDPS;
{
    return [[LLDotFuncStep alloc] initWithTimeMS:timeMS rangeDeg:rangeDeg speedDPS:speedDPS];
}

- (NSString*)describe;
{
    float maxCoh = 0.0;
    if (self.coherence >= 0) {
        maxCoh = self.coherence;
    }
    else {
        for (long dIndex = 0; dIndex < kNumDegBins; dIndex++) {
            maxCoh = MAX(maxCoh, stepProb[dIndex]);
        }
    }
    NSString *cohStr = [NSString stringWithFormat:@"%.2f", maxCoh];
    return [NSString stringWithFormat:@"LLDotFuncStep (%p): timeMS: %ld coherence %@ speedDPS %.1f", self,
            self.timeMS, cohStr, self.speedDPS];
}

- (void)displayArray:(float *)pPDF;
{
    long index = 40;
    NSLog(@"  %ld: %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f", index,
          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
    index = 90;
    NSLog(@"  %ld: %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f", index,
          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
    index = 130;
    NSLog(@"  %ld: %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f", index,
          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
    index = 350;
    NSLog(@"  %ld: %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f %.4f", index,
          pPDF[index + 0], pPDF[index + 1], pPDF[index + 2], pPDF[index + 3], pPDF[index + 4],
          pPDF[index + 5], pPDF[index + 6], pPDF[index + 7], pPDF[index + 8], pPDF[index + 9]);
}

- (void)loadDefaults;
{
    _alpha = _coherence = _rangeDeg = _speedDPS = _timeMS = -1;
    _warned = NO;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
    }
    return self;
}

- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
        _coherence = coherence;
        _timeMS = timeMS;
    }
    return self;
}

- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS alpha:(float)alpha;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
        _timeMS = timeMS;
        _coherence = coherence;
        _speedDPS = speedDPS;
        _alpha = alpha;
    }
    return self;
}

- (instancetype)initWithTimeMS:(long)timeMS probByDeg:(float *)pMixture;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
        _timeMS = timeMS;
        [self validateMix:pMixture];
    }
    return self;
}

- (instancetype)initWithTimeMS:(long)timeMS probByDeg:(float *)pMixture speedDPS:(float)speedDPS;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
        _timeMS = timeMS;
        _speedDPS = speedDPS;
        [self validateMix:pMixture];
    }
    return self;
}

- (instancetype)initWithTimeMS:(long)timeMS rangeDeg:(long)rangeDeg speedDPS:(float)speedDPS;
{
    if ((self = [super init]) != nil) {
        [self loadDefaults];
        _timeMS = timeMS;
        _rangeDeg = rangeDeg;
        _speedDPS = speedDPS;
   }
    return self;
}

- (void)validateMix:(float *)inputMix;
{
    for (long index = 0; index < kNumDegBins; index++) {
        stepProb[index] = MAX(0.0, MIN(1.0, inputMix[index]));
    }
    float probSum = 0;
    self.minProb = FLT_MAX;
    for (long dIndex = 0; dIndex < kNumDegBins; dIndex++) {
        self.minProb = MIN(self.minProb, stepProb[dIndex]);
        probSum += stepProb[dIndex];
        stepPDF[dIndex] = probSum;
    }
    if ((stepPDF[kNumDegBins - 1] < 0.999 || stepPDF[kNumDegBins - 1] > 1.001) && !self.warned) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDotFuncStep" informativeText:
            [NSString stringWithFormat:@"Probability function summed to %.5f. This is a fatal error.",
             stepPDF[kNumDegBins - 1]] terminateAfter:YES];
        self.warned = YES;
    }
    stepPDF[kNumDegBins - 1] = 1.0;                         // close any gap
}

- (float *)stepPDF;
{
    return stepPDF;
}

- (float *)stepProb;
{
    return stepProb;
}

@end
