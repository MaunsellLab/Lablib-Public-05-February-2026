/*
MSStimuli.h
*/

#import "MS.h"

@interface MSStimuli : NSObject <LLVisualStimOwner> {

    long                    correctLoc;
    DisplayParam            display;
    long                    durationMS;
    float                   fixSizePix;
    NSArray                 *fixTargets;
    long                    goalLoc;
    long                    punishMS;
    BOOL                    punishStimOn;
    StimDesc                stimDesc;
    NSMutableArray          *stimList;
}

@property BOOL abortStimuli;
@property BOOL fixOn;
@property (retain) LLFixTarget *fixSpot;
@property BOOL goalOn;
@property (retain) LLFixTarget *goalAlphaSpot;
@property (retain) LLFixTarget *goalSpot;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long stimFrame;
//@property BOOL stimulusOn;

- (void)bindAll;
- (void)doFixSettings;
- (void)doGoalSettings;
- (void)makeStimuli:(TrialDesc *)pTrial;
//- (void)startStimulus;
- (void)setFixSpotState:(BOOL)state;
- (void)setGoalSpotState:(BOOL)state;
//- (void)setGoalSpotDelayAlpha;
- (void)stopAllStimuli;
- (void)unbindAll;

@end
