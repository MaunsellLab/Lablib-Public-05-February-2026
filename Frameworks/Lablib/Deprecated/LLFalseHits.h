//
//  LLFalseHits.h
//  Lablib
//
//  Created by John Maunsell on 2/26/18.
//

@import AppKit;

#define kBins       10

@interface LLFalseHits : NSObject {
@private
    NSString *maxTimeMSKey;
    NSString *minTimeMSKey;
    float n[kBins];                           // number of time bin was occupied
    long  numCorr;
    long  numCorrLate;
    long  numMissed;
    long  numTrialsEarly;
    long  numTrials;
    float probBinFA[kBins];
    float probBinFH[kBins];
    float probBinRelease[kBins];
    NSString *responseTimeMSKey;
    float sumFA[kBins];                     // number of FAs in each time bin
    NSString *tooFastTimeMSKey;
    float validProb[kBins];                 // probability that a FA was inside the response window
}

@property float corrFraction;
@property float faFraction;
@property float faRate;
@property float fhFraction;
@property float fhRate;
@property long maxTimeMS;
@property long minTimeMS;
@property float missFraction;
@property long responseTimeMS;
@property long tooFastTimeMS;

- (void)clear;
- (void)dumpValues;
- (instancetype)initWithMaxMSKey:(NSString *)theMaxKey minMSKey:(NSString *)theMinKey
                    tooFastMSKey:(NSString *)theTooFastKey responseTimeMSKey:(NSString *)theResponseKey;
- (void)updateWithResponse:(long)eotCode atTrialTimeMS:(long)trialTimeMS;

@end
