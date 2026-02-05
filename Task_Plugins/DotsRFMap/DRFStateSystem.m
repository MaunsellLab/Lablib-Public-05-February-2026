//
// DRFStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "DRFStateSystem.h"
#import "DRFUtilities.h"
#import "DotsRFMap.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

#import "DRFEndtrialState.h"
#import "DRFFixonState.h"
#import "DRFIdleState.h"
#import "DRFIntertrialState.h"
#import "DRFFixateState.h"
#import "DRFStarttrialState.h"
#import "DRFStimulate.h"
#import "DRFStopState.h"

#define kMaxRateHz      100.0
#define kSpontRateHz    10.0

@interface DRFStateSystem()

@property long photodiodeTimeMS;
@property MapSettings settings;

@end

long lastSpikeTimesMS;

@implementation DRFStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

        // create & initialize the state system's states
        [self addState:[[DRFEndtrialState alloc] init]];
        [self addState:[[DRFFixonState alloc] init]];
        [self addState:[[DRFIdleState alloc] init]];
        [self addState:[[DRFIntertrialState alloc] init]];
        [self addState:[[DRFFixateState alloc] init]];
        [self addState:[[DRFStarttrialState alloc] init]];
        [self addState:[[DRFStimulate alloc] init]];
        [self addState:[[DRFStopState alloc] init]];
        [self setStartState:[self stateNamed:@"DRFIdle"] andStopState:[self stateNamed:@"DRFStop"]];
    }
    return self;
}

- (BOOL)running {

    return controller.running;
}

- (BOOL)startWithCheckIntervalMS:(double)checkMS {            // start the system running

    return [controller startWithCheckIntervalMS:checkMS];
}

- (void)stop {                                        // stop the system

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
    lastSpikeTimesMS = self.photodiodeTimeMS;
}

// Adjust spike rate based only on mapping stimulus
- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    StimDesc *pSD = (StimDesc *)eventData.bytes;
    float firingRateHz = kMaxRateHz - kSpontRateHz;
    long spikeChannel = [[NSUserDefaults standardUserDefaults] integerForKey:kDRFSpikeChannelKey];
    if (self.settings.azimuthDeg.n > 1) {
        firingRateHz *= MAX(0, 1.0 - fabs(pSD->azimuthDeg - 2.2) / 3.0);
    }
    if (self.settings.elevationDeg.n > 1) {
        firingRateHz *= MAX(0, 1.0 - fabs(pSD->elevationDeg + 0.8) / 3.0);
    }
    if (self.settings.directionDeg.n > 1) {
        firingRateHz *= MAX(0, cos((pSD->directionDeg - 215) * kRadiansPerDeg));
    }
    if (self.settings.speedDPS.n > 1) {                       // 8 degrees per second
        firingRateHz *= MAX(0, 1.0 - fabs((pSD->speedDPS - 8) / 8));
    }
    if (self.settings.radiusDeg.n > 1) {                       // 2 degrees
        firingRateHz *= MAX(0, 1.0 - fabs((pSD->radiusDeg - 2) / 2));
    }
    firingRateHz += kSpontRateHz + (rand() % (long)MAX(2, firingRateHz * 0.1));
    long stimStartMS = pSD->frameRendered * 1000.0 / pSD->frameRateHz + self.photodiodeTimeMS;
    long stimDurMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / pSD->frameRateHz;
    [task.synthDataDevice putSpikesForChannel:spikeChannel rateHz:kSpontRateHz
        startTimeMS:lastSpikeTimesMS durationMS:stimStartMS - lastSpikeTimesMS];
    [task.synthDataDevice putSpikesForChannel:spikeChannel rateHz:firingRateHz
                                  startTimeMS:stimStartMS durationMS:stimDurMS];
    lastSpikeTimesMS = stimStartMS + stimDurMS;
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults]
                                                                        arrayForKey:@"DRFStimTableCounts"][0];
    _settings.azimuthDeg.n = [countsDict[@"azimuthCount"] intValue];
    _settings.elevationDeg.n = [countsDict[@"elevationCount"] intValue];
    _settings.directionDeg.n = [countsDict[@"directionCount"] intValue];
    _settings.speedDPS.n = [countsDict[@"speedCount"] intValue];
    _settings.radiusDeg.n = [countsDict[@"radiusCount"] intValue];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:0.0 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
