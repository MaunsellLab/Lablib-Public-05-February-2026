//
// GARFStateSystem.m
//
// Copyright 2006-2026 All rights reserved.
//

#import "GARFStateSystem.h"
#import "GARFUtilities.h"
#import "GaborARFMap.h"
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

#import "GARFEndtrialState.h"
#import "GARFFixonState.h"
#import "GARFIdleState.h"
#import "GARFIntertrialState.h"
#import "GARFFixateState.h"
#import "GARFSaccadeState.h"
#import "GARFStarttrialState.h"
#import "GARFStimulate.h"
#import "GARFStopState.h"

#define kMaxRateHz      100.0
#define kSpontRateHz    5.0

@interface GARFStateSystem()

@property long photodiodeTimeMS;
@property MapSettings settings;

@end

long lastSpikeTimesMS[2];

@implementation GARFStateSystem

- (instancetype)init;
{
    if ((self = [super init]) != nil) {

// create & initialize the state system's states

        [self addState:[[GARFEndtrialState alloc] init]];
        [self addState:[[GARFFixonState alloc] init]];
        [self addState:[[GARFIdleState alloc] init]];
        [self addState:[[GARFIntertrialState alloc] init]];
        [self addState:[[GARFStimulate alloc] init]];
        [self addState:[[GARFFixateState alloc] init]];
        [self addState:[[GARFSaccadeState alloc] init]];
        [self addState:[[GARFStarttrialState alloc] init]];
        [self addState:[[GARFStopState alloc] init]];
        [self setStartState:[self stateNamed:@"GARFIdle"] andStopState:[self stateNamed:@"GARFStop"]];
        [task.respWindow setRadiusDeg:[[NSUserDefaults standardUserDefaults] floatForKey:kGARFRespWindowWidthDegKey] / 2.0];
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

// Methods related to data events follow:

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
    [GARFUtilities updateBlockStatus];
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
    StimForSpike spikeStims[kSpikeStims] = {[[NSUserDefaults standardUserDefaults] integerForKey:kGARFSpike0StimKey],
                                            [[NSUserDefaults standardUserDefaults] integerForKey:kGARFSpike1StimKey]};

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
                                                                        arrayForKey:@"GARFStimTableCounts"][0];
    _settings.azimuthDeg.n = [countsDict[@"azimuthCount"] intValue];
    _settings.elevationDeg.n = [countsDict[@"elevationCount"] intValue];
    _settings.sigmaDeg.n = [countsDict[@"sigmaCount"] intValue];
    _settings.spatialFreqCPD.n = [countsDict[@"spatialFreqCount"] intValue];
    _settings.directionDeg.n = [countsDict[@"orientationCount"] intValue];
    _settings.contrastPC.n = [countsDict[@"contrastCount"] intValue];
    _settings.temporalFreqHz.n = [countsDict[@"temporalFreqCount"] intValue];
    _settings.toneIntensity.n = [countsDict[@"toneIntensityCount"] intValue];
}

- (void)trialEnd:(NSData *)eventData eventTime:(NSNumber *)eventTime;
{
    [task.synthDataDevice setSpikeRateHz:0.0 atTime:[LLSystemUtil getTimeS]];
    [task.synthDataDevice setEyeTargetOff];
    [task.synthDataDevice doLeverUp];
}

@end
