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
@property long targetOnFrame;
@property (strong) LLRandomDots *taskDots;
@property double trialStartTimeS;

- (void)doFixSettings;
- (void)doSettings:(StimType)stimType;
- (void)dumpStimList:(NSArray *)stimList;
- (void)fixSpotOn;
-(void)makeStimuli:(TrialDesc)trial;
- (void)releaseStimuli;
- (void)startStimSequence;
- (void)stopAllStimuli;

@end
