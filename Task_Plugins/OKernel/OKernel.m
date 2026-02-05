//
// OKernel.m
// OKernel
//
// Copyright 2018-2026. All rights reserved.
//
#import "OKSummaryController.h"
#import "OKBehaviorController.h"
#import "OKMatlabController.h"
#import "OKUtilities.h"
#import <Lablib/LLGETransformer.h>
#import <Lablib/LLIntToTextTransformer.h>

#define keys    @[kOKBlockLimitKey, kOKVisualStimTypeKey, kOKStimDurMSKey,\
    kOKGaborArrayKey, kOKContrastsKey, kOKMinContrastPCKey, kOKMaxContrastPCKey, kOKContrastScaleKey, kOKLEDArrayKey,\
    kOKPowersKey, kOKMinPowerMWKey, kOKMaxPowerMWKey, kOKPowerScaleKey, kOKMeanPowerMWKey, kOKPulseDurMSKey,\
    kLLSubjectNumberKey, kOKPreStimMaxMSKey, kOKBlockLimitKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "visualStimType", 1, offsetof(BlockStatus, visualStimType)},
    {"long",    "numVisualStim", 1, offsetof(BlockStatus, numVisualStim)},
    {"float",   "stimValues", kMaxVisStim, offsetof(BlockStatus, stimValues)},
    {"long",    "numRepsEachValue", kMaxVisStim * kMaxOptoType, offsetof(BlockStatus, numRepsEachValue)},
    {"long",    "repsRemainingEachValue",  kMaxVisStim * kMaxOptoType, offsetof(BlockStatus, repsRemainingEachValue)},
    {"long",    "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",       "serialNumber", 1, offsetof(TrialDesc, serialNumber)},
    {"long",       "visualStimType", 1, offsetof(TrialDesc, visualStimType)},
    {"long",       "visualStimIndex", 1, offsetof(TrialDesc, visualStimIndex)},
    {"float",      "visualStimValue", 1, offsetof(TrialDesc, visualStimValue)},
    {"long",       "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",       "visualRampDurMS", 1, offsetof(TrialDesc, visualRampDurMS)},
    {"long",       "gaborStartFrame", 1, offsetof(TrialDesc, gaborStartFrame)},
    {"long",       "gaborRampEndFrame", 1, offsetof(TrialDesc, gaborRampEndFrame)},
    {"long",       "gaborEndFrame", 1, offsetof(TrialDesc, gaborEndFrame)},
    {"long",       "optoIndex", 1, offsetof(TrialDesc, optoIndex)},
    {"float",      "pulseContrast", 1, offsetof(TrialDesc, pulseContrast)},
    {"long",       "pulseDurMS", 1, offsetof(TrialDesc, pulseDurMS)},
    {"long",       "delayLEDFromTriggerMS", 1, offsetof(TrialDesc, delayLEDFromTriggerMS)},
    {"float",      "meanPowerMW", 1, offsetof(TrialDesc, meanPowerMW)},
    {"long",       "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"boolean",    "syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"boolean",    "syntheticDigitalOutput", 1, offsetof(TrialDesc, syntheticDigitalOutput)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",       "stimDurMS", 1, offsetof(StimSetting, stimDurMS)},
    {"long",       "stimOnTimeMS", 1, offsetof(StimSetting, stimOnTimeMS)},
    {"float",      "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",      "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",      "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",      "meanPowerMW", 1, offsetof(StimSetting, meanPowerMW)},
    {"long",       "powers", 1, offsetof(StimSetting, powers)},
    {"long",       "powerScale", 1, offsetof(StimSetting, powerScale)},
    {"float",      "maxPowerMW", 1, offsetof(StimSetting, maxPowerMW)},
    {"float",      "minPowerMW", 1, offsetof(StimSetting, minPowerMW)},
    {nil}};

EventDefinition OKEvents[] = {
// recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m

    {"stimSetting",        sizeof(StimSetting), {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"eccentricityDeg",    sizeof(float),       {"float"}},
    {"polarAngleDeg",      sizeof(float),       {"float"}},
    {"blockLimit",         sizeof(long),        {"long"}},
    {"intertrialMS",       sizeof(long),        {"long"}},
    {"intertrialJitterPC", sizeof(long),        {"long"}},
    {"acquireMS",          sizeof(long),        {"long"}},
    {"responseLimitMS",    sizeof(long),        {"long"}},
    // timing parameters
    {"stimDurMS",          sizeof(long),        {"long"}},
    {"preStimMinMS",       sizeof(long),        {"long"}},
    {"preStimMaxMS",       sizeof(long),        {"long"}},
    {"tooFastTimeMS",      sizeof(long),        {"long"}},
    {"blockStatus",        sizeof(BlockStatus), {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    // declared at start of each trial
    {"trial",              sizeof(TrialDesc),   {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    // marking the course of each trial
    {"zeroOptoFromPhotoDiode", sizeof(long),    {"long"}},                          // delay frmo PD to opto start
    {"optoStepTimesMS",    sizeof(long),        {"long", "optoStepTimesMS", -1}},   // opto step times re vis stimon
    {"optoStepPowerMW",    sizeof(float),       {"float", "optoStepPowerMW", -1}},  // corresponding step powers
    {"meanPowerMW",        sizeof(float),       {"float"}},
    {"visualStimValue",    sizeof(float),       {"float"}},
    {"gabor",               sizeof(Gabor),      {"struct", "gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"waitReady",          0,                   {"no data"}},
    {"trialLeverDown",     0,                   {"no data"}},
    {"photodiode",         0,                   {"no data"}},
    {"stimulusOnTime",     0,                   {"no data"}},
    {"stimulusRampDoneTime",    0,              {"no data"}},
    {"stimulusOffTime",    0,                   {"no data"}},
    {"tooFast",            0,                   {"no data"}},
    {"waitResponse",       0,                   {"no data"}},
    {"reactTimeMS",        sizeof(long),        {"long"}},
    {"totalRunTimeS",      sizeof(float),       {"float"}},
    {"minRunTimeS",        sizeof(float),       {"float"}},
    // others
    {"taskMode",           sizeof(long),        {"long"}},
    {"reset",              sizeof(long),        {"long"}},
};

BlockStatus blockStatus = {};
OKernel     *task = nil;

BOOL        resetFlag;

@interface OKernel()

@property long lastSubjectNumber;
@end

@implementation OKernel

// Start the method that will collect data from the event buffer

- (void)activate;
{
    // Load the self.active settings for this plugin into StandardUserDefaults.  After that, register defaults,
    // to cover any settings that have never been set

    [super activate];

    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:OKEvents count:(sizeof(OKEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

// Erase the stimulus display

    self.stimuli = [[OKStimuli alloc] init];
    
// Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"OKControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OKernel: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[OKBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[OKSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];

    // Set up the data collector to handle our data types
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [OKUtilities updateBlockStatus];
    [OKUtilities postFileEvents];
}

- (void)checkSubjectNumber;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long subjectNumber = [defaults integerForKey:kLLSubjectNumberKey];
    if (self.lastSubjectNumber != subjectNumber) {           // called twice for each change if we don't stop it.
        [defaults setFloat:0.0 forKey:kOKMinRunTimeS];
        [defaults setFloat:0.0 forKey:kOKTotalRunTimeS];
        [self.dataDoc putEvent:@"subjectNumber" withData:&subjectNumber];
        self.lastSubjectNumber = subjectNumber;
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
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    [self.collectorTimer invalidate];
    [self.matlabController deactivate];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];
    
// Release all the display windowsv

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"OKControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    self.stateSystem = nil;
    self.controlPanel = nil;
    self.observerKeys = nil;
}

- (IBAction)doGaborSettings:(id)sender;
{
    [self.stimuli.gabor runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    [OKUtilities requestReset];
}

// We need to remove ourselves from observing KVB before we change settings. Otherwise the observer
// actions get called as each setting is removed, which can lead to some unexpected behavior.

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.gabor unbindValues];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    [self.stimuli.gabor bindValuesToKeysWithPrefix:@"OK"];
    [OKUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [OKUtilities requestReset];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OKernel: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"OK"])) {
        _lastSubjectNumber = -1;
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    LLGETransformer *transformGE1, *transformGE2;
    LLIntToTextTransformer *transformInt2Str;
    NSArray *theArray;
    
    task = self;
    self.usesGit = YES;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    self.trialCounter = 0;

// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

    transformGE1 = [[LLGETransformer alloc] init];
    transformGE1.value = 1;
    [NSValueTransformer setValueTransformer:transformGE1 forName:@"OKTransformGE1"];
    transformGE2 = [[LLGETransformer alloc] init];
    transformGE2.value = 2;
    [NSValueTransformer setValueTransformer:transformGE2 forName:@"OKTransformGE2"];
    transformInt2Str = [[LLIntToTextTransformer alloc] init];
    transformInt2Str.format = @"%d ms Delay";
    [NSValueTransformer setValueTransformer:transformInt2Str forName:@"OKTransformInt2Str"];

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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"OKernel" owner:self
                                                  topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[OKStateSystem alloc] init];
    self.matlabController = [[OKMatlabController alloc] initWithMatFile:@"OKMatlab"
                        subjectNumber:task.behaveMonitor.subjectNumber];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"OKControlPanel";
    [self.controlPanel.window setFrameUsingName:@"OKControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"OKernel", @"OKernel")];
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
    if ([key isEqualTo:kOKRespLimitMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOKRespLimitMSKey];
        [self.dataDoc putEvent:@"responseLimitMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOKVisualStimTypeKey]) {
        [OKUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
        [visualStimTabView selectTabViewItemAtIndex:[[NSUserDefaults standardUserDefaults]
                                                     integerForKey:kOKVisualStimTypeKey]];
    }
    else if ([key isEqualTo:kOKStimDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOKStimDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }    
    else if ([key isEqualTo:kOKContrastsKey] || [key isEqualTo:kOKMaxContrastPCKey] ||
             [key isEqualTo:kOKMinContrastPCKey] || [key isEqualTo:kOKContrastScaleKey]) {
        [OKUtilities setArrayToCount:kGaborType];
        [OKUtilities setArrayValues:kGaborType];
        [OKUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOKPowersKey] || [key isEqualTo:kOKMaxPowerMWKey] ||
             [key isEqualTo:kOKMinPowerMWKey] || [key isEqualTo:kOKPowerScaleKey]) {
        [OKUtilities setArrayToCount:kLEDType];
        [OKUtilities setArrayValues:kLEDType];
        [OKUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOKGaborArrayKey] || [key isEqualTo:kOKLEDArrayKey] || [key isEqualTo:kOKBlockLimitKey]) {
        [OKUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kLLSubjectNumberKey]) {
        [self checkSubjectNumber];
    }
    else if ([key isEqualTo:kOKPreStimMaxMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOKPreStimMaxMSKey];
        [self.dataDoc putEvent:@"preStimMaxMS" withData:&longValue];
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

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kOKTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [OKUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long channel;
    float maxPower;
    NSAttributedString *aString;
    NSTextFieldCell *textFields[] = {maxOpticalPowerText, maxVisualPowerText};
    
    if (notification.object == stimulusDialog) {
        [visualStimTabView selectTabViewItemAtIndex:[[NSUserDefaults standardUserDefaults]
                                                                            integerForKey:kOKVisualStimTypeKey]];
        for (channel = 0; channel < 2; channel++) {
            maxPower = [self.dataController maxMWForChannel:channel];
            if (maxPower > 0) {
                aString = [[NSAttributedString alloc]
                    initWithString:[NSString stringWithFormat:@"Max power %0.2f mW", maxPower]
                    attributes:@{NSForegroundColorAttributeName: [NSColor blackColor]}];
            }
            else {
                aString = [[NSAttributedString alloc] initWithString:NSLocalizedString(@"No power calibration", nil)
                    attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
            }
            textFields[channel].attributedStringValue = aString;
            textFields[channel].alignment = NSTextAlignmentRight;
        }
    }
}

@end
