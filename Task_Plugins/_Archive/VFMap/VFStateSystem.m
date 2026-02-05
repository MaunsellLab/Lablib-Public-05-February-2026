//
//  VFStateSystem.m
//  Experiment
//
//  Copyright 2006-2023 All rights reserved.
//

#import "VFStateSystem.h"
#import "VFUtilities.h"
#import "VFMap.h"
#import "VFEndtrialState.h"
#import "VFIdleState.h"
#import "VFIntertrialState.h"
#import "VFStarttrialState.h"
#import "VFStimulate.h"
#import "VFStopState.h"
#import <Lablib/LLStateSystem.h>
#import <Lablib/LLSystemUtil.h>

long            eotCode;

@implementation VFStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[VFEndtrialState alloc] init]];
        [self addState:[[VFIdleState alloc] init]];
        [self addState:[[VFIntertrialState alloc] init]];
        [self addState:[[VFStimulate alloc] init]];
        [self addState:[[VFStarttrialState alloc] init]];
        [self addState:[[VFStopState alloc] init]];
        [self setStartState:[self stateNamed:@"VFIdle"] andStopState:[self stateNamed:@"VFStop"]];
        [controller setLogging:NO];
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
    mappingBlockStatus.blockLimit = [[NSUserDefaults standardUserDefaults] integerForKey:kVFMappingBlocksKey];
    [task.mapStimTable reset];
    mappingBlockStatus = [task.mapStimTable mappingBlockStatus];
    trialCounter = 0;
}

#define kMaxRate        100.0
#define kSpontRate      1.0

// Adjust based only on stim 0

- (void)stimulus:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float firingRateHz;
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    
    firingRateHz = kMaxRate;
    firingRateHz *= (fabs(pSD->directionDeg - 90.0) < 45.0) ? 1.0 : 0.5;
    firingRateHz *= (fabs(fabs(pSD->azimuthDeg) - 5.0) < 2.5) ? 1.0 : 0.5;
    firingRateHz *= (fabs(fabs(pSD->elevationDeg) - 5.0) < 2.5) ? 1.0 : 0.5;
    firingRateHz *= (fabs(pSD->spatialFreqCPD - 1.0) < 0.5) ? 1.0 : 0.5;
    firingRateHz *= (fabs(pSD->sigmaDeg - 0.5) < 0.25) ? 1.0 : 0.5;
    [task.synthDataDevice setSpikeRateHz:firingRateHz atTime:[LLSystemUtil getTimeS]];
}

- (void) stimulusOff:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:kSpontRate atTime:[LLSystemUtil getTimeS]];
}

- (void) tries:(NSData *)eventData eventTime:(NSNumber *)eventTime {

    long tries;
    
    [eventData getBytes:&tries length:sizeof(long)];
}

@end
