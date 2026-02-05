//
//  MSStateSystem.m
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "MSStateSystem.h"
#import "MSBlockedState.h"
#import "MSDelayState.h"
#import "MSEndtrialState.h"
#import "MSFixonState.h"
#import "MSFixoffState.h"
#import "MSIdleState.h"
#import "MSIntertrialState.h"
#import "MSFixateState.h"
#import "MSGoalonState.h"
#import "MSReactState.h"
#import "MSSaccadeState.h"
#import "MSStarttrialState.h"
#import "MSStopState.h"
#import "MSTooFastState.h"
#import "MSDigitalOut.h"
#import "MSUtilities.h"

#define kFARate     10

long            eotCode;            // End Of Trial code
long            rotCode;            // Result of Trial code (Thomas's custom EOT code)
long            numBonus;           // number of bonus rewards
long            bonusTimerCount;
long            incompleteCode;
BOOL             fixated;
LLEyeWindow        *fixWindow;
LLEyeWindow        *respWindow;
MSStateSystem    *stateSystem;
TrialDesc        trial;
BOOL            isSaccadeEarly;
BOOL            isSaccadeTooFast;
BOOL            redoError;
BOOL            redoIncomplete;

@implementation MSStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the state system's states
        [self addState:[[MSBlockedState alloc] init]];
        [self addState:[[MSDelayState alloc] init]];
        [self addState:[[MSEndtrialState alloc] init]];
        [self addState:[[MSFixonState alloc] init]];
        [self addState:[[MSFixoffState alloc] init]];
        [self addState:[[MSGoalonState alloc] init]];
        [self addState:[[MSIdleState alloc] init]];
        [self addState:[[MSIntertrialState alloc] init]];
        [self addState:[[MSFixateState alloc] init]];
        [self addState:[[MSReactState alloc] init]];
        [self addState:[[MSSaccadeState alloc] init]];
        [self addState:[[MSStarttrialState alloc] init]];
        [self addState:[[MSStopState alloc] init]];
        [self addState:[[MSTooFastState alloc] init]];
        [self setStartState:[self stateNamed:@"MSIdle"] andStopState:[self stateNamed:@"MSStop"]];

        [controller setLogging:NO];

        redoError = NO;
        redoIncomplete = NO;

        fixWindow = [[LLEyeWindow alloc] init];
        [fixWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MSFixWindowWidthDegKey]];
        respWindow = [[LLEyeWindow alloc] init];
        [respWindow setWidthAndHeightDeg:[[NSUserDefaults standardUserDefaults] floatForKey:MSRespWindowWidthDegKey]];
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
    long index;
    
    [MSUtilities updateBlockStatus];
    blockStatus.blocksDone = 0;
    for (index = 0; index < blockStatus.numPositions; index++) {
        blockStatus.repsRemaining[index] = blockStatus.repsPerPosition;
        blockStatus.visualRepsRemaining[index] = blockStatus.visualRepsPerPosition;
    }
    blockStatus.repsDone = 0;
    trialCounter = 0;
    redoError = NO;
    redoIncomplete = NO;
}

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long randPositionIndex;
    float synthSpikeRateHz;
    
    synthSpikeRateHz = 0.1 + 10 * rand() % 10;
    [task.synthDataDevice setSpikeRateHz:[MSUtilities spikeRateFromStimValue:synthSpikeRateHz] atTime:[LLSystemUtil getTimeS]];
 
    // Make a false alarm on some fraction of the trials for the fake monkey
    
    if ((rand() % kFARate) == 0) {                  // FA
        randPositionIndex = rand() % blockStatus.numPositions;
        [task.synthDataDevice setEyeTargetOn:NSMakePoint(blockStatus.azimuthDeg[randPositionIndex], blockStatus.elevationDeg[randPositionIndex])];
    }
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:[MSUtilities spikeRateFromStimValue:0.0] atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long tries;
    
    [eventData getBytes:&tries length:sizeof(long)];
}

@end
