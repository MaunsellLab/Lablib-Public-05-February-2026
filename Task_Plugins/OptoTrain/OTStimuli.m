/*
OTStimuli.m
Stimulus generation for OptoTrain
March 29, 2003 JHRM
*/

#import "OT.h"
#import "OTStimuli.h"
#import <Lablib/LLSystemUtil.h>

#define kDefaultDisplayIndex    1         // Index of stim display when more than one display
#define kMainDisplayIndex       0        // Index of main stimulus display
#define kPixelDepthBits         32        // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"OptoTrain Stimulus";

@interface OTStimuli()
{
}

@property long leverGateFrame;

@end

@implementation OTStimuli

long startFrame;                        // count for first frame in stimulus of trial

- (void) dealloc;
{
    [OTTask.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                         // must force unbinding to complete before OptoTrain unloads settings
}

- (void)doGaborSettings;
{
    [self.gabor runSettingsDialog];
}

- (void)doOptoTrainParameters;
{
    [self.optoTrain.window makeKeyAndOrderFront:self];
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
    if (self.stimFrame == self.leverGateFrame) {                     // if we're at leverGateFrame, gate the lever
        NSLog(@"OTStimuli:frameRendered: At leverGateFrame (%ld), gating lever trigger and starting AO scan", self.leverGateFrame);
        [self setDiodeGate:kGateLow leverGate:kGateHigh]; // enable lever-up lever-triggered scan
        [OTTask.dataController startScanOfType:kAnalogOutputType];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                if (OTTask.pBS->optoTrigger == kGaborTrigger) {
                    if (![[NSUserDefaults standardUserDefaults] boolForKey:@"LLUsePhotodiode"]) {
                        NSLog(@"OTStimuli:frameRendered: Programmatic start for AO and AO Timer");
                        [OTTask.dataController startScanOfType:kAnalogOutputType];  // start AO scan if no ext trigger
                    }
                    else {
                        NSLog(@"OTStimuli:frameRendered: Programmatic start for AO Timer");
                    }
                    [OTTask timeAOScan:self.optoTrain.trainData->trainDurMS];   // time the AO duration
                }
                [OTTask.behaveMonitor markTargetOn];                            // mark Gabor on
                [OTTask.dataDoc putEvent:@"stimulusOnTime"];
                [OTTask.dataDoc putEvent:@"stimulusOn" withData:&trial.stimulusIndex];
                [OTTask.digitalOut outputEventName:@"stimulusOn" withData:frame - startFrame];
                [OTTask.digitalOut outputEventName:@"preStimDurMS" withData:trial.preStimMS];
                [OTTask.digitalOut outputEventName:@"stimIndex" withData:trial.stimulusIndex];
                [OTTask.digitalOut outputEventName:@"visualStimPC" withData:trial.contrastPC];
                [OTTask.digitalOut outputEventName:@"visualDurMS" withData:trial.visualDurMS];
                [OTTask.digitalOut outputEventName:@"optoDelay" withData:trial.optoDelayMS];
                [OTTask.digitalOut outputEventName:@"rampDurMS" withData:trial.optoRampMS];
                if (trial.optoPowerMW > 30.0) {
                    [OTTask.digitalOut outputEventName:@"powerStimMW" withData:trial.optoPowerMW];
                }
                else {
                    [OTTask.digitalOut outputEventName:@"powerStimUW" withData:trial.optoPowerMW * 1000.0];
                }
                [OTTask.digitalOut outputEventName:@"powerDurMS" withData:trial.optoDurMS];
                [OTTask.digitalOut outputEventName:@"temporalFreq" withData:self.gabor.temporalFreqHz];
                [OTTask.digitalOut outputEventName:@"spatialFreq" withData:self.gabor.spatialFreqCPD];
                [OTTask.digitalOut outputEventName:@"radius" withData:self.gabor.radiusDeg];
                [OTTask.digitalOut outputEventName:@"sigma" withData:self.gabor.sigmaDeg];
                [OTTask.digitalOut outputEventName:@"azimuth" withData:self.gabor.azimuthDeg];
                [OTTask.digitalOut outputEventName:@"elevation" withData:self.gabor.elevationDeg];
                [OTTask.digitalOut outputEventName:@"orientation" withData:self.gabor.directionDeg];
            }
            if (stimState & kStimOff) {
                [OTTask.dataDoc putEvent:@"stimulusOffTime"];
                [OTTask.dataDoc putEvent:@"stimulusOff" withData:&trial.stimulusIndex];
                [self.gabor directSetContrast:self.originalContrast];                    // Restore gabor directions
                [OTTask.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                self.stimulusOn = NO;
            }
        }
    }
    if (self.abortStimuli) {
        self.gabor.enabled = self.stimulusOn = NO;
    }
    else {
        _stimFrame++;
    }
}

- (instancetype)init;
{
    float frameRateHz = OTTask.stimController.frameRateHz;
    
    if (!(self = [super init])) {
        return nil;
    }
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [OTTask.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / frameRateHz];
    _optoTrain = [[LLOptoTrain alloc] initForTask:OTTask];
    
    // Create and initialize the visual stimuli
    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[OTTask.stimController newVisualStimulus:stimDesc];
    [_gabor bindValuesToKeysWithPrefix:@"OT"];

    return self;
}

- (BOOL)setDiodeGate:(GateVoltage)diodeState leverGate:(GateVoltage)leverState;
{
    BOOL result = YES;
    result &= [OTTask.dataController setTimer:kDiodeGateTimer state:diodeState];
    result &= [OTTask.dataController setTimer:kLeverGateTimer state:leverState];
    return result;
}

// Called when it is time to present the Gabor (and photodiode trigger).
- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {
        return;
    }
    double framePerMS = OTTask.stimController.frameRateHz / 1000.0;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    self.leverGateFrame = -1;
    if ([defaults boolForKey:@"LLUsePhotodiode"]) {
        if (OTTask.pBS->optoTrigger == kGaborTrigger) {
            NSLog(@"OTStimuli:startStimulus: Gating Diode Trigger and enabling AO Scan");
            [self setDiodeGate:kGateHigh leverGate:kGateLow];
            [OTTask.dataController startScanOfType:kAnalogOutputType];  // enable the diode-triggered scan
        }
        else {
            self.leverGateFrame = [defaults integerForKey:kOTTooFastMSKey] * framePerMS;
            NSLog(@"OTStimui startStimulus: leverGateFrame set to %ld (%.1f Hz)", self.leverGateFrame, OTTask.stimController.frameRateHz);
        }
    }
    trial = *pTrial;
    self.originalContrast = self.gabor.contrast;            // Save for restore
    [self.gabor directSetContrast:trial.contrastPC / 100.0];
    self.gabor.onFrame = self.stimFrame = 0;
    self.gabor.offFrame = [defaults integerForKey:kOTVisualDurMSKey] * framePerMS;
    self.stimulusOn = YES;
    self.abortStimuli = self.stimSequenceUnderway = NO;
    [OTTask.stimController atomicEnable:[NSArray arrayWithObject:self.gabor] photodiodeFrame:0];
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
}

- (OptoTrainData *)trainData;
{
    return [self.optoTrain trainData];
}

- (long)trainDurMS;
{
    return self.optoTrain.trainData->trainDurMS;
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
    theSize.width = OTTask.stimController.viewportSize.x;
    theSize.height = OTTask.stimController.viewportSize.y;
    return theSize;
}

@end
