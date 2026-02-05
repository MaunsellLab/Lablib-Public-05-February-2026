//
// LLBehaveMonitorController.m
// Lablib
//
// Copyright 2020-2026 All rights reserved.

#import <Lablib/LLBehaveMonitorController.h>
#import <Lablib/LLBehaveMonitorEye.h>
#import <Lablib/LLBehaveMonitorKey.h>
#import <Lablib/LLBehaveMonitorLever.h>
#import <Lablib/LLBehaveMonitorLick.h>
#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLObserverKeys.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLTextUtil.h>

// We need to import here, not in the header to avoid circular header references
#import <Lablib/LLTaskPlugIn.h>

typedef struct {
    NSString *name;
    id outlet;
    float defaultValue;
} BindingParams;

@interface LLBehaveMonitorController()

@property (retain, readonly) LLDataDeviceController *dataController;
@property (retain, readonly) LLDataDoc *dataDoc;
@property long errorTimeoutMS;                                          // false alarm (early) timeout
@property long missTimeoutMS;                                            // miss timeout
@property (retain, readonly) LLBehaveMonitorKey *monitorKey;
@property (retain, readonly) LLBehaveMonitorLever *monitorLever;
@property (retain, readonly) LLObserverKeys *observerKeys;
@property (retain) NSTimer *rewardTimer;
@property (retain, readonly) NSString *taskPrefix;

@property IBOutlet NSTextField *acquireMSField;
@property IBOutlet NSPopUpButton *animalMenu;
@property IBOutlet NSPopUpButton *behaviorMenu;
@property IBOutlet NSButton *doFreeRunButton;
@property IBOutlet NSTextField *errorTimeoutMSField;                    // false alarm (early) timeout
@property IBOutlet NSPopUpButton *eyeToUseMenu;
@property IBOutlet NSTextField *fixWindowWidthDegField;
@property IBOutlet NSTextField *intertrialJitterPCField;
@property IBOutlet NSTextField *intertrialMSField;
@property IBOutlet NSTextField *missTimeoutMSField;                    // miss timeout
@property IBOutlet NSButton *playResettleSoundsButton;
@property IBOutlet NSButton *playSoundsButton;
@property IBOutlet NSTextField *reactMSField;
@property IBOutlet NSTextField *postResponseMSField;
@property IBOutlet NSTextField *settingsCodeField;
@property IBOutlet NSTextField *settleMSField;
@property IBOutlet NSTextField *tooFastMSField;
@property IBOutlet NSButton *waitBlockedButton;

@end

@implementation LLBehaveMonitorController
{
    LLBehaveMonitor *monitors[kBehaveTypes];
    LLReward reward;
}

- (LLReward)computeRewardForEOT:(EOTType)eotCode multiplier:(float)mult catchTrial:(BOOL)catchTrial;
{
    long trialTimeMS;
    
    LLBehaveMonitor *theMonitor = monitors[self.monitoredBehavior];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long preStimMaxMS = [defaults integerForKey:[LLTextUtil capitalize:@"preStimMaxMS" prefix:self.taskPrefix]];
    if (catchTrial || (eotCode == kEOTCorrect && theMonitor.responseTrialTimeMS < 0)) {         // no response on catch trials
        trialTimeMS = preStimMaxMS;
    }
    else {
        trialTimeMS = (theMonitor.targetOnDayTimeS - theMonitor.trialStartDayTimeS) * 1000.0 -
                                                        theMonitor.prestimStartTrialTimeMS;
    }
    return [self.rewardCompute computeRewardForEOT:eotCode reactTime:theMonitor.reactTimeMS
                trialTime:trialTimeMS multiplier:mult];
}

- (long)diodeDelayMS;                       // delay from photodiode to onset of response target
{
    return monitors[self.monitoredBehavior].diodeDelayMS;
}

// Bind the entries in the Behavior Monitor dialog to the current task. All entries are bound using a key with
// the task's prefix, with the exception of the subject number. The subject number persists across tasks (within a
// setting folder), much like other animal specific entries, like eye calibation.
- (void)doBindings;
{
    NSString *name;
    BindingParams bindings[] = {
        {@"acquireMS", _acquireMSField, 5000},
        {@"animalConfig", _animalMenu, 0},
        {@"doFreeRun", _doFreeRunButton, 0},
        {@"errorTimeoutMS", _errorTimeoutMSField, 1000},
        {@"eyeToUse", _eyeToUseMenu, 0},
        {@"fixWindowWidthDeg", _fixWindowWidthDegField, 1.0},
        {@"intertrialJitterPC", _intertrialJitterPCField, 0},
        {@"intertrialMS", _intertrialMSField, 1000},
        {@"missTimeoutMS", _missTimeoutMSField, 1000},
        {@"monitoredBehavior", _behaviorMenu, 0},
        {@"reactMS", _reactMSField, 0},
        {@"postResponseMS", _postResponseMSField, 0},
        {@"settingsCode", _settingsCodeField, 0},
        {@"settleMS", _settleMSField, 0},
        {@"tooFastMS", _tooFastMSField, 0},
        {@"playSounds", _playSoundsButton, 1},
        {@"playResettleSounds", _playResettleSoundsButton, 1},
        {@"waitIfBlocked", _waitBlockedButton, 0},
        {nil, nil, 0.0}
    };
    NSUserDefaultsController *defaultsController = [NSUserDefaultsController sharedUserDefaultsController];
    NSDictionary *optionsDict =
                        [NSDictionary dictionaryWithObjectsAndKeys:@YES, NSValidatesImmediatelyBindingOption, nil];
    NSMutableDictionary *registerDictionary = [[NSMutableDictionary alloc] init];
    for (long index = 0; ; index++) {
        if ((name = bindings[index].name) == nil) {
            break;
        }
        NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
        [registerDictionary setValue:[NSNumber numberWithFloat:bindings[index].defaultValue] forKey:theKey];
    }
    [[defaultsController defaults] registerDefaults:registerDictionary];
    for (long index = 0; ; index++) {
        if ((name = bindings[index].name) == nil) {
            break;
        }
        NSString *theKey = [LLTextUtil capitalize:name prefix:self.taskPrefix];
        NSString *bindItem = ([[bindings[index].outlet className] isEqualToString:@"NSPopUpButton"]) ?
            @"selectedIndex" : @"value";
        [bindings[index].outlet bind:bindItem toObject:defaultsController
                withKeyPath:[NSString stringWithFormat:@"values.%@", theKey] options:optionsDict];
        [self bind:name toObject:defaultsController withKeyPath:[NSString stringWithFormat:@"values.%@", theKey]
                options:(@{NSContinuouslyUpdatesValueBindingOption:@NO})];
    }
}

// doOneReward is call repeatedly to deliver rewards using an NSTimer.  We currently only allow two
// rewards (first plus an optional bonus).  The bonus might have a different size, so doOneReward updates
// the size of the base reward after the base is delivered.
- (void)doOneReward:(NSTimer *)timer;
{
    NSString *key = [LLTextUtil capitalize:@"animalConfig" prefix:self.task.prefix];
    
    AnimalConfig config = [[NSUserDefaults standardUserDefaults] integerForKey:key];
    switch (config) {
        case kMouseConfig:
           [self.dataController rewardUL:reward.size];
            break;
        case kMonkeyConfig:
            [self.dataController rewardMS:reward.size];
            break;
    }
    [self.task playSoundNamed:@"correct"];
    if (--reward.count <= 0) {
        [timer invalidate];
        self.rewardDone = YES;
    }
    else {
        reward.size = reward.bonusSize;
    }
}

- (float)doRewardForEOT:(EOTType)eotCode;
{
    return [self doRewardForEOT:eotCode multiplier:1.0  catchTrial:NO];
}

- (float)doRewardForEOT:(EOTType)eotCode catchTrial:(BOOL)catchTrial;
{
    return [self doRewardForEOT:eotCode multiplier:1.0 catchTrial:catchTrial];
}

- (float)doRewardForEOT:(EOTType)eotCode multiplier:(float)mult;
{
    return [self doRewardForEOT:eotCode multiplier:mult catchTrial:NO];
}

// doRewardForEOT handles the delivery of single and double rewards.  NB: There is a hardware restriction that
// prevents the delivery of a second record <1.0 s after the first.  The delay of 1.1 s is needed to ensure that
// the second reward will not get clipped
- (float)doRewardForEOT:(EOTType)eotCode multiplier:(float)mult catchTrial:(BOOL)catchTrial;
{
    if (eotCode == kEOTNoCode) {
        reward.count = 1;
        reward.size = self.rewardCompute.rewardBase;
        reward.bonusSize = 0;
    }
    else {
        reward = [self computeRewardForEOT:eotCode multiplier:mult catchTrial:catchTrial];
    }
    float totalReward = reward.size + reward.bonusSize;
    if (reward.count > 0) {
        self.rewardDone = NO;
        self.rewardTimer = [NSTimer timerWithTimeInterval:1.1 target:self selector:@selector(doOneReward:) userInfo:nil
                                                                                repeats:YES];
        [self.rewardTimer fire];
        [[NSRunLoop mainRunLoop] addTimer:self.rewardTimer forMode:NSRunLoopCommonModes];
    }
    [self.dataDoc putEvent:@"reward" withData:&totalReward];
    return totalReward;
}

- (IBAction)doRewardSettings:(id)sender;
{
    [self.rewardCompute doSettingsDialog];
}

- (void)doSettingsDialog:(id)sender;
{
    [self showWindow:sender];
}

#pragma GCC diagnostic push
#pragma GCC diagnostic ignored "-Wunused-property-ivar"
- (EOTType)eotCode;
{
    return monitors[self.monitoredBehavior].eotCode;
}
#pragma GCC diagnostic pop

- (instancetype)initForTask:(LLTaskPlugIn *)theTask;
{
    if ((self = [super initWithWindowNibName:@"LLBehaveMonitorController"]) != nil) {
        _task = theTask;
        _taskPrefix = theTask.prefix;
        _dataDoc = theTask.dataDoc;
        _dataController = theTask.dataController;
        _eyeCalibrator = theTask.eyeCalibrator;
        _observerKeys = [[LLObserverKeys alloc] init];
        [[NSUserDefaults standardUserDefaults] registerDefaults:[NSDictionary dictionaryWithObject:[NSNumber numberWithInt:0] forKey:kLLSubjectNumberKey]];
        [_observerKeys addObserver:self forKeyArray:
            [NSArray arrayWithObjects:[LLTextUtil capitalize:@"reactMS" prefix:self.taskPrefix],
            [LLTextUtil capitalize:@"tooFastMS" prefix:self.taskPrefix], nil]];
        [self window];
        self.windowFrameAutosaveName = [NSString stringWithFormat:@"%@BehaveMonitorFrame", self.taskPrefix];
        [self doBindings];
        _rewardCompute = [[LLRewardCompute alloc] initWithPrefix:self.taskPrefix];
        monitors[kKeyboard] = [[LLBehaveMonitorKey alloc] initWithTask:theTask];
        monitors[kLever] = [[LLBehaveMonitorLever alloc] initWithTask:theTask];
        monitors[kLick] = [[LLBehaveMonitorLick alloc] initWithTask:theTask];
        monitors[kEye] = [[LLBehaveMonitorEye alloc] initWithTask:theTask];
        _fixWindow = ((LLBehaveMonitorEye *)monitors[kEye]).fixWindow;
        self.rewardDone = YES;
    }
    return self;
}

- (BOOL)handleKeyDown:(unsigned short)keyCode;
{
    if (self.monitoredBehavior != kKeyboard || keyCode < kLeftArrowKey || keyCode > kUpArrowKey) {
        return NO;
    }
    LLBehaveMonitorKey *keyMonitor = (LLBehaveMonitorKey *)monitors[kKeyboard];
    return [keyMonitor handleKeyDown:keyCode];
}

- (BOOL)inAnyWindow:(NSArray *)windowArray;
{
    return [self inAnyWindow:windowArray firstWindowIndex:nil];
}

- (BOOL)inAnyWindow:(NSArray *)windowArray firstWindowIndex:(long *)pIndex;
{
    if (self.monitoredBehavior == kEye || self.monitoredBehavior == kKeyboard) {
        return [(LLBehaveMonitorEye *)monitors[self.monitoredBehavior] inAnyWindow:windowArray firstWindowIndex:pIndex];
    }
    else {
        return NO;
    }
}

- (BOOL)inWindow:(LLEyeWindow *)theWindow;
{
    if (self.monitoredBehavior == kEye || self.monitoredBehavior == kKeyboard) {
        return [(LLBehaveMonitorEye *)monitors[self.monitoredBehavior] inWindow:theWindow];
    }
    else {
        return NO;
    }
}

- (void)markPrestimStart;
{
    [monitors[self.monitoredBehavior] markPrestimStart];
}

- (void)markTargetOn;
{
    [monitors[self.monitoredBehavior] markTargetOn];
}

// Here we service the plugins by posting events related to changes in their behavior parameters.  Unfortunately,
// we get notified as an observer before our properties get updated, so we have to fetch the new value from
// defaults.  It is important that we not post any events when the host LLTaskPlugIn is not active. Otherwise
// every change to the settings file will produce event postings from all the LLTaskPlugIn, without any way to
// tell which is which.

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                                                                                            context:(void *)context;
{
    if (!self.task.active) {
        return;
    }
    NSString *key = keyPath.pathExtension;
    NSString *reactMSKey = [LLTextUtil capitalize:@"reactMS" prefix:self.taskPrefix];
    if ([key isEqualTo:reactMSKey]) {
        long lValue = [[NSUserDefaults standardUserDefaults] integerForKey:reactMSKey];
        [self.dataDoc putEvent:@"reactMS" withData:&lValue];
    }
    NSString *tooFastMSKey = [LLTextUtil capitalize:@"tooFastMS" prefix:self.taskPrefix];
    if ([key isEqualTo:tooFastMSKey]) {
        long lValue = [[NSUserDefaults standardUserDefaults] integerForKey:tooFastMSKey];
        [self.dataDoc putEvent:@"tooFastMS" withData:&lValue];
    }
}

- (void)processResponse;
{
    [self update];                              // collect any uncollected data
}

- (long)reactTimeMS;
{
    return monitors[self.monitoredBehavior].reactTimeMS;
}

- (long)responseTrialTimeMS;
{
    return monitors[self.monitoredBehavior].responseTrialTimeMS;
}

- (void)setEotCode:(EOTType)newCode;
{
    monitors[self.monitoredBehavior].eotCode = newCode;
}

- (void)setDiodeDelayMS:(long)newDelayMS;                       // delay from photodiode to onset of response target
{
    monitors[self.monitoredBehavior].diodeDelayMS = newDelayMS;
}

- (void)startTrial:(long)prestimMS;
{
    LLBehaveMonitor *monitor = monitors[self.monitoredBehavior];
    monitor.prestimTimeMS = prestimMS;
    monitor.acquireMS = self.acquireMS;
    monitor.doFreeRun = self.doFreeRun;
    monitor.fixWindowWidthDeg = self.fixWindowWidthDeg;
    monitor.eyeToUse = self.eyeToUse;
    monitor.playResettleSounds = self.playResettleSounds;
    monitor.playSounds = self.playSounds;
    monitor.settleMS = self.settleMS;
    monitor.reactMS = self.reactMS;
    monitor.tooFastMS = self.tooFastMS;
    monitor.waitIfBlocked = self.waitIfBlocked;
    [monitors[self.monitoredBehavior] startTrial];
}

- (BehaveStates)state;
{
    LLBehaveMonitor *monitor = monitors[self.monitoredBehavior];
    return monitor.state;
}

- (double)targetOnDayTimeS;
{
    return monitors[self.monitoredBehavior].targetOnDayTimeS;
}

- (double)trialStartDayTimeS;
{
    return monitors[self.monitoredBehavior].trialStartDayTimeS;
}

- (void)update;
{
    if (self.disable) {
        return;
    }
    // Get diode update before behavior updates that might trigger an end of trial
    NSData *diodeData = [self.dataController dataOfType:@"photodiode"];
    if (diodeData != nil && monitors[self.monitoredBehavior].useDiode) {
        unsigned short *pDiodeTimes = (unsigned short *)diodeData.bytes;
        long numDiodeTimes = diodeData.length / sizeof(unsigned short);
        while (numDiodeTimes > 0) {
            long diodeTimeMS = *pDiodeTimes++;
            if (diodeTimeMS > 0) {
                [self.dataDoc putEvent:@"photodiodeTime" withData:&diodeTimeMS];
                monitors[self.monitoredBehavior].diodeTrialTimeMS = diodeTimeMS;
            }
            numDiodeTimes--;
        }
    }
    // Once the diode data has been collected, we can update the behavior
    [monitors[self.monitoredBehavior] update];
}

@end
