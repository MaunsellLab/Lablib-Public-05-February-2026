//
// MTDStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "MTDStateSystem.h"
#import "MTDUtilities.h"
#import "MTND.h"
#import <Lablib/LLSystemUtil.h>

#import "MTDEndtrialState.h"
#import "MTDFixonState.h"
#import "MTDIdleState.h"
#import "MTDIntertrialState.h"
#import "MTDFixateState.h"
#import "MTDSaccadeState.h"
#import "MTDStarttrialState.h"
#import "MTDStimulate.h"
#import "MTDStopState.h"

#define kAlpha          30.0
#define kBeta           5.0
#define kMaxPrefRateHz  100.0
#define kMaxNullRateHz  10.0
#define kSpontRateHz    5.0

@interface MTDStateSystem()

@property long photodiodeTimeMS;

@end

long lastSpikeTimesMS[2];
long lastRFStimOnIndex = -1;
double lastStimOnTimeS = -1;

@implementation MTDStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        // initialize & add the state system's states
        [self addState:[[MTDEndtrialState alloc] init]];
        [self addState:[[MTDFixonState alloc] init]];
        [self addState:[[MTDIdleState alloc] init]];
        [self addState:[[MTDIntertrialState alloc] init]];
        [self addState:[[MTDStimulate alloc] init]];
        [self addState:[[MTDFixateState alloc] init]];
        [self addState:[[MTDSaccadeState alloc] init]];
        [self addState:[[MTDStarttrialState alloc] init]];
        [self addState:[[MTDStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MTDIdle"] andStopState:[self stateNamed:@"MTDStop"]];
    }
    return self;
}

- (BOOL)running;
{
    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS;            // start the system running
{
    return [controller startWithCheckIntervalMS:checkMS];
}

- (void)stop;
{
    [controller stop];
}

// MARK: Lablib event handlers

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
}

- (void)photodiodeTime:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    self.photodiodeTimeMS = *(long *)eventData.bytes;
    [task.synthDataDevice putSpikesForChannel:0 rateHz:kSpontRateHz startTimeMS:0 durationMS:self.photodiodeTimeMS];
    [task.synthDataDevice putSpikesForChannel:1 rateHz:kSpontRateHz startTimeMS:0 durationMS:self.photodiodeTimeMS];
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

// Adjust synthetic spike rate based only on RF stimuli
- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    // Make a few false alarms
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    if (pSD->stimLoc == kTaskGabor) {
        long interstimMS = [[NSUserDefaults standardUserDefaults] integerForKey:kMTDInterstimMSKey];
        long stimPeriodMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / task.stimController.frameRateHz + interstimMS;
        if ((rand() % (100000 / stimPeriodMS)) == 0) {
            [task.synthDataDevice setEyeTargetOn:NSMakePoint(task.respWindow.azimuthDeg, task.respWindow.elevationDeg)];
        }
    }
    else if (pSD->stimLoc == kRFGabor0) {
        float ratesHz[kNumStimTypes] = {kSpontRateHz, kMaxNullRateHz, kMaxPrefRateHz};
        BOOL c0 = pSD->centerIndex != kNoStim;
        BOOL c1 = pSD->offsetIndex != kNoStim;
        if (c0 || c1) {
            long stepsFromCenter = (task.pBS->numOffsets <= 1) ?
                                                0 : (pSD->stepIndex - 1) % ((task.pBS->numOffsets - 1) / 2);
            float centerRateHz = MAX(kSpontRateHz, ratesHz[pSD->centerIndex] * c0);
            float offsetRateHz = MAX(kSpontRateHz, ratesHz[pSD->offsetIndex] * (1.0 - stepsFromCenter / 3.0) * c1);
            float rateHz = (centerRateHz + offsetRateHz) / (c0 + c1);
            [task.synthDataDevice setSpikeRateHz:rateHz channel:0];
            lastRFStimOnIndex = pSD->stimIndex;
            lastStimOnTimeS = [LLSystemUtil getTimeS];
        }
    }
}

- (void)stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    if (lastRFStimOnIndex == *(long *)eventData.bytes) {
        [task.synthDataDevice setSpikeRateHz:kSpontRateHz channel:0];
    }
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(task.respWindow.azimuthDeg, task.respWindow.elevationDeg)];
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    lastStimOnTimeS = -1;
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:kSpontRateHz atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
