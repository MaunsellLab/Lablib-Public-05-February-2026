//
// GRFStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRFStateSystem.h"
#import "GRFUtilities.h"
#import "GaborRFMap.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

#import "GRFEndtrialState.h"
#import "GRFFixonState.h"
#import "GRFIdleState.h"
#import "GRFIntertrialState.h"
#import "GRFFixateState.h"
#import "GRFSaccadeState.h"
#import "GRFStarttrialState.h"
#import "GRFStimulate.h"
#import "GRFStopState.h"

#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface GRFStateSystem()

@property long photodiodeTimeMS;
@property MapSettings settings;

@end

long lastSpikeTimesMS[2];

@implementation GRFStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[GRFEndtrialState alloc] init]];
        [self addState:[[GRFFixonState alloc] init]];
        [self addState:[[GRFIdleState alloc] init]];
        [self addState:[[GRFIntertrialState alloc] init]];
        [self addState:[[GRFStimulate alloc] init]];
        [self addState:[[GRFFixateState alloc] init]];
        [self addState:[[GRFSaccadeState alloc] init]];
        [self addState:[[GRFStarttrialState alloc] init]];
        [self addState:[[GRFStopState alloc] init]];
        [self setStartState:[self stateNamed:@"GRFIdle"] andStopState:[self stateNamed:@"GRFStop"]];
        [task.respWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kGRFRespWindowWidthDegKey] / 2.0];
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
    lastSpikeTimesMS[0] = lastSpikeTimesMS[1] = self.photodiodeTimeMS;
}

// Make a block status object that contains the number of blocks to do and how many 
// trials of each type have been done (initialized to zero).

- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [GRFUtilities updateBlockStatus];
    blockStatus.blocksDone = blockStatus.instructDone = 0;
    for (long index = 0; index < blockStatus.changes; index++) {
        blockStatus.validRepsDone[index] = blockStatus.invalidRepsDone[index] = 0;
    }
    [task.mapStimTable0 reset];
    [task.mapStimTable1 reset];
    mappingBlockStatus = [task.mapStimTable0 mappingBlockStatus];
}

// Adjust spike rate based only on mapping stim 0
- (void)stimDesc:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    float factor;
    long stimSide;
    StimForSpike spikeStims[kSpikeStims] = {[[NSUserDefaults standardUserDefaults] integerForKey:kGRFSpike0StimKey],
                                            [[NSUserDefaults standardUserDefaults] integerForKey:kGRFSpike1StimKey]};

    StimDesc *pSD = (StimDesc *)eventData.bytes;
    if (pSD->gaborIndex == kTaskGabor) {
        return;
    }
    if (pSD->gaborIndex == kMapGabor0) {
        factor = -1;
        stimSide = kLeftStim;
    }
    else if (pSD->gaborIndex == kMapGabor1) {
        factor = 1;
        stimSide = kRightStim;
    }
    else {
        return;                                                     // do nothing with task stimulus
    }
    float firingRateHz = kMaxRateHz;
    if (self.settings.azimuthDeg.n > 1) {
        firingRateHz *= MAX(0, 1.0 - fabs(pSD->azimuthDeg - 2.0 * factor) / 2.0);
    }
    if (self.settings.elevationDeg.n > 1) {
        firingRateHz *= MAX(0, 1.0 - fabs(pSD->elevationDeg - -2.0) / 2.0);
    }
    if (self.settings.directionDeg.n > 1) {
        firingRateHz *= MAX(0, cos((pSD->directionDeg - 180 - 60 * factor) / kDegPerRadian));
    }
    if (self.settings.temporalFreqHz.n > 1) {                       // 8 degrees per second
        firingRateHz *= MAX(0, 1.0 - fabs((pSD->temporalFreqHz / pSD->spatialFreqCPD) - 8) / 8);
    }
    long stimStartMS = pSD->frameRendered * 1000.0 / pSD->frameRateHz + self.photodiodeTimeMS;
    long stimDurMS = (pSD->stimOffFrame - pSD->stimOnFrame) * 1000.0 / pSD->frameRateHz;
    for (long spikeChannel = 0; spikeChannel < 2; spikeChannel++) {
        if (spikeStims[spikeChannel] == stimSide) {
            [task.synthDataDevice putSpikesForChannel:spikeChannel rateHz:kSpontRateHz
                startTimeMS:lastSpikeTimesMS[spikeChannel] durationMS:stimStartMS - lastSpikeTimesMS[spikeChannel]];
            [task.synthDataDevice putSpikesForChannel:spikeChannel rateHz:firingRateHz
                                          startTimeMS:stimStartMS durationMS:stimDurMS];
        }
    }
    lastSpikeTimesMS[stimSide] = stimStartMS + stimDurMS;
}

- (void)targetOn:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setEyeTargetOn:NSMakePoint(task.respWindow.azimuthDeg, task.respWindow.elevationDeg)];
}

-(void)trial:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setOffsetDeg:task.eyeCalibrator.calibrationOffsetPointDeg];
    NSDictionary *countsDict = (NSDictionary *)[[NSUserDefaults standardUserDefaults]
                                                                        arrayForKey:@"GRFStimTableCounts"][0];
    _settings.azimuthDeg.n = [countsDict[@"azimuthCount"] intValue];
    _settings.elevationDeg.n = [countsDict[@"elevationCount"] intValue];
    _settings.sigmaDeg.n = [countsDict[@"sigmaCount"] intValue];
    _settings.spatialFreqCPD.n = [countsDict[@"spatialFreqCount"] intValue];
    _settings.directionDeg.n = [countsDict[@"orientationCount"] intValue];
    _settings.contrastPC.n = [countsDict[@"contrastCount"] intValue];
    _settings.temporalFreqHz.n = [countsDict[@"temporalFreqCount"] intValue];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:0.0 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
