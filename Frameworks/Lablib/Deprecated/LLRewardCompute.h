//
//  LLRewardCompute.h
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
    float size;
    long count;
} LLReward;

@interface LLRewardCompute : NSObject {

}

@property (assign) long      consecutiveCorrect;
@property (retain) NSString   *consecRewardKey;
@property (retain) IBOutlet NSTextField *consecRewardTextField;
@property (assign) BOOL       doReactTime;
@property (assign) BOOL       doTrialTime;
@property (retain) IBOutlet NSWindow *dialogWindow;
@property (assign) float      jitterPC;
@property (retain) NSString   *jitterPCKey;
@property (retain) IBOutlet NSTextField *jitterPCTextField;
@property (retain) NSMutableDictionary *keysDict;
@property (retain) NSString   *prefix;
@property (assign) float      reactTimeFactor;
@property (retain) NSString   *reactTimeFactorKey;
@property (retain) IBOutlet NSTextField *reactTimeFactorTextField;
@property (retain) IBOutlet NSTextField *reactTimeLabel;
@property (retain) NSString   *reactTimeMaxKey;
@property (retain) NSString   *reactTimeMinKey;
@property (retain) NSString   *rewardKey;
@property (retain) IBOutlet NSTextField *rewardTextField;
@property (retain) NSArray    *topLevelObjects;
@property (assign) float      trialTimeFactor;
@property (retain) NSString   *trialTimeFactorKey;
@property (retain) IBOutlet NSTextField *trialTimeFactorTextField;
@property (retain) IBOutlet NSTextField *trialTimeLabel;
@property (retain) NSString   *trialTimeMaxKey;
@property (retain) NSString   *trialTimeMinKey;

- (float)baseReward;
- (void)doSettingsDialog;
- (instancetype)initWithPrefix:(NSString *)thePrefix andKeys:(NSDictionary *)theKeys;
- (LLReward)computeRewardForEOT:(long)eotCode reactTime:(long)reactTime trialTime:(long)trialTime;
- (void)unbindAll;

@end

#endif /* LLRewardCompute_h */
