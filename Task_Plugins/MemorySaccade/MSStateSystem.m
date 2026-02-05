//
// MSStateSystem.m
//
// Copyright 2006-2024. All rights reserved.
//
#import "MSStateSystem.h"
#import "MSEndtrialState.h"
#import "MSFixonState.h"
#import "MSIdleState.h"
#import "MSIntertrialState.h"
#import "MSFixateState.h"
#import "MSStarttrialState.h"
#import "MSStopState.h"
#import "MSSaccadeState.h"
#import "MSTargetStartState.h"
#import "MSUtilities.h"

#define kFARate     10
#define kSpontRate  5

long            incompleteCode;
MSStateSystem   *stateSystem;
BOOL            redoError;
BOOL            redoIncomplete;
long            eotCode;            // End Of Trial code

@implementation MSStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the state system's states
        [self addState:[[MSEndtrialState alloc] init]];
        [self addState:[[MSFixonState alloc] init]];
        [self addState:[[MSIdleState alloc] init]];
        [self addState:[[MSIntertrialState alloc] init]];
        [self addState:[[MSFixateState alloc] init]];
        [self addState:[[MSStarttrialState alloc] init]];
        [self addState:[[MSSaccadeState alloc] init]];
        [self addState:[[MSTargetStartState alloc] init]];
        [self addState:[[MSStopState alloc] init]];
        [self setStartState:[self stateNamed:@"MSIdle"] andStopState:[self stateNamed:@"MSStop"]];
        redoError = redoIncomplete = NO;
        }
    return self;
}

- (BOOL) running;
{
    return controller.running;
}

- (BOOL) startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void) stop {                                        // stop the system

    [controller stop];
}

// MARK: Lablib event handlers


- (void)goalOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [msTask.synthDataDevice setSpikeRateHz:kSpontRate atTime:[LLSystemUtil getTimeS]];
}

- (void)goalOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float synthSpikeRateHz = kSpontRate + 10.0 * (msTask.pBS->numPositions / 2.0 -
                                        fabs(msTask.pBS->numPositions / 2.0 - (msTask.pT->positionIndex + 1)));
    [msTask.synthDataDevice setSpikeRateHz:synthSpikeRateHz atTime:[LLSystemUtil getTimeS]];
 
    // Make a false alarm on some fraction of the trials for the fake monkey
    if ((rand() % kFARate) == 0) {                  // FA
        long randPositionIndex = rand() % msTask.pBS->numPositions;
        [msTask.synthDataDevice setEyeTargetOn:NSMakePoint(msTask.pBS->azimuthDeg[randPositionIndex], msTask.pBS->elevationDeg[randPositionIndex])];
    }
}

- (void)fixOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [msTask.synthDataDevice setEyeTargetOn:NSMakePoint(msTask.pT->azimuthDeg, msTask.pT->elevationDeg)];
}

- (void)fixOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [msTask.synthDataDevice setEyeTargetOn:NSMakePoint(0, 0)];
}

// Make a block status object that contains the number of blocks to do and how many
// trials of each type have been done (initialized to zero).
- (void) reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    long index;
    
    [MSUtilities updateBlockStatus];
    msTask.pBS->blocksDone = 0;
    for (index = 0; index < msTask.pBS->numPositions; index++) {
        msTask.pBS->repsRemaining[index] = msTask.pBS->repsPerPosition;
        msTask.pBS->visualRepsRemaining[index] = msTask.pBS->visualRepsPerPosition;
    }
    msTask.pBS->repsDone = msTask.trialCounter = 0;
    redoError = redoIncomplete = NO;
}

- (void)saccade:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [msTask.synthDataDevice setSpikeRateHz:20 atTime:[LLSystemUtil getTimeS]];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [msTask.synthDataDevice setSpikeRateHz:kSpontRate atTime:[LLSystemUtil getTimeS]];
    [msTask.synthDataDevice setEyeTargetOff];
    [msTask.synthDataDevice doLeverUp];
}

@end
