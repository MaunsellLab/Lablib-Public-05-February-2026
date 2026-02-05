//
//  SDSStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "SDSStateSystem.h"
#import "SDSBlockedState.h"
#import "SDSEndtrialState.h"
#import "SDSFixGraceState.h"
#import "SDSFixonState.h"
#import "SDSFixoffState.h"
#import "SDSIdleState.h"
#import "SDSIntertrialState.h"
#import "SDSFixateState.h"
#import "SDSPostSampleState.h"
#import "SDSTargetSpotsState.h"
#import "SDSReactState.h"
#import "SDSSaccadeState.h"
#import "SDSStarttrialState.h"
#import "SDSSampleState.h"
#import "SDSStopState.h"
#import "SDSTestState.h"
#import "SDSDigitalOut.h"
#import "SDSUtilities.h"

#define kFARate     10

long            eotCode;            // End Of Trial code
long            numBonus;           // number of bonus rewards
long            bonusTimerCount;
BOOL            tooFastBool;        // used for the bonus reward feature (2013-12-02)
BOOL            fixated;
LLEyeWindow     *fixWindow;
LLEyeWindow     *nonTargetWindow;
SDSStateSystem  *stateSystem;
LLEyeWindow     *targetWindow;
TrialDesc       trial;

@implementation SDSStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[SDSBlockedState alloc] init]];
        [self addState:[[SDSEndtrialState alloc] init]];
        [self addState:[[SDSFixonState alloc] init]];
        [self addState:[[SDSFixoffState alloc] init]];
        [self addState:[[SDSFixGraceState alloc] init]];
        [self addState:[[SDSIdleState alloc] init]];
        [self addState:[[SDSIntertrialState alloc] init]];
        [self addState:[[SDSFixateState alloc] init]];
        [self addState:[[SDSPostSampleState alloc] init]];
        [self addState:[[SDSReactState alloc] init]];
        [self addState:[[SDSSaccadeState alloc] init]];
        [self addState:[[SDSSampleState alloc] init]];
        [self addState:[[SDSStarttrialState alloc] init]];
        [self addState:[[SDSStopState alloc] init]];
        [self addState:[[SDSTargetSpotsState alloc] init]];
        [self addState:[[SDSTestState alloc] init]];
        [self setStartState:[self stateNamed:@"SDSIdle"] andStopState:[self stateNamed:@"SDSStop"]];
        
        attendLoc = 1; // Temporary change to start left as valid (attend) location
        
        [controller setLogging:YES];
    
        fixWindow = [[LLEyeWindow alloc] init];
        [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSFixWindowWidthDegKey]];
            
        targetWindow = [[LLEyeWindow alloc] init];
        [targetWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSRespWindowWidthDegKey]];
        nonTargetWindow = [[LLEyeWindow alloc] init];
        [nonTargetWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kSDSRespWindowWidthDegKey]];
    }
    return self;
}

- (BOOL) running {

    return controller.running;
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop {                                        // stop the system

    [controller stop];
}

// Methods related to data events follow:

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long sIndex, oIndex;
    
    attendLoc = 1 - attendLoc;
    [SDSUtilities updateBlockStatus];
    IDBlockStatus.blocksDone = IDBlockStatus.sidesDone = 0;
    IDBlockStatus.validInstructDone = IDBlockStatus.invalidInstructDone = 0;
    IDBlockStatus.validDecoyDone = IDBlockStatus.invalidDecoyDone = 0;
    for (sIndex = 0; sIndex < IDBlockStatus.numOri; sIndex++) {
        for (oIndex = 0; oIndex < 2; oIndex++) {
            IDBlockStatus.validRepsRemaining[oIndex][sIndex] = IDBlockStatus.validReps[sIndex];
            IDBlockStatus.validStimRepsRemaining[oIndex][sIndex] = IDBlockStatus.validStimReps[sIndex];
           IDBlockStatus.invalidRepsRemaining[oIndex][sIndex] = IDBlockStatus.invalidReps[sIndex];
            IDBlockStatus.invalidStimRepsRemaining[oIndex][sIndex] = IDBlockStatus.invalidStimReps[sIndex];
        }
    }
    IDBlockStatus.repsPerSide = 4 * (IDBlockStatus.validReps[0] + IDBlockStatus.validStimReps[0] +
                        IDBlockStatus.invalidReps[0] + IDBlockStatus.invalidStimReps[0]);
    trialCounter = 0;
}

- (void) stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float normalizedValue, baselineValue;
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    
    baselineValue = 0.1;
    normalizedValue = pSD->directionDeg[0] / [[NSUserDefaults standardUserDefaults] floatForKey:kSDSMaxDirChangeDegKey];
    normalizedValue = (normalizedValue + baselineValue) / (1.0 + baselineValue);
    [task.synthDataDevice setSpikeRateHz:[SDSUtilities spikeRateFromStimValue:normalizedValue] atTime:[LLSystemUtil getTimeS]];
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:[SDSUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long tries;
    
    [eventData getBytes:&tries length:sizeof(long)];
}

@end
