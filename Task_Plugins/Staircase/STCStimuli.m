/*
STCStimuli.m
Stimulus generation for Staircase
March 29, 2003 JHRM
*/

#import "STC.h"
#import "STCStimuli.h"
#import <unistd.h>
#import <Lablib/LLVisualStimParams.h>

#define kDefaultDisplayIndex    1         // Index of stim display when more than one display
#define kMainDisplayIndex       0        // Index of main stimulus display
#define kPixelDepthBits         32        // Depth of pixels in stimulus window

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kTargetRed              1.0

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"Staircase Stimulus";
BOOL noSequence;

@implementation STCStimuli

long startFrame;                        // count for first frame in stimulus of trial

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                        // must force unbinding to complete before Staircase unloads settings
}

- (void)doGaborSettings;
{
    [self.gabor runSettingsDialog];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;
    NSString *powerName;
    float powerValue;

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
    // Both the gabor and the photodiode stimulus will create stimOn and stimOff events
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            if (STCTrial.stimulusType == kGaborType && stimuli[index] == self.gabor) {
                stimState = ((NSNumber *)states[index]).longValue;
                if (stimState & kStimOn) {
                    [task.dataDoc putEvent:@"stimulusOnTime"];
                    [task.behaveMonitor markTargetOn];
                    if (STCTrial.optiPowerMW > 30.0) {
                        powerName = @"powerStimMW";
                        powerValue = STCTrial.optiPowerMW;
                    }
                    else {
                        powerName = @"powerStimUW";
                        powerValue = STCTrial.optiPowerMW * 1000.0;
                    }
                    NSArray *names = [NSArray arrayWithObjects:@"stimulusOn", @"preStimDurMS", @"visualStimPC",
                                @"visualDurMS", @"optoDelay", powerName, @"powerDurMS", @"quenchDelayMS",
                                @"quenchPowerMW", @"quenchDurMS", @"temporalFreq", @"spatialFreq", @"radius",
                                @"sigma", @"azimuth", @"elevation", @"orientation", nil];
                    float data[] = {frame - startFrame, STCTrial.preStimMS, STCTrial.contrastPC,
                        STCTrial.visualDurMS, STCTrial.optiDelayMS, powerValue, STCTrial.optiDurMS,
                        STCTrial.quenchDelayMS, STCTrial.quenchPowerMW, STCTrial.quenchDurMS,
                        self.gabor.temporalFreqHz, self.gabor.spatialFreqCPD, self.gabor.radiusDeg,
                        self.gabor.sigmaDeg, self.gabor.azimuthDeg, self.gabor.elevationDeg, self.gabor.directionDeg};
                        [task.digitalOut outputEventNames:names withData:data];

                }
                if (noSequence) {
                    if (stimState & kStimOff) {
                        [task.dataDoc putEvent:@"stimulusOffTime"];
                        [self.gabor directSetContrast:self.originalContrast];       // Restore gabor directions
                        [task.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                        self.stimulusOn = NO;
                    }
                }
                else if (stimState & kStimSequenceDone) {
                    [task.dataDoc putEvent:@"stimulusOffTime"];
                    [self.gabor directSetContrast:self.originalContrast];       // Restore gabor directions
                    [task.digitalOut outputEventName:@"stimulusOff" withData:frame - startFrame];
                    self.stimulusOn = NO;
                }
            }
            if (STCTrial.stimulusType == kOptoType && stimuli[index] == task.stimController.diodeStimulus) {
                stimState = ((NSNumber *)states[index]).longValue;
                if (stimState & kStimOn) {
                    [task.dataDoc putEvent:@"stimulusOnTime"];
                    [task.behaveMonitor markTargetOn];
                    self.stimulusOn = NO;                                       // nothing more to be done
                }
            }
        }
    }
    if (self.abortStimuli && self.stimulusOn) {
        [task.stimController disable:[NSArray arrayWithObject:self.gabor]];
        self.stimulusOn = NO;
        [self.gabor directSetContrast:self.originalContrast];                    // Restore gabor directions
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
    _monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:_monitor];
    [_monitor setTargetIntervalMS:1000.0 / frameRateHz];
    
// Create and initialize the visual stimuli

    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_gabor bindValuesToKeysWithPrefix:@"STC"];
    
    task.stimController.reportPhotodiode = YES;     // We need signals related to the photodiode stimulus
    return self;
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {
        return;
    }
    STCTrial = *pTrial;
    self.originalContrast = self.gabor.contrast;            // Save for restore
    [self.gabor directSetContrast:STCTrial.contrastPC / 100.0];
    [self.gabor store];
    long stimPeriodMS = [task.defaults integerForKey:kSTCVisualPeriodMSKey];
    long stimDurMS = [task.defaults integerForKey:kSTCVisualDurMSKey];
    noSequence = stimPeriodMS >= stimDurMS || stimPeriodMS < 1000.0 / task.stimController.frameRateHz;
    if (noSequence) {
        [self.gabor setStimSequence:nil];
        self.gabor.onFrame = 0;
        self.gabor.offFrame = [task.defaults integerForKey:kSTCVisualDurMSKey] / 1000.0  * task.stimController.frameRateHz;
    }
    else {
        NSMutableArray *gaborStimList = [[NSMutableArray alloc] init];
        for (long periodStartMS = 0; periodStartMS < stimDurMS; periodStartMS += stimPeriodMS) {
            LLVisualStimParams *stimParams = [[LLVisualStimParams alloc] init];
            stimParams.onFrame = periodStartMS / 1000.0 * task.stimController.frameRateHz;
            stimParams.offFrame = (periodStartMS + 0.5 * stimPeriodMS) / 1000.0 * task.stimController.frameRateHz;
            stimParams.directionDeg = self.gabor.directionDeg;
            stimParams.contrast = self.gabor.contrast;
            [gaborStimList addObject:stimParams];
        }
        [self.gabor setStimSequence:gaborStimList];
    }
    self.stimFrame = 0;
    self.stimulusOn = YES;
    self.abortStimuli = self.stimSequenceUnderway = NO;
    [task.dataDoc putEvent:@"gabor" withData:(Ptr)[[task.stimuli gabor] gaborData]];
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.gabor] photodiodeFrame:0];
    
    // Must do a programmatic start in case we're doing opto without a photodiode trigger
    if (STCTrial.stimulusType == kOptoType) {
        if ([task.dataController startScanOfType:kAnalogOutputType]) {  // won't start if photodiode is enabled
            [task.behaveMonitor markTargetOn];
        }
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    if (self.stimulusOn) {
        self.abortStimuli = YES;
        while (self.stimulusOn) {};
    }
    [task.dataController shutter:kShutterClosed];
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
