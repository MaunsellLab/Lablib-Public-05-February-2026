/*
OMStimuli.m
Stimulus generation for OptoMap
March 29, 2003 JHRM
*/

#import "OM.h"
#import "OMStimuli.h"

#define kDefaultDisplayIndex    1         // Index of stim display when more than one display
#define kMainDisplayIndex       0        // Index of main stimulus display
#define kPixelDepthBits         32        // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"OptoMap Stimulus";

@implementation OMStimuli

long startFrame;                        // count for first frame in stimulus of trial

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                         // must force unbinding to complete before OptoMap unloads settings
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
    for (long index = 0; index < states.count; index++) {
        stimState = ((NSNumber *)states[index]).longValue;
        [task.dataDoc putEvent:@"optoStimOnTime"];
        [task.dataDoc putEvent:@"optoStimOn" withData:&frame];
        if (stimuli[index] == task.stimController.diodeStimulus && stimState & kStimOn) {
            NSArray *names = [NSArray arrayWithObjects:@"optoDelay", @"rampDurMS", @"powerDurMS", @"quenchDelayMS", @"quenchPowerMW", @"quenchDurMS", nil];
            float data[] = {trial.optoDelayMS, trial.optoRampMS, trial.optoDurMS, trial.quenchDelayMS,
                trial.quenchPowerMW, trial.quenchDurMS};
            [task.digitalOut outputEventNames:names withData:data];
            if (trial.optoPowerMW > 30.0) {
                [task.digitalOut outputEventName:@"powerStimMW" withData:trial.optoPowerMW];
            }
            else {
                [task.digitalOut outputEventName:@"powerStimUW" withData:trial.optoPowerMW * 1000.0];
            }
        }
        else if (stimuli[index] == self.gabor) {
            if (stimState & kStimOn) {
                [task.behaveMonitor markTargetOn];
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulusOn" withData:&frame];
                
                NSArray *names = [NSArray arrayWithObjects:@"stimulusOn", @"preStimDurMS", @"visualStimPC",
                                  @"visualDurMS", @"temporalFreq", @"spatialFreq", @"radius", @"sigma", @"azimuth", @"elevation",
                                  @"orientation", @"direction", @"contrast", nil];
                float data[] = {frame - startFrame, trial.preStimMS, trial.contrastPC, trial.visualDurMS,
                    self.gabor.temporalFreqHz, self.gabor.spatialFreqCPD, self.gabor.radiusDeg,
                    self.gabor.sigmaDeg, self.gabor.azimuthDeg, self.gabor.elevationDeg, self.gabor.directionDeg,
                    self.gabor.directionDeg, self.gabor.contrast};
                [task.digitalOut outputEventNames:names withData:data];
            }
            else if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.dataDoc putEvent:@"stimulusOff" withData:&frame];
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
    [self.gabor bindValuesToKeysWithPrefix:@"OM"];
    task.stimController.reportPhotodiode = YES;     // We need signals related to the photodiode stimulus
    return self;
}

// Open the shutter if we have access to a shutter enabled device

- (void)shutterOpen;
{
    LLDataDevice *DODevice = [task.dataController deviceWithName:@"NIDAQ"];
    if (DODevice == nil) {
        NSLog(@"OMStimuli:shutterOpen -- no NIDAQ device for shutter control");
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
    [self.gabor directSetDirectionDeg:trial.directionDeg];
    self.stimFrame = 0;
    float framesPerMS = task.stimController.frameRateHz / 1000.0;
    self.gabor.onFrame = (trial.optoDelayMS >= 0) ? 0 : -trial.optoDelayMS * framesPerMS;
    self.gabor.offFrame = self.gabor.onFrame + [[NSUserDefaults standardUserDefaults] integerForKey:kOMVisualDurMSKey]
                                * framesPerMS;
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
