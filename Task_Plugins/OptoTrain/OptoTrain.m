//
// OptoTrain.m
// OptoTrain
//
// Copyright 2006-2026 All rights reserved.
//

#import "OT.h"
#import "OptoTrain.h"
#import "OTSummaryController.h"
#import "OTBehaviorController.h"
#import "OTMatlabController.h"
#import "OTUtilities.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kOTStimulusArrayKey, kOTBlockLimitKey,kOTReactMSKey, kOTVisualDurMSKey, kOTNumStimKey,\
    kOTMinContrastPCKey,kOTMaxContrastPCKey, kOTContrastScaleKey, kOTDefaultPowerMWKey, kOTOptoTriggerKey,\
    kLLSubjectNumberKey]

typedef NS_ENUM(long, StimScaling) {kLinear = 0, kLogarithmic};

EventDataDef gaborStructDef[] = kLLGaborEventDesc;
EventDataDef optoTrainStructDef[] = kLLOptoTrainEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numStim", 1, offsetof(BlockStatus, numStim)},
    {"long",   "optoTrigger", 1, offsetof(BlockStatus, optoTrigger)},
    {"float",  "contrastValuesPC", kMaxStimuli, offsetof(BlockStatus, contrastValuesPC)},
    {"float",  "powerValues", kMaxStimuli, offsetof(BlockStatus, powerValues)},
    {"long",   "numRepsEachStim", kNumOptoTypes * kMaxStimuli, offsetof(BlockStatus, numRepsEachStim)},
    {"long",   "repsRemainingEachStim", kNumOptoTypes * kMaxStimuli, offsetof(BlockStatus, repsRemainingEachStim)},
    {"long",   "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",   "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",   "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",   "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",   "stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)},
    {"long",   "optoIndex", 1, offsetof(TrialDesc, optoIndex)},
    {"float",  "contrastPC", 1, offsetof(TrialDesc, contrastPC)},
    {"float",  "optoPowerMW", 1, offsetof(TrialDesc, optoPowerMW)},
    {"long",   "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",   "optoRampMS", 1, offsetof(TrialDesc, optoRampMS)},
    {"long",   "optoDurMS", 1, offsetof(TrialDesc, optoDurMS)},
    {"long",   "optoDelayMS", 1, offsetof(TrialDesc, optoDelayMS)},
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

EventDefinition OTEvents[] = {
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
    {"trial",              sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"optoTrainData",      sizeof(OptoTrainData),  {"struct", "optoTrainData", 1, 0, sizeof(OptoTrainData),
                                                                                            optoTrainStructDef}},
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
    {"AOStart",             0,              {"no data"}},
    {"AOEnd",               0,              {"no data"}},
    {"taskMode",            sizeof(long),   {"long"}},
    {"reset",               sizeof(long),   {"long"}},
};

OptoTrain *OTTask = nil;

@interface OptoTrain()
{
    NSWindowController      *behaviorController;
    BlockStatus             blockStatus;
    IBOutlet NSTextField    *maxPowerOptoText;
    IBOutlet NSMenuItem     *probeMenuItem;
    IBOutlet NSWindow       *stimulusDialog;
    NSWindowController      *summaryController;
    NSArray                 *topLevelObjects;
    TrialDesc               trial;
}

@property long lastSubjectNumber;
@property (strong) NSArray *observerKeyArray;

@end
@implementation OptoTrain

// Start the method that will collect data from the event buffer
- (void)activate;
{ 
    [super activate];

    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

    // Declare our data events
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:OTEvents count:(sizeof(OTEvents) / sizeof(EventDefinition))];

    // Erase the stimulus display
    self.stimuli = [[OTStimuli alloc] init];
    [self.stimuli setDiodeGate:kGateLow leverGate:kGateLow];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"OTControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptoTrain: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[OTBehaviorController alloc] initWithWindowNibName:@"OTBehaviorController"];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[OTSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
    [OTUtilities reset];
    [self checkSubjectNumber];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [OTUtilities updateBlockStatus];
    [OTUtilities postFileEvents];
    [[NSRunningApplication currentApplication] activateWithOptions:NSApplicationActivateAllWindows];   // in front Matlab
    
    NSLog(@"Debugging OptoTrain Activated");
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
}

- (void)checkSubjectNumber;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long subjectNumber = [defaults integerForKey:kLLSubjectNumberKey];
    if (self.lastSubjectNumber != subjectNumber) {           // called twice for each change if we don't stop it.
        [defaults setFloat:0.0 forKey:kOTMinRunTimeS];
        [defaults setFloat:0.0 forKey:kOTTotalRunTimeS];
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
    [self.collectorTimer invalidate];

    [self.matlabController deactivate];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions ];
    
    // Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"OTControlPanel"];
    [self.controlPanel.window close];

    // Legacy task plugins might face the gate circuit without controlling it.  Set the photodiode gate enabled
    [self.stimuli setDiodeGate:kGateHigh leverGate:kGateLow];
    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
//    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"OTControlPanel"];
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

- (IBAction)doOptoTrain:(id)sender;
{
    [self.stimuli doOptoTrainParameters];
}

- (IBAction)doReset:(id)sender;
{
    [OTUtilities requestReset];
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
    self.stimuli = [[OTStimuli alloc] init];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptoTrain: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (void)handleAOScanCompletion;
{
    NSLog(@"OptoTrain:handleAOScanCompletion: scan marked as complete");
    [self.dataController stopScanOfType:kAOScan];
    self.AODone = YES;
    [self.dataDoc putEvent:@"AOEnd"];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"OT"])) {
        _pBS = &blockStatus;
        _pT = &trial;
        _lastSubjectNumber = -1;
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    OTTask = self;

    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;

    [NSValueTransformer  setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [self.dataController deviceWithName:@"Synthetic"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
                @"Can't find data device named \"Synthetic\", trying \"None\" instead."];
        digitalOutDevice = [self.dataController deviceWithName:@"None"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"None\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithName:self.name prefix:self.prefix
                                                    controller:self.dataController device:digitalOutDevice];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initForTask:self];

    // Load the items in the nib
    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"OptoTrain" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[OTStateSystem alloc] init];
    self.matlabController = [[OTMatlabController alloc] initWithMatFile:@"OTMatlab"
                            subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey]];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"OTControlPanel";
    [self.controlPanel.window setFrameUsingName:@"OTControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"OptoTrain", @"OptoTrain")];
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                                                                                            context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kOTReactMSKey]) {
        longValue = self.behaveMonitor.reactMS;
        [self.dataDoc putEvent:@"reactMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOTVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOTVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOTNumStimKey] || [key isEqualTo:kOTMaxContrastPCKey] ||
                                 [key isEqualTo:kOTMinContrastPCKey] || [key isEqualTo:kOTContrastScaleKey]) {
        [self updateArray:NO];
    }
    else if ([key isEqualTo:kOTDefaultPowerMWKey]) {
        [self updateArray:YES];
    }
    else if ([key isEqualTo:kOTStimulusArrayKey]) {
        [OTUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:_pBS];
    }
    else if ([key isEqualTo:kOTOptoTriggerKey]) {
        [OTUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:_pBS];
        [OTUtilities reset];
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
        [self.defaults setInteger:self.taskStatus.status forKey:kOTTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [OTUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

- (void)timeAOScan:(long)delayMS;
{
    self.AODone = NO;
    [self.dataDoc putEvent:@"AOStart"];
    NSLog(@"OptoTrain:timeAOScan: timing AO Scan");
    dispatch_time_t popTime = dispatch_time(DISPATCH_TIME_NOW,
                                            (int64_t)((double)(delayMS + 100) / MSEC_PER_SEC * NSEC_PER_SEC));
    dispatch_after(popTime, dispatch_get_main_queue(), ^{
        [self handleAOScanCompletion];
    });
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in each block
- (void)updateArray:(BOOL)defaultPowerChange;
{
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:
                                                     [NSString stringWithFormat:@"values.%@", kOTStimulusArrayKey]];
    float minContrastPC = [self.defaults floatForKey:kOTMinContrastPCKey];
    float maxContrastPC = [self.defaults floatForKey:kOTMaxContrastPCKey];
    float defaultPowerMW = [self.defaults floatForKey:kOTDefaultPowerMWKey];
    float maxPowerMW = [self.dataController maxMWForChannel:0];
    if (defaultPowerMW > maxPowerMW) {
        [self.defaults setFloat:maxPowerMW forKey:kOTDefaultPowerMWKey];
        defaultPowerMW = maxPowerMW;
    }
    NSMutableArray *array = [NSMutableArray arrayWithArray:[self.defaults arrayForKey:kOTStimulusArrayKey]];
    long oldCount = array.count;
    long count = [self.defaults integerForKey:kOTNumStimKey];
    if (oldCount > count) {                         // fewer than before, truncate the table
        [array removeObjectsInRange:NSMakeRange(count, oldCount - count)];
    }
    else if (count > oldCount) {                    // more than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                           @10.0f, kOTArrayContrastKey,  [NSNumber numberWithLong:defaultPowerMW], kOTArrayPowerKey,
                           @1L, kOTArrayNoOptoRepsKey, @0L, kOTArrayOptoRepsKey, nil];
        for (long index = oldCount; index < count; index++) {
            [array addObject:changeEntry];
        }
    }
    long newContrast;
    for (long index = newContrast = 0; index < count; index++) {
        if (count <= 1) {
            newContrast = minContrastPC;
        }
        else {
            StimScaling contrastScale = [self.defaults integerForKey:kOTContrastScaleKey];
            if (contrastScale == kLinear || minContrastPC <= 0 || maxContrastPC <= 0) {
                newContrast = minContrastPC + index * (maxContrastPC - minContrastPC) / (count - 1);
            }
            else if (contrastScale == kLogarithmic) {
                float logMinContrastPC = log(minContrastPC);
                float logMaxContrastPC = log(maxContrastPC);
                newContrast = exp(logMinContrastPC + index * (logMaxContrastPC- logMinContrastPC) / (count - 1));
            }
        }
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:array[index]];
        changeEntry[kOTArrayContrastKey] = @(newContrast);
        changeEntry[kOTArrayPowerKey] = @(defaultPowerMW);
        array[index] = changeEntry;
    }

    [self.defaults setObject:array forKey:kOTStimulusArrayKey];
    [OTUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:_pBS];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                              forKeyPath:[NSString stringWithFormat:@"values.%@", kOTStimulusArrayKey]
                                options:NSKeyValueObservingOptionNew context:nil];
}

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    if (notification.object == stimulusDialog) {
        float maxPower = [self.dataController maxMWForChannel:0];
        NSAttributedString *aString;
        if (maxPower > 0) {
            aString = [[NSAttributedString alloc]
                   initWithString:[NSString stringWithFormat:@"Optical max. power %0.3f mW", maxPower]
                   attributes:@{NSForegroundColorAttributeName: [NSColor blackColor]}];
        }
        else {
            aString = [[NSAttributedString alloc] initWithString:
                       NSLocalizedString(@"No calibration", @"No calibration")
                       attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
        }
        maxPowerOptoText.attributedStringValue = aString;
    }
}

@end
