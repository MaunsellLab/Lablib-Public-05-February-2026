//
// LLDotFuncStep.h
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

#define kNumDegBins 360

@interface LLDotFuncStep : NSObject {
    float stepProb[kNumDegBins];    // probability of each direction
    float stepPDF[kNumDegBins];     // PDF (from zero)
}
@property float alpha;              // alpha to apply to the dot color
@property float coherence;          // fractional coherence [0:1]
@property float minProb;           // minimum probability for any direction
@property long  rangeDeg;           // range of directions for LLRDKBand
@property float speedDPS;           // dot speed deg/s
@property long  timeMS;             // time of change relative to movie start

+ (instancetype)stepWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS;
+ (instancetype)stepWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS alpha:(float)a;
+ (instancetype)stepWithTimeMS:(long)timeMS probByDeg:(float *)pMixture;
+ (instancetype)stepWithTimeMS:(long)timeMS probByDeg:(float *)pMixture speedDPS:(float)speedDPS;
+ (instancetype)stepWithTimeMS:(long)timeMS rangeDeg:(long)rangeDeg speedDPS:(float)speedDPS;

- (NSString*)describe;
- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence;
- (instancetype)initWithTimeMS:(long)timeMS coherence:(float)coherence speedDPS:(float)speedDPS alpha:(float)alpha;
- (instancetype)initWithTimeMS:(long)timeMS probByDeg:(float *)pMixture speedDPS:(float)speedDPS;
- (instancetype)initWithTimeMS:(long)timeMS rangeDeg:(long)rangeDeg speedDPS:(float)speedDPS;

- (float *)stepPDF;
- (float *)stepProb;

@end
