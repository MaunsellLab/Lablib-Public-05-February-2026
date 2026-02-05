/*
MSStimuli.m
Stimulus generation for MemorySaccade
March 29, 2003 JHRM
*/

#import "MS.h"
#import "MSStimuli.h"
#import <Lablib/LLVisualStimParams.h>
#import <unistd.h>

#define kStimulusMonitorID      @"MemorySaccade Stimulus"

@interface MSStimuli()
{
    BOOL abortStimuli;
    long fixOffFrame;
    LLFixTarget *fixSpot;
    long goalOffFrame;
    long goalOnFrame;
    LLFixTarget *goalSpot;
    StimDesc stimDescs;
    long stimFrame;
    BOOL startDisplay;
    NSMutableArray *stimList;
}

@property (nonatomic, assign) long trialStartTimeS;
@property (nonatomic, assign) TrialDesc trial;

@end

@implementation MSStimuli

- (void)cleanup;
{
    [msTask.monitorController removeMonitorWithID:kStimulusMonitorID];
    stimList = nil;
    fixSpot = nil;
    goalSpot = nil;
}

- (void)doFixSettings;
{
    [fixSpot runSettingsDialog];
}


- (void)doGoalSettings;
{
    [goalSpot runSettingsDialog];
}

// We don't know when the subject will fixate, so the duration of the fixspot display is left open ended for now
- (void)fixSpotOn;
{
    if (!self.stimulusOn) {
        msTask.stimController.scaleOffsetDeg = msTask.eyeCalibrator.offsetDeg;
        [msTask.stimController scaleDisplay];
        stimFrame = 0;
        fixSpot.onFrame = 0;
        fixSpot.offFrame = -1;
        _stimulusOn = YES;
        abortStimuli = NO;
        [msTask.stimController atomicEnable:[NSArray arrayWithObject:fixSpot]];
    }
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    if (!self.stimulusOn) {
        return;
    }
    if (stimFrame == 0) {
        [self.monitor reset];
        if ([msTask.dataController syntheticPhotodiode]) {
            long diodeTimeMS = ([LLSystemUtil getTimeS] - self.trialStartTimeS) * 1000;
            [msTask.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];    // testing purposes only
        }
    }
    else {
        [self.monitor recordEvent];
    }
    // If the animal has fixated we need to set up the stimulus sequence
    if (startDisplay) {
        [msTask.stimController atomicEnable:[NSArray arrayWithObject:goalSpot]];
        fixSpot.offFrame = fixSpot.frameCounter + goalSpot.offFrame + msTask.pT->delayMS / 1000.0 *
            msTask.stimController.frameRateHz;
        [msTask.behaveMonitor markPrestimStart];
        startDisplay = NO;
    }
    for (long index = 0; index < states.count; index++) {
        long stimState = ((NSNumber *)states[index]).longValue;
        if (stimState & kStimOn) {
            if (stimuli[index] == fixSpot) {
                [msTask.dataDoc putEvent:@"fixOn"];
                [msTask.digitalOut outputEventName:@"fixOn" withData:kFixOnDigitOutCode];
                [msTask.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
           }
            else if (stimuli[index] == goalSpot) {
                [msTask.dataDoc putEvent:@"goalOn"];
                [msTask.dataDoc putEvent:@"stimulus" withData:&stimDescs];
                [msTask.dataDoc putEvent:@"stimulusOnFrame" withData:&stimFrame];
                [msTask.digitalOut outputEventName:@"targetOn" withData:0];
                [msTask.digitalOut outputEventName:@"stimulusOn" withData:kGoalOnDigitOutCode];
            }
        }
        else if (stimState & kStimOff) {
            if (stimuli[index] == fixSpot) {
                [msTask.behaveMonitor markTargetOn];
                [msTask.dataDoc putEvent:@"fixOff"];
                [msTask.digitalOut outputEventName:@"fixOff" withData:kFixOffDigitOutCode];
                [msTask.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
            }
            else if (stimuli[index] == goalSpot) {
                [msTask.dataDoc putEvent:@"stimulusOffFrame" withData:&stimFrame];
                [msTask.dataDoc putEvent:@"targetOff"];       
                [msTask.dataDoc putEvent:@"goalOff"];
                [msTask.digitalOut outputEventName:@"stimulusOff" withData:kGoalOffDigitOutCode];
            }
        }
    }
    if (abortStimuli) {
        [msTask.stimController disable:[NSArray arrayWithObjects:fixSpot, goalSpot, nil]];
        _stimulusOn = abortStimuli = NO;
    }
    stimFrame++;
}

- (instancetype)init;
{
    float frameRateHz = msTask.stimController.frameRateHz; 
    
    if (!(self = [super init])) {
        return nil;
    }
    _stimulusOn = NO;
    _monitor = [[LLIntervalMonitor alloc] initWithID:kStimulusMonitorID description:@"Stimulus frame intervals"];
    [_monitor setTargetIntervalMS:1000.0 / frameRateHz];
    [msTask.monitorController addMonitor:_monitor];
    stimList = [[NSMutableArray alloc] init];
    
    VisualStimDesc stimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    fixSpot = (LLFixTarget *)[msTask.stimController newVisualStimulus:stimDesc];
    [fixSpot bindValuesToKeysWithPrefix:@"MSFix"];
    goalSpot = (LLFixTarget *)[msTask.stimController newVisualStimulus:stimDesc];
    [goalSpot bindValuesToKeysWithPrefix:@"MSTargetSpot"]; // Thomas: who uses the "MSTargetSpot" prefix
    return self;
}

// Set stimulus drawing parameters
- (void)makeStimuli;
{
    [goalSpot setAzimuthDeg:msTask.pT->azimuthDeg elevationDeg:msTask.pT->elevationDeg];
    goalSpot.foreColor = [goalSpot.foreColor colorWithAlphaComponent:1.0];
    
    float goalDurMS = (msTask.pT->goalRemains || msTask.pT->visuallyGuided) ?
                            msTask.pT->goalDurMS + msTask.pT->delayMS + 5000 : msTask.pT->goalDurMS;
    stimDescs.stimFrames = ceil(goalDurMS / 1000.0 * msTask.stimController.frameRateHz);
    stimDescs.azimuthDeg = msTask.pT->azimuthDeg;
    stimDescs.elevationDeg = msTask.pT->elevationDeg;
    stimDescs.outerRadiusDeg = goalSpot.outerRadiusDeg;
    stimDescs.innerRadiusDeg = goalSpot.innerRadiusDeg;
    stimDescs.shape = goalSpot.shape;
    stimDescs.delayAlpha = msTask.pT->delayAlpha;
}

- (void)startTargetSequence;
{
    float frameRateHz = msTask.stimController.frameRateHz;
    // Load the goal display period
    LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
    stimParams.onFrame = 0;
    long firstOffFrame = stimParams.onFrame + msTask.pT->goalDurMS / 1000.0 * frameRateHz;
    stimParams.offFrame     = firstOffFrame;
    stimParams.foreColor    = [goalSpot.foreColor colorWithAlphaComponent:1.0];
    stimParams.azimuthDeg   = stimDescs.azimuthDeg;
    stimParams.elevationDeg = stimDescs.elevationDeg;
    stimParams.radiusDeg    = goalSpot.outerRadiusDeg;

    // if the goal is to persist during the delay, set that up
    NSMutableArray *goalStimList = [NSMutableArray arrayWithObject:stimParams];
    if (msTask.pT->goalRemains) {
        stimParams = [[LLVisualStimParams alloc] init];
        stimParams.onFrame = firstOffFrame;
        stimParams.offFrame = LONG_MAX;
        stimParams.foreColor = [goalSpot.foreColor colorWithAlphaComponent:msTask.pT->delayAlpha];
        [goalStimList addObject:stimParams];
    }
    [goalSpot setStimSequence:goalStimList];
    startDisplay = YES;
    NSArray *names = [NSArray arrayWithObjects:@"azimuth", @"elevation", @"radius", @"goalDurMS", @"delayMS", nil];
    float data[] = {stimParams.azimuthDeg, stimParams.elevationDeg, stimParams.radiusDeg, msTask.pT->goalDurMS, msTask.pT->delayMS};
    [msTask.digitalOut outputEventNames:names withData:data];
}

// Stop on-going stimulation and clear the display
- (void)stopAllStimuli;
{
    [msTask.stimController disable:[NSArray arrayWithObjects:fixSpot, goalSpot, nil]];

    if (self.stimulusOn) {
        abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

@end
