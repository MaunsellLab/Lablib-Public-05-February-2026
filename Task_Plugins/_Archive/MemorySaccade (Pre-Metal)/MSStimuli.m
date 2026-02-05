/*
MSStimuli.m
Stimulus generation for MemorySaccade
March 29, 2003 JHRM
*/

#import "MS.h"
#import "MSStimuli.h"
#import "MSDigitalOut.h"
#import <unistd.h>

#define kDefaultDisplayIndex    1       // Index of stim display when more than one display
#define kMainDisplayIndex       0       // Index of main stimulus display
#define kPixelDepthBits         32      // Depth of pixels in stimulus window
#define    stimWindowSizePix    250     // Height and width of stim window on main display

#define kTargetBlue             0.0
#define kTargetGreen            1.0
#define kMidGray                0.5
#define kPI                     (atan(1) * 4)
#define kTargetRed              1.0
#define kDegPerRad              57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"MemorySaccade Stimulus";

@implementation MSStimuli

- (void)bindAll;
{
    [self.fixSpot bindValuesToKeysWithPrefix:@"MS"];
    [self.goalSpot bindValuesToKeysWithPrefix:@"MSGoal"];
    [self.goalAlphaSpot bindValuesToKeysWithPrefix:@"MSGoal"];

}

- (void) dealloc;
{
    [task.monitorController removeMonitorWithID:stimulusMonitorID];
}

- (void)doFixSettings;
{
    [self.fixSpot runSettingsDialog];
}

- (void)doGoalSettings;
{
    [self.goalSpot runSettingsDialog];
}

- (void)frameRendered:(long)frame states:(NSArray *)states fromStimuli:(NSArray *)stimuli;
{
    long stimState;

    if (self.stimFrame == 0) {
        [self.monitor reset];
    }
    else {
        [self.monitor recordEvent];
    }
    if (states.count > 0) {
        for (long index = 0; index < states.count; index++) {
            stimState = ((NSNumber *)states[index]).longValue;
            if (stimState & kStimOn) {
                if (stimuli[index] == self.fixSpot) {
                    [task.dataDoc putEvent:@"fixOn"];
                    [digitalOut outputEvent:kFixOnDigitOutCode withData:(kFixOnDigitOutCode+1)];
                }
                else if (stimuli[index] == self.goalSpot) {
                    [task.dataDoc putEvent:@"goalOn"];
                    [task.dataDoc putEvent:@"stimulus" withData:&stimDesc];
                    [digitalOut outputEvent:kGoalOnDigitOutCode withData:(kGoalOnDigitOutCode + 1)];
                }
                [task.dataDoc putEvent:@"stimulusOnTime"];
//                  [task.dataDoc putEvent:@"stimulusOn" withData:&trial.stimIndex];
            }
            if (stimState & kStimOff) {
                if (stimuli[index] == self.goalSpot) {
                    [task.dataDoc putEvent:@"stimulusOff" withData:&_stimFrame];
                    [task.dataDoc putEvent:@"stimulusOffTime"];
                    [task.dataDoc putEvent:@"goalOff"];
                    [digitalOut outputEvent:kGoalOffDigitOutCode withData:(kGoalOnDigitOutCode + 1)];
                    self.goalOn = NO;
                }
                else if (stimuli[index] == self.fixSpot) {
                    [task.dataDoc putEvent:@"fixOff"];
                    [digitalOut outputEvent:kFixOffDigitOutCode withData:(kFixOffDigitOutCode + 1)];
                    self.fixOn = NO;
                }
            }
        }
    }
    self.stimFrame++;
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
    stimList = [[NSMutableArray alloc] init];

    // We create two target spots.  The alpha spot will always be drawn under the other target spot.  When it is
    // set to a non-zero alpha, it will remain visible on the display after the other goal spot is turned off.

    VisualStimDesc visStimDesc = {.type = kFixTarget, .owner = (id<LLVisualStimOwner>)self, .renderLayer = 1};
    _fixSpot = (LLFixTarget *)[task.stimController newVisualStimulus:visStimDesc];
    _goalSpot = (LLFixTarget *)[task.stimController newVisualStimulus:visStimDesc];
    visStimDesc.renderLayer = 0;
    _goalAlphaSpot = (LLFixTarget *)[task.stimController newVisualStimulus:visStimDesc];
    [self bindAll];
    return self;
}

- (void)makeStimuli:(TrialDesc *)pTrial;
{
    stimDesc.azimuthDeg = self.goalSpot.azimuthDeg = self.goalAlphaSpot.azimuthDeg = pTrial->azimuthDeg;
    stimDesc.elevationDeg = self.goalSpot.elevationDeg = self.goalAlphaSpot.elevationDeg = pTrial->elevationDeg;
    self.goalSpot.foreColor = [self.goalSpot.foreColor colorWithAlphaComponent:1];
    self.goalAlphaSpot.foreColor = [self.goalSpot.foreColor colorWithAlphaComponent:
                                    [[NSUserDefaults standardUserDefaults] floatForKey:MSDelayAlphaKey]];
    if (pTrial->visuallyGuided) {  // This is a scrappy way to account for the delay between state transitions
        stimDesc.stimFrames = -1;
    }
    else {
        stimDesc.stimFrames = ceil(pTrial->goalDurMS / 1000.0 * task.stimController.frameRateHz);
    }
    stimDesc.delayAlpha = pTrial->delayAlpha;
    stimDesc.outerRadiusDeg = self.goalSpot.outerRadiusDeg;
    stimDesc.innerRadiusDeg = self.goalSpot.innerRadiusDeg;
    stimDesc.shape = self.goalSpot.shape;
}

// Start/Stop fixation spot display

- (void)setFixSpotState:(BOOL)state;
{
    if (state && !self.fixOn) {
        self.fixSpot.onFrame = 0;
        self.fixSpot.offFrame = -1;
        self.fixOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObject:self.fixSpot]];
    }
    else if (!state && self.fixOn) {
        [self.fixSpot offAtNextFrame];
    }
}

- (void)setGoalSpotState:(BOOL)state;
{
    if (state && !self.goalOn) {
        self.goalSpot.onFrame = self.goalAlphaSpot.onFrame = 0;
        self.goalSpot.offFrame = self.goalAlphaSpot.offFrame = -1;
        self.goalOn = YES;
        [task.stimController atomicEnable:[NSArray arrayWithObjects:self.goalSpot, self.goalAlphaSpot, nil]];
    }
    else if (!state && self.goalOn) {
        [self.goalSpot offAtNextFrame];
        self.goalOn = NO;
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    [self.fixSpot offAtNextFrame];
    [self.goalSpot offAtNextFrame];
    [self.goalAlphaSpot offAtNextFrame];
}

- (NSRect)windowFrame;
{
    return task.stimController.window.frame;
}

- (void)unbindAll;
{
    [self.fixSpot unbindValues];
    [self.goalSpot unbindValues];
    [self.goalAlphaSpot unbindValues];
}

@end
