//
//  LLRewardComp.h
//  Lablib
//
//  Created by John Maunsell on 9/23/18.
//

#ifndef LLRewardCompute_h
#define LLRewardCompute_h

#define kLLReactTimeMax       @"rewardReactTimeMax"
#define kLLReactTimeMin       @"rewardReactTimeMin"
#define kLLTrialTimeMax       @"rewardTrialTimeMax"
#define kLLTrialTimeMin       @"rewardTrialTimeMin"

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
@property (assign) float    reactTimeFactor;
@property (assign) long     reactTimeMaxMS;
@property (assign) long     reactTimeMinMS;
@property (assign) float    rewardBase;
@property (assign) float    rewardMax;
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
