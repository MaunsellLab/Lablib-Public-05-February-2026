/*
DRFStimuli.h
*/

#import "DRF.h"
#import "DRFMapStimTable.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLRandomDots.h>
#import <Lablib/LLIntervalMonitor.h>

@interface DRFStimuli : NSObject  <LLVisualStimOwner> {
}

@property (strong) LLRandomDots *mappingDots;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long numMapCompleted;
@property (readonly) BOOL stimActive;
@property double trialStartTimeS;

- (void)doFixSettings;
- (void)fixSpotOn;
- (void)makeStimuli:(TrialDesc)trial;
- (void)releaseStimuli;
- (void)startStimSequence;
- (void)stopAllStimuli;

@end
