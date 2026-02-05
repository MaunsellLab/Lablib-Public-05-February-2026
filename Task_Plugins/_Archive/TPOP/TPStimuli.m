/*
TPStimuli.m
Stimulus generation for TPOP
March 29, 2003 JHRM
*/

#import "TP.h"
#import "TPStimuli.h"
#import <unistd.h>

#define kDefaultDisplayIndex    1         // Index of stim display when more than one display
#define kMainDisplayIndex       0        // Index of main stimulus display
#define kPixelDepthBits         32        // Depth of pixels in stimulus window
#define    stimWindowSiz        250        // Height and width of stim window on main display

//#define kTargetBlue             0.0
//#define kTargetGreen            1.0
//#define kMidGray                0.5
//#define kPI                     (atan(1) * 4)
//#define kTargetRed              1.0
//#define kDegPerRad              57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"TPOP Stimulus";

@implementation TPStimuli

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
    [self unbindGabor];                         // must force unbinding to complete before StimQuench unloads settings
//    [super dealloc];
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
        self.stimSequenceUnderway = YES;
    }
    else if (self.stimSequenceUnderway) {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                [task.dataDoc putEvent:@"stimulusOnTime"];
                [task.dataDoc putEvent:@"stimulusOn" withData:&trial.primaryStimIndex];
                stimulusOnTimeS = [LLSystemUtil getTimeS];
            }
            if (stimState & kStimOff) {
                [task.dataDoc putEvent:@"stimulusOffTime"];
                [task.dataDoc putEvent:@"stimulusOff" withData:&trial.primaryStimIndex];
                [self.gabor directSetContrast:self.originalContrast];                    // Restore gabor directions
                self.stimulusOn = NO;
            }
        }
    }
    if (self.abortStimuli && self.stimulusOn) {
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
    monitor = [[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"];
    [task.monitorController addMonitor:monitor];
    [monitor setTargetIntervalMS:1000.0 / frameRateHz];
    
// Create and initialize the visual stimuli

    VisualStimDesc stimDesc = {.type = kGabor, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 0};
    _gabor = (LLGabor *)[task.stimController newVisualStimulus:stimDesc];
    [_gabor bindValuesToKeysWithPrefix:@"TP"];

// Register for notifications about changes to the gabor settings

    return self;
}

- (LLIntervalMonitor *)monitor;
{
    return monitor;
}

- (void)startStimulus:(TrialDesc *)pTrial;
{
    if (self.stimulusOn) {
        return;
    }
    trial = *pTrial;
    self.originalContrast = self.gabor.contrast;            // Save for restore
    [self.gabor directSetContrast:trial.primaryStimValue / 100.0];
    self.gabor.onFrame = self.stimFrame = 0;
    self.gabor.offFrame = [[NSUserDefaults standardUserDefaults] integerForKey:kTPStimDurMSKey] /
            1000.0 * task.stimController.frameRateHz;
    self.stimulusOn = YES;
    self.abortStimuli = NO;
    [task.stimController atomicEnable:[NSArray arrayWithObject:self.gabor]];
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

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

@end
