//
// LLBehaveMonitorEye.m
// Lablib
//

#import <Lablib/LLBehaveMonitorEye.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTaskPlugIn.h>

NSPoint currentEyesUnits[kEyes];
NSPoint currentEyesDeg[kEyes];

@interface LLBehaveMonitorEye()

@property BOOL leverIsDown;
@property double settleStartTimeS;

@end

@implementation LLBehaveMonitorEye : LLBehaveMonitor

- (void)dealloc;
{
    _eyeCalibrator = nil;
}

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super initWithTask:theTask]) != nil) {
        _eyeCalibrator = theTask.eyeCalibrator;
        _fixWindow = [[LLEyeWindow alloc] initWithCalibrator:theTask.eyeCalibrator];
    }
    return self;
}

- (BOOL)inAnyWindow:(NSArray *)windowArray;
{
    return [self inAnyWindow:windowArray firstWindowIndex:nil];
}

// Check whether gaze is in any of a set of windows, starting with a specified window and returning the first
// occupied window encountered.
- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
{
    if (pIndex != nil) {
        LLEyeWindow *theWindow = windowArray[*pIndex];
        if ([self inWindow:theWindow]) {
            return YES;
        }
    }
    for (long index = 0; index < windowArray.count; index++) {
        if (pIndex != nil && index == *pIndex) {                    // don't recheck the first window
            continue;
        }
        LLEyeWindow *theWindow = windowArray[index];
        if ([self inWindow:theWindow]) {
            if (pIndex != nil) {
                *pIndex = index;
            }
            return YES;
        }
    }
    if (pIndex != nil) {                                            // flag no window
        *pIndex = -1;
    }
    return NO;
}

- (BOOL)inWindow:(LLEyeWindow *)theWindow;
{
    BOOL inWindow = NO;
    
    switch (self.eyeToUse) {
        case kUseLeftEye:
        default:
            inWindow = [theWindow inWindowDeg:currentEyesDeg[kLeftEye]];
            break;
        case kUseRightEye:
            inWindow = [theWindow inWindowDeg:currentEyesDeg[kRightEye]];
            break;
        case kUseBothEyes:
            inWindow = [theWindow inWindowDeg:currentEyesDeg[kLeftEye]] &&
                                                                [theWindow inWindowDeg:currentEyesDeg[kRightEye]];
            break;
    }
    return inWindow;
}

// When we get lever presses through the lab IO, it gives a leverUp or leverDown with a time of zero to signal
// the state of the lever at the start of a trial.  For the lab IO, that start trial information is handled in
// updateLastPretTimeMS.  But the synthetic data device doesn't do that for levers, so we subsume it here as well.

- (void)startTrial;
{
    [super startTrial];
    [_fixWindow setRadiusDeg:self.fixWindowWidthDeg / 2.0];
    _fixWindow.index = _eyeCalibrator.offsetIndex;
    EyeWindowData fixWindowData = _fixWindow.data;
    [self.dataDoc putEvent:@"eyeWindow" withData:&fixWindowData];
    [self.dataDoc putEvent:@"eyeLeftCalibration" withData:[_eyeCalibrator calibrationDataForEye:kLeftEye]];
    [self.dataDoc putEvent:@"eyeRightCalibration" withData:[_eyeCalibrator calibrationDataForEye:kRightEye]];

    if (self.doFreeRun) {
        self.state = kBehaveStateReady;
        if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
            NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateReady");
        }
    }
    else if ([self inWindow:_fixWindow]) {
        if (self.waitIfBlocked) {                           // in window and blocked
            self.state = kBehaveStateBlocked;
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
                NSLog(@"LLBehaviorMonitorEye: transition to waitIfBlocked");
            }
        }
        else {
            self.state = kBehaveStateSettle;                 // in window and not worried about block -- ready
            self.settleStartTimeS = self.acquireStartDayTimeS = [LLSystemUtil getTimeS]; // set the settle clock
            if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
                NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateSettle");
            }
       }
    }
    else {                                                  // not in window
        self.state = kBehaveStateWaitReady;
        if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
            NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateWaitReady");
        }
   }
}

// Update is called periodically to collect any lever events that have been sampled by the data controller.  These
// are processed chronologically by posting them as data events and changing the behavior status as needed.

- (void)update;
{
    NSData *data;

    // Left and right eye XY positions.  Post the data streams and use the last entry to update current
    // eye position.
    if ((data = [self.dataController dataOfType:@"eyeLXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeLYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        currentEyesDeg[kLeftEye] = [self.eyeCalibrator degPointFromUnitPoint: currentEyesUnits[kLeftEye] forEye:kLeftEye];
    }
    if ((data = [self.dataController dataOfType:@"eyeRXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeRYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        currentEyesDeg[kRightEye] = [self.eyeCalibrator degPointFromUnitPoint:currentEyesUnits[kRightEye] forEye:kRightEye];
    }
    // We handle the pupil data as well
    if ((data = [self.dataController dataOfType:@"eyeLPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"eyeRPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    // Check for the run-out of certain time limits
    double timeNowS = [LLSystemUtil getTimeS];
    if (self.state >= kBehaveStateBlocked && self.state < kBehaveStateReady && kAcquireTimesUp) {
        [self postAcquireTime];
        self.eotCode = kEOTIgnored;
        [self processResponse];
        return;
    }
    switch (self.state) {
        case kBehaveStateBlocked:
            if (![self inWindow:_fixWindow]) {              // was blocked, now past the block
                self.state = kBehaveStateWaitReady;
                if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
                    NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateWaitReady");
                }
            }
            break;
        case kBehaveStateWaitReady:
            if ([self inWindow:_fixWindow]) {               // was waiting for ready, now ready, start settle
                self.state = kBehaveStateSettle;
                self.settleStartTimeS = timeNowS;
                if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
                    NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateSettle");
                }
            }
            break;
        case kBehaveStateSettle:
            if (![self inWindow:_fixWindow]) {              // didn't settle: restart settle
                self.settleStartTimeS = timeNowS;
            }
            else if (kSettleTimesUp) {                          // settle is done, declare ready, update calibration
                [self postAcquireTime];
                self.state = kBehaveStateReady;
                [NSTimer scheduledTimerWithTimeInterval:(200 - self.settleMS) / 1000.0
                        target:self selector:@selector(updateCalibration) userInfo:nil repeats:NO];
                if ([[NSUserDefaults standardUserDefaults] boolForKey:kLogBehaviorsKey]) {
                    NSLog(@"LLBehaviorMonitorEye: transition to kBehaveStateReady");
                }
            }
            break;
        case kBehaveStateReady:
            if ((self.doFreeRun && self.targetOnDayTimeS > 0) || (!self.doFreeRun && ![self inWindow:_fixWindow])) {
                self.responseTrialTimeMS = (timeNowS - self.trialStartDayTimeS) * 1000.0;
                [self processResponse];
            }
            if (kReactTimesUp) {                                // ready and time's up
                [self processResponse];
            }
            break;
        case kBehaveStateIntertrial:
        case kBehaveStateIgnored:
        case kBehaveStateDone:
        default:
            break;
    }
}

// Update the eye calibration(s). Either or both calibrators will be updated, depending only on whether the
// eye is within the fixation window.
- (void)updateCalibration;
{
    for (WhichEye theEye = kLeftEye; theEye < kEyes; theEye++) {
        NSPoint thePoint = currentEyesDeg[theEye];                      // freeze the location
        if ([_fixWindow inWindowDeg:thePoint]) {
            [_eyeCalibrator updateCalibration:thePoint forEye:theEye];
        }
    }
}
@end
