/*
TOStimuli.m
Stimulus generation for TwoOpto
March 29, 2003 JHRM
*/

#import "TO.h"
#import "TOStimuli.h"

#define kDefaultDisplayIndex    1         // Index of stim display when more than one display
#define kMainDisplayIndex       0        // Index of main stimulus display
#define kPixelDepthBits         32        // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"TwoOpto Stimulus";

@implementation TOStimuli

long startFrame;                        // count for first frame in stimulus of trial

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                         // must force unbinding to complete before TwoOpto unloads settings
}

- (void)doGaborSettings;
{
    [self.gabor runSettingsDialog];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (!self.stimulusOn) {
        return;
    }
    if (self.stimFrame == 0) {
        [self.monitor reset];
        startFrame = frame;
        self.stimSequenceUnderway = YES;
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                [task.behaveMonitor markTargetOn];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulusOn" withData:&trial.stimulusIndex];
                [task.digitalOut outputEventName:@"stimulusOn" withData:frame - startFrame];
                [task.digitalOut outputEventName:@"preStimDurMS" withData:trial.preStimMS];
                [task.digitalOut outputEventName:@"stimIndex" withData:trial.stimulusIndex];
                [task.digitalOut outputEventName:@"visualStimPC" withData:trial.contrastPC];
                [task.digitalOut outputEventName:@"visualDurMS" withData:trial.visualDurMS];
                [task.digitalOut outputEventName:@"optoDelay" withData:trial.opto0DelayMS];
                [task.digitalOut outputEventName:@"rampDurMS" withData:trial.opto0RampMS];
                if (trial.opto0PowerMW > 30.0) {
                    [task.digitalOut outputEventName:@"powerStimMW" withData:trial.opto0PowerMW];
                }
                else {
                    [task.digitalOut outputEventName:@"powerStimUW" withData:trial.opto0PowerMW * 1000.0];
                }
                // FIXME: Need to change @"opto1DelayMS" to different name
                [task.digitalOut outputEventName:@"powerDurMS" withData:trial.opto0DurMS];
                [task.digitalOut outputEventName:@"opto1DelayMS" withData:trial.opto1DelayMS];
                if (trial.opto1PowerMW > 30.0) {
                    [task.digitalOut outputEventName:@"opto1PowerMW" withData:trial.opto1PowerMW];
                }
                else {
                    [task.digitalOut outputEventName:@"opto1PowerMW" withData:trial.opto1PowerMW * 1000.0];
                }
                [task.digitalOut outputEventName:@"opto1DurMS" withData:trial.opto1DurMS];
                [task.digitalOut outputEventName:@"temporalFreq" withData:self.gabor.temporalFreqHz];
                [task.digitalOut outputEventName:@"spatialFreq" withData:self.gabor.spatialFreqCPD];
                [task.digitalOut outputEventName:@"radius" withData:self.gabor.radiusDeg];
                [task.digitalOut outputEventName:@"sigma" withData:self.gabor.sigmaDeg];
                [task.digitalOut outputEventName:@"azimuth" withData:self.gabor.azimuthDeg];
                [task.digitalOut outputEventName:@"elevation" withData:self.gabor.elevationDeg];
                [task.digitalOut outputEventName:@"orientation" withData:self.gabor.directionDeg];
            }
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.dataDoc putEvent:@"stimulusOff" withData:&trial.stimulusIndex];
                [self.gabor directSetContrast:self.originalContrast];                    // Restore gabor directions
                [task.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                self.stimulusOn = NO;
            }
        }
    }
    if (self.abortStimuli) {
        self.gabor.enabled = self.stimulusOn = NO;
    }
    else {
        self.stimFrame = self.stimFrame + 1;
    }
}

- (instancetype)init;
{
    float frameRateHz = task.stimController.frameRateHz;
    
    if (!(self = [super init])) {
        return nil;
    }
    self.monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:self.monitor];
    [self.monitor setTargetIntervalMS:1000.0 / frameRateHz];
    
// Create and initialize the visual stimuli

    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [self.gabor bindValuesToKeysWithPrefix:@"TO"];

// Register for notifications about changes to the gabor settings

    return self;
}

// Open the shutter if we have access to a shutter enabled device

- (void)shutterOpen;
{
    LLDataDevice *DODevice = [task.dataController deviceWithName:@"NIDAQ"];
    if (DODevice == nil) {
        NSLog(@"TOStimuli:shutterOpen -- no NIDAQ device for shutter control");
    }
    else {
        [(LLDataDevice *)DODevice shutter:kShutterOpen];
    }
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {
        return;
    }
    trial = *pTrial;
    self.originalContrast = self.gabor.contrast;            // Save for restore
    [self.gabor directSetContrast:trial.contrastPC / 100.0];
    self.gabor.onFrame = self.stimFrame = 0;
    self.gabor.offFrame = [[NSUserDefaults standardUserDefaults] integerForKey:kTOVisualDurMSKey] / 1000.0
                            * task.stimController.frameRateHz;
    self.stimulusOn = YES;
    self.abortStimuli = self.stimSequenceUnderway = NO;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.gabor] photodiodeFrame:0];
    if ([task.dataController startScanOfType:kAnalogOutputType]) { // won't start if photodiode is enabled
        [task.behaveMonitor markTargetOn];
    }
}

// Stop on-going stimulation and clear the display
- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

// We can unbind in dealloc, but it might take some time between when we are released and when we are
// deallocacted.  Unbinding the gabor explicitly make it safe to deactivate the plugin.

- (void)unbindGabor;
{
    if (self.gabor != nil) {
        [self.gabor unbindValues];
        self.gabor = nil;                                   // setting to nil releases the current gabor
    }
}

- (NSSize)windowSize;
{
    NSSize theSize;
    theSize.width = task.stimController.viewportSize.x;
    theSize.height = task.stimController.viewportSize.y;
    return theSize;
}

@end
