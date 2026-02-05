/*
IDStimuli.m
Stimulus generation for IncDec
March 29, 2003 JHRM
*/

#import "ID.h"
#import "IDStimuli.h"

NSString *stimulusMonitorID = @"IncDec Stimulus";

@implementation IDStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
}

- (void)doGaborSettings;
{
    [self.backGabor runSettingsDialog];
}

/*
 When the background gabor has a temporal frequency > 0 (drifting or counterphasing), we need to make sure that the
 stimulus gabor has the same phase when it is presented. To do this, in presentStimulus we start with a frame count
 of -2, which lets us set up the stim gabor here in frameRendered, immediately after a frame has been rendered. That
 synchronizes us with the background gabor display, so we can be sure that we won't get a spatial frequency from the
 backGabor that will immediately become stale.

 We can't simply ask the backGabor for its spatial phase, however, because it prepares frames 3 in advance (triple
 buffering). Enabling the stimGabor on frame -2 will cause the stimGabor to be enabled on the next frame (-1), and
 displayed on the frame following that (frame 0).
*/

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;
    double timeNow;
    static double lastRenderTime = -1;
    static double lastMonitorTime = -1;

    // We update the stimulus monitor periodically

    timeNow = [LLSystemUtil getTimeS];
    if (lastRenderTime < 0) {
        lastRenderTime = timeNow;
    }
    else {
        timeNow = [LLSystemUtil getTimeS];
        lastRenderTime = timeNow;
    }
    if (lastMonitorTime < 0 || (timeNow - lastMonitorTime > 300 / task.stimController.frameRateHz)) {
        [self.monitor reset];
        lastMonitorTime = timeNow;
    }
    else {
        [self.monitor recordEvent];
    }
    if (!self.stimulusActive) {                         // nothing to do when no stimulus is active
        return;
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimChangeMinusTwo) {      // Two frames before, we set up the photodiode
                [task.stimController atomicEnable:nil photodiodeFrame:0];
            }
            else if (stimState & kStimChangeMinusOne) {
                if ([task.nidaq start:nidaqTask]) {     // One frame before, we start NIDAQ prommatically
                }
            }
            else if (stimState & kStimChangeStart) {
                self.trialStartFrame = self.backGabor.frameCounter;
                self.stimulusOn = YES;
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulusOn" withData:&trial.stimIndex];
                stimulusOnTimeS = [LLSystemUtil getTimeS];
                [task.digitalOut outputEventName:@"stimulusOn" withData:_stimFrame];
                [task.digitalOut outputEventName:@"stimIndex" withData:trial.stimIndex];
                [task.digitalOut outputEventName:@"visualBasePC" withData:(float)(trial.visualBasePC)];
                [task.digitalOut outputEventName:@"visualStimPC" withData:(float)(trial.visualStimPC)];
                [task.digitalOut outputEventName:@"visualDurMS" withData:(long)(trial.visualDurMS)];
                [task.digitalOut outputEventName:@"powerBaseMW" withData:(float)(trial.powerBaseMW)];
                [task.digitalOut outputEventName:@"powerStimMW" withData:(float)(trial.powerStimMW)];
                if (trial.powerStimMW > 30.0) {
                    [task.digitalOut outputEventName:@"powerStimMW" withData:trial.powerStimMW];
                }
                else {
                    [task.digitalOut outputEventName:@"powerStimUW" withData:trial.powerStimMW * 1000.0];
                }
                [task.digitalOut outputEventName:@"powerDurMS" withData:(long)(trial.powerDurMS)];
                [task.digitalOut outputEventName:@"temporalFreq" withData:(long)(self.backGabor.temporalFreqHz)];
                [task.digitalOut outputEventName:@"spatialFreq" withData:(long)(self.backGabor.spatialFreqCPD)];
                [task.digitalOut outputEventName:@"radius" withData:(long)(self.backGabor.radiusDeg)];
                [task.digitalOut outputEventName:@"sigma" withData:(long)(self.backGabor.sigmaDeg)];
                [task.digitalOut outputEventName:@"azimuth" withData:(long)(self.backGabor.azimuthDeg)];
                [task.digitalOut outputEventName:@"elevation" withData:(long)(self.backGabor.elevationDeg)];
                [task.digitalOut outputEventName:@"orientation" withData:(long)self.backGabor.directionDeg];
            }
            if (stimState & kStimChangeEnd) {
                self.stimulusOn = NO;
                [task.dataDoc putEvent:@"stimulusOff" withData:&_stimFrame];
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.digitalOut outputEventName:@"stimulusOff" withData:_stimFrame];
                self.stimulusActive = self.abortStimuli = NO;
            }
        }
    }
    if (self.abortStimuli) {                // this isn't right -- need a way to abort a changed/pre-changed stimulus
        [self.backGabor abortChange];       // terminate or preempt change
        self.abortStimuli = NO;
    }
    self.stimFrame = self.stimFrame + 1;
}

- (instancetype)init;
{
    float frameRateHz = task.stimController.frameRateHz;

    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / frameRateHz];

    // Create the background gabor and start displaying immediately. We need the backMask because gabors are
    // transparent.

    VisualStimDesc stimDesc = {.name = @"backGabor", .type = kGabor, .owner = (id<LLVisualStimOwner>)self,
                                                        .renderLayer = 0};
    _backGabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_backGabor bindValuesToKeysWithPrefix:@"ID"];
    _backGabor.onFrame = 0;
    _backGabor.offFrame = -1;
    [task.stimController atomicEnable:[NSArray arrayWithObject:_backGabor]];

    _pulseProfile = [[LLPulseProfile alloc] init];
    _rampProfile = [[LLPulseProfile alloc] init];
    return self;
}

- (void)presentStimulus:(TrialDesc *)pTrial;
{
    Gabor *gaborData;

    if (self.stimulusActive) {                          // don't overlap with a current stimulus
        return;
    }
    trial = *pTrial;
    gaborData = self.backGabor.gaborData;
    gaborData->contrast = trial.visualStimPC / 100.0;
    [self.backGabor syncZeroCrossing:gaborData durationFrames:trial.gaborEndFrame - trial.gaborStartFrame];

    self.stimFrame = 0;
    self.abortStimuli = self.stimulusOn = NO;
    self.stimulusActive = YES;
}

- (void)stopAllStimuli;
{
    if (self.stimulusActive) {
        self.abortStimuli = YES;
        while (self.stimulusActive) {};
    }
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindGabor;
{
    self.backGabor.offFrame = [self.backGabor frameCounter];
    [self.backGabor unbindValues];
    self.backGabor = nil;
}

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

@end
