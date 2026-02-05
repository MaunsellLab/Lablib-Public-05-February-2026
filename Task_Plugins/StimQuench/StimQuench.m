//
// StimQuench.m
// StimQuench
//
// Copyright 2006-2026 All rights reserved.
//

#import "SQ.h"
#import "StimQuench.h"
#import "SQSummaryController.h"
#import "SQBehaviorController.h"
#import "SQMatlabController.h"
#import "SQUtilities.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kSQStimulusArrayKey,kSQBlockLimitKey,kSQReactMSKey, kSQVisualDurMSKey, kSQNumStimKey,\
    kSQMinContrastPCKey,kSQMaxContrastPCKey, kSQContrastScaleKey, kSQMinPowerMWKey, kSQMaxPowerMWKey, kSQPowerScaleKey,\
    kSQQuenchPowerMWKey, kLLSubjectNumberKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numStim", 1, offsetof(BlockStatus, numStim)},
    {"float",  "contrastValuesPC", kMaxStimuli, offsetof(BlockStatus, contrastValuesPC)},
    {"float",  "powerValues", kMaxStimuli, offsetof(BlockStatus, powerValues)},
    {"long",   "numRepsEachStim", kMaxStimuli, offsetof(BlockStatus, numRepsEachStim)},
    {"long",   "repsRemainingEachStim", kMaxStimuli, offsetof(BlockStatus, repsRemainingEachStim)},
    {"long",   "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",   "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",   "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",   "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",   "stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)},
    {"float",  "contrastPC", 1, offsetof(TrialDesc, contrastPC)},
    {"float",  "optiPowerMW", 1, offsetof(TrialDesc, optiPowerMW)},
    {"float",  "quenchPowerMW", 1, offsetof(TrialDesc, quenchPowerMW)},
    {"long",   "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",   "optiRampMS", 1, offsetof(TrialDesc, optiRampMS)},
    {"long",   "optiDurMS", 1, offsetof(TrialDesc, optiDurMS)},
    {"long",   "quenchDurMS", 1, offsetof(TrialDesc, quenchDurMS)},
    {"long",   "optiDelayMS", 1, offsetof(TrialDesc, optiDelayMS)},
    {"long",   "quenchDelayMS", 1, offsetof(TrialDesc, quenchDelayMS)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",   "stimDurMS", 1, offsetof(StimSetting, stimDurMS)},
    {"long",   "stimOnTimeMS", 1, offsetof(StimSetting, stimOnTimeMS)},
    {"float",  "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",  "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",  "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},

    {"float",  "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"long",   "contrasts", 1, offsetof(StimSetting, contrasts)},
    {"long",   "contrastScale", 1, offsetof(StimSetting, contrastScale)},
    {"float",  "maxContrastPC", 1, offsetof(StimSetting, maxContrastPC)},
    {"float",  "minContrastPC", 1, offsetof(StimSetting, minContrastPC)},
    {nil}};

EventDefinition SQEvents[] = {
// recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"syntheticData",      sizeof(long),           {"long"}},
    {"gabor",              sizeof(Gabor),          {"struct", "gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"stimSetting",        sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"eccentricityDeg",    sizeof(float),          {"float"}},
    {"polarAngleDeg",      sizeof(float),          {"float"}},
    {"blockLimit",         sizeof(long),           {"long"}},
    {"intertrialMS",       sizeof(long),           {"long"}},
    {"intertrialJitterPC", sizeof(long),           {"long"}},
    {"acquireMS",          sizeof(long),           {"long"}},
    {"responseLimitMS",    sizeof(long),           {"long"}},
    // timing parameters
    {"stimDurMS",          sizeof(long),           {"long"}},
    {"preStimMinMS",       sizeof(long),           {"long"}},
    {"preStimMaxMS",       sizeof(long),           {"long"}},
    {"tooFastTimeMS",      sizeof(long),           {"long"}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    // declared at start of each trial
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    // marking the course of each trial

    {"contrastPC",          sizeof(float),  {"float"}},
    {"waitReady",           0,              {"no data"}},
    {"stimulusOffTime",     0,              {"no data"}},
    {"stimulusOnTime",      0,              {"no data"}},
    {"tooFast",             0,              {"no data"}},
    {"waitResponse",        0,              {"no data"}},
    {"reactTimeMS",         sizeof(long),   {"long"}},
    {"totalRunTimeS",       sizeof(float),  {"float"}},
    {"minRunTimeS",         sizeof(float),  {"float"}},
    {"errorTimeoutMS",      sizeof(long),   {"long"}},
    {"taskMode",            sizeof(long),   {"long"}},
    {"reset",               sizeof(long),   {"long"}},
};

BlockStatus             blockStatus = {};
BOOL                    resetFlag;
LLTaskPlugIn            *task = nil;

@implementation StimQuench

// Start the method that will collect data from the event buffer
- (void)activate;
{ 
    long longValue;

    [super activate];

    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

    // Declare our data events
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:SQEvents count:(sizeof(SQEvents) / sizeof(EventDefinition))];

    // Erase the stimulus display
    self.stimuli = [[SQStimuli alloc] init];
    
    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"SQControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"StimQuench: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[SQBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[SQSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
    longValue = 0;
    [task.self.dataDoc putEvent:@"reset" withData:&longValue];
    [self checkSubjectNumber];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [SQUtilities updateBlockStatus];
    [SQUtilities postFileEvents];
    [[NSRunningApplication currentApplication] activateWithOptions:NSApplicationActivateAllWindows];   // in front Matlab
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
}

- (void)checkSubjectNumber;
{
    static long lastSubjectNumber = -1;

    long subjectNumber = [[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey];
    if (lastSubjectNumber != subjectNumber) {           // called twice for each change if we don't stop it.
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kSQMinRunTimeS];
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kSQTotalRunTimeS];
        [self.dataDoc putEvent:@"subjectNumber" withData:&subjectNumber];
        lastSubjectNumber = subjectNumber;
    }
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
}

// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];

    [self.matlabController deactivate];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions ];
    
    // Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"SQControlPanel"];
    [self.controlPanel.window close];

    // Remove our settings from NSUserDefaults

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"SQControlPanel"];
    self.controlPanel = nil;
    self.observerKeys = nil;
    self.settingsController = nil;
}

- (void)dispatchSetResetButtonEnabled:(BOOL)state;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.controlPanel setResetButtonEnabled:state];
    });
}

- (IBAction)doGaborSettings:(id)sender;
{
    [self.stimuli doGaborSettings];
}

- (IBAction)doReset:(id)sender;
{
    [SQUtilities requestReset];
}

// Changing settings requires that all plugin bindings be release, including those for visual stimuli.  For that
// reason, we must destroy and reinstantiate the stimuli.  Needless to say, this shouldn't be done while the task
// is running.

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[SQStimuli alloc] init];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"StimQuench: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"SQ"])) {
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    task = self;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;

    [NSValueTransformer  setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [task.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
                @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [task.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:task.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"StimQuench" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[SQStateSystem alloc] init];
    self.matlabController = [[SQMatlabController alloc] initWithMatFile:@"SQMatlab"
                            subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey]];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"SQControlPanel";
    [self.controlPanel.window setFrameUsingName:@"SQControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"StimQuench", @"StimQuench")];
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                                                                                            context:(void *)context;
{
    static BOOL tested = NO;
    NSString *key;
    id newValue;
    long longValue;

    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kSQReactMSKey]) {
        longValue = task.behaveMonitor.reactMS;
        [self.dataDoc putEvent:@"reactMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSQVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSQVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSQNumStimKey] || [key isEqualTo:kSQMaxContrastPCKey] ||
                                 [key isEqualTo:kSQMinContrastPCKey] || [key isEqualTo:kSQContrastScaleKey]) {
        [self updateArray];
    }
    else if ([key isEqualTo:kSQPowersKey] || [key isEqualTo:kSQMaxPowerMWKey] ||
                                         [key isEqualTo:kSQMinPowerMWKey] || [key isEqualTo:kSQPowerScaleKey]) {
        [self updateArray];
    }
    else if ([key isEqualTo:kSQStimulusArrayKey]) {
        [SQUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kLLSubjectNumberKey]) {
        [self checkSubjectNumber];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1920;
    displayMode.heightPix = 1080;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 60;
    return displayMode;
}

- (void)setMode:(TaskMode)newMode;
{
    [super setMode:newMode];
    if (self.taskStatus.mode == kTaskRunning) {
        [self dispatchSetResetButtonEnabled:NO];
    }
    else if (self.taskStatus.mode == kTaskIdle) {
        [self dispatchSetResetButtonEnabled:YES];
    }
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kSQTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [SQUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in each block

- (void)updateArray;
{
    long index, count, oldCount, contrastScale, powerScale;
    float minContrastPC, maxContrastPC, logMinContrastPC, logMaxContrastPC;
    float minPowerMW, maxPowerMW, logMinPowerMW, logMaxPowerMW;
    float newContrast, newPower;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;

    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:
                                                     [NSString stringWithFormat:@"values.%@", kSQStimulusArrayKey]];
    minContrastPC = [[NSUserDefaults standardUserDefaults] floatForKey:kSQMinContrastPCKey];
    maxContrastPC = [[NSUserDefaults standardUserDefaults] floatForKey:kSQMaxContrastPCKey];
    contrastScale = [[NSUserDefaults standardUserDefaults] integerForKey:kSQContrastScaleKey];
    minPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kSQMinPowerMWKey];
    maxPowerMW = [[NSUserDefaults standardUserDefaults] floatForKey:kSQMaxPowerMWKey];
    powerScale = [[NSUserDefaults standardUserDefaults] integerForKey:kSQPowerScaleKey];
    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kSQStimulusArrayKey]];
    oldCount = array.count;
    count = [[NSUserDefaults standardUserDefaults] integerForKey:kSQNumStimKey];
    if (oldCount > count) {                         // fewer than before, truncate the table
        [array removeObjectsInRange:NSMakeRange(count, oldCount - count)];
    }
    else if (count > oldCount) {                    // more than before, pad the table
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                           @10.0f, kSQArrayContrastKey,
                           [NSNumber numberWithLong:0.1], kSQArrayPowerKey,
                           @1L, kSQArrayRepsKey,
                           nil];
        for (index = oldCount; index < count; index++) {
            [array addObject:changeEntry];
        }
    }
    for (index = newContrast = newPower = 0; index < count; index++) {
        if (count <= 1) {
            newContrast = minContrastPC;
            newPower = minPowerMW;
        }
        else {
            if (contrastScale == kLinear || minContrastPC <= 0 || maxContrastPC <= 0) {
                newContrast = minContrastPC + index * (maxContrastPC - minContrastPC) / (count - 1);
            }
            else if (contrastScale == kLogarithmic) {
                logMinContrastPC = log(minContrastPC);
                logMaxContrastPC = log(maxContrastPC);
                newContrast = exp(logMinContrastPC + index * (logMaxContrastPC- logMinContrastPC) / (count - 1));
            }
            if (powerScale == kLinear || minPowerMW <= 0 || maxPowerMW <= 0) {
                newPower = minPowerMW + index * (maxPowerMW - minPowerMW) / (count - 1);
            }
            else if (powerScale == kLogarithmic) {
                logMinPowerMW = log(minPowerMW);
                logMaxPowerMW = log(maxPowerMW);
                newPower = exp(logMinPowerMW + index * (logMaxPowerMW- logMinPowerMW) / (count - 1));
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:array[index]];
        changeEntry[kSQArrayContrastKey] = @(newContrast);
        changeEntry[kSQArrayPowerKey] = @(newPower);
        array[index] = changeEntry;
    }

    [[NSUserDefaults standardUserDefaults] setObject:array forKey:kSQStimulusArrayKey];
    [SQUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                              forKeyPath:[NSString stringWithFormat:@"values.%@", kSQStimulusArrayKey]
                                options:NSKeyValueObservingOptionNew context:nil];
}

#define kAOChannels 2

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long c;
    float maxPower;
    NSAttributedString *aString;
    NSTextField *fields[kAOPairChannels] = {maxPowerOptiText, maxPowerQuenchText};
    NSString *powerTypes[kAOPairChannels] = {@"Optical", @"Quench"};

    if (notification.object == stimulusDialog) {
        for (c = 0; c < kAOPairChannels; c++) {
            maxPower = [task.dataController maxMWForChannel:c];
            if (maxPower > 0) {
                aString = [[NSAttributedString alloc]
                       initWithString:[NSString stringWithFormat:@"%@ max. power %0.3f mW", powerTypes[c], maxPower]
                       attributes:@{NSForegroundColorAttributeName: [NSColor blackColor]}];
            }
            else {
                aString = [[NSAttributedString alloc] initWithString:
                           NSLocalizedString(@"No calibration", @"No calibration")
                           attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
            }
            fields[c].attributedStringValue = aString;
        }
    }
}

@end
