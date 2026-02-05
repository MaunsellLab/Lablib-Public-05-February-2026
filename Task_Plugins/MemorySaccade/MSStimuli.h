/*
MSStimuli.h
*/

#import "MS.h"

@interface MSStimuli : NSObject {

}

- (void)cleanup;
- (void)doFixSettings;
- (void)doGoalSettings;
- (void)fixSpotOn;
- (void)makeStimuli;
- (void)startTargetSequence;
- (void)stopAllStimuli;

@property (readonly, strong) LLIntervalMonitor *monitor;
@property (nonatomic, readonly) BOOL stimulusOn;

@end
