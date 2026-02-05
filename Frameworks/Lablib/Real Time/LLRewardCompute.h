//
// LLRewardComp.h
// Lablib
//
// Copyright 2018-2026 All rights reserved.
//

#ifndef LLRewardCompute_h
#define LLRewardCompute_h

typedef struct {
    float size;             // size of first reward
    float bonusSize;        // size of the bonus, which might be adjusted smaller than first
    long count;
} LLReward;

@interface LLRewardCompute : NSObject {

}

@property (assign) long     consecAddPC;
@property (assign) long     consecRewardPC;
@property (assign) long     consecRewards;
@property (assign) BOOL     doReactTime;
@property (assign) BOOL     doTrialTime;
@property (assign) float    jitterPC;
@property (assign) long     numConsecRewards;
@property (assign) float    randomBonus;
@property (assign) float    reactTimeFactor;
@property (assign) long     reactTimeMaxMS;
@property (assign) long     reactTimeMinMS;
@property (assign) float    rewardBase;
@property (assign) float    rewardMax;
@property (assign) float    rewardMin;
@property (assign) long     rewardJitterPC;
@property (assign) float    trialTimeFactor;
@property (assign) long     trialTimeMaxMS;
@property (assign) long     trialTimeMinMS;

- (void)doSettingsDialog;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithPrefix:(NSString *)prefix;
- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime trialTime:(long)trialTime multiplier:(float)mult;

@end

#endif /* LLRewardCompute_h */
