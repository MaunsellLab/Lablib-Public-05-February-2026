//
// SDTStateSystem.m
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTStateSystem.h"
#import "SDTEndtrialState.h"
#import "SDTFixonState.h"
#import "SDTIdleState.h"
#import "SDTIntertrialState.h"
#import "SDTFixateState.h"
#import "SDTSaccadeState.h"
#import "SDTPostSaccadeState.h"
#import "SDTStarttrialState.h"
#import "SDTStartStimState.h"
#import "SDTStopState.h"
#import "SDTUtilities.h"

#define kFAProb    0.025
#define kAlpha     ((trial.validTrial) ? 10.0 : 20.0)
#define kBeta      2.0

long            currentStimType;
long            eotCode;            // End Of Trial code
BOOL            tooFastBool;        // used for the bonus reward feature (2013-12-02)
BOOL            fixated;
LLEyeWindow     *fixWindow;
LLEyeWindow     *nonTargetWindow;
SDTStateSystem  *stateSystem;
LLEyeWindow     *targetWindow;
TrialDesc       trial;

@implementation SDTStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the system states
        [self addState:[[SDTEndtrialState alloc] init]];
        [self addState:[[SDTFixateState alloc] init]];
        [self addState:[[SDTFixonState alloc] init]];
        [self addState:[[SDTIdleState alloc] init]];
        [self addState:[[SDTIntertrialState alloc] init]];
        [self addState:[[SDTSaccadeState alloc] init]];
        [self addState:[[SDTPostSaccadeState alloc] init]];
        [self addState:[[SDTStartStimState alloc] init]];
        [self addState:[[SDTStarttrialState alloc] init]];
        [self addState:[[SDTStopState alloc] init]];
        [self setStartState:[self stateNamed:@"SDTIdle"] andStopState:[self stateNamed:@"SDTStop"]];
        
        attendLoc = 1;                                  // Start with left as valid (attend) location
        [controller setLogging:YES];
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

- (void)stop;                                               // stop the system
{
    [controller stop];
}

// Methods related to data events follow:
// Instruct the fake monkey to respond, using appropriate psychophysics.
- (void)fixOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    LLFixTarget *theTarget;
    if ((rand() % 100) < kFAProb * 100.0) { // some fake monkey false alarms
        theTarget = (!trial.nonTargetTrial) ? task.stimuli.nonTargetSpot : task.stimuli.targetSpot;
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(theTarget.azimuthDeg, theTarget.elevationDeg)];
    }
    else {
        float oriChangeDeg = fabs(trial.trialSide[trial.correctLoc].oriChangeDeg);
        if (oriChangeDeg == 0) {            // always correct on a non-target
            oriChangeDeg = 90.0;
        }
        float prob100 = 100.0 * (1.0 - (1.0 - kFAProb) * exp(-exp(log(oriChangeDeg / kAlpha) * kBeta)));
        if ((rand() % 100) < prob100) {
            theTarget = (trial.nonTargetTrial) ? task.stimuli.nonTargetSpot : task.stimuli.targetSpot;
            [task.synthDataDevice setEyeTargetOn:NSMakePoint(theTarget.azimuthDeg, theTarget.elevationDeg)];
        }
    }
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
}

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    attendLoc = 1 -  attendLoc;
    [SDTUtilities updateBlockStatus];
    IDBlockStatus.blocksDone = IDBlockStatus.sidesDone = 0;
    IDBlockStatus.blocksDoneSB = IDBlockStatus.superBlock = 0;
    IDBlockStatus.validInstructDone = IDBlockStatus.invalidInstructDone = 0;
    IDBlockStatus.validDecoyDone = IDBlockStatus.invalidDecoyDone = 0;
    for (long sIndex = 0; sIndex < IDBlockStatus.numOri; sIndex++) {
            for (long oIndex = 0; oIndex < 1; oIndex++) {
            IDBlockStatus.validRepsRemaining[oIndex][sIndex] = IDBlockStatus.validReps[sIndex];
            IDBlockStatus.validStimRepsRemaining[oIndex][sIndex] = IDBlockStatus.validStimReps[sIndex];
           IDBlockStatus.invalidRepsRemaining[oIndex][sIndex] = IDBlockStatus.invalidReps[sIndex];
            IDBlockStatus.invalidStimRepsRemaining[oIndex][sIndex] = IDBlockStatus.invalidStimReps[sIndex];
        }
    }
    IDBlockStatus.repsPerSide = 2 * (IDBlockStatus.validReps[0] + IDBlockStatus.validStimReps[0] +
                        IDBlockStatus.invalidReps[0] + IDBlockStatus.invalidStimReps[0]);
    trialCounter = 0;
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float normalizedValue, baselineValue;
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    
    baselineValue = 0.1;
    normalizedValue = pSD->directionDeg[0] / [[NSUserDefaults standardUserDefaults] floatForKey:kSDTMaxDirChangeDegKey];
    normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [task.synthDataDevice setSpikeRateHz:[SDTUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
    //[task playSoundNamed:@"stimon"]; // Stimulus On sound is turned off
}

- (void)stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:[SDTUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:kSpontRateHz atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

- (void)tries:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long tries;
    [eventData getBytes:&tries length:sizeof(long)];
}

@end
