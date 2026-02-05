/*
ABStimuli.h
*/

#import "AB.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLIntervalMonitor.h>

@interface ABStimuli : NSObject  <LLVisualStimOwner> {
}

@property (nonatomic, assign) NSTimeInterval leftArrowResponseS;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property (nonatomic, assign) double rightRespTargetOnS;
@property (nonatomic, assign) char rightRespTargetChar;
@property (nonatomic, assign) char leftRespTargetChar;
@property (nonatomic, assign) double leftRespTargetOnS;
@property (nonatomic, assign) BOOL stimulating;
@property (nonatomic, assign) double trialStartTimeS;
@property (nonatomic, assign) BOOL trialDone;
@property (nonatomic, assign) BOOL validTime;
@property (nonatomic, assign) NSTimeInterval rightArrowResponseS;

- (void)loadTrial;
- (void)makeTrial;
- (TrialDesc)nextTrial;
- (void)reset;
- (void)startStimuli;
- (void)stopAllStimuli;

@end
