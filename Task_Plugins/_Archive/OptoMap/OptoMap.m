//
// OptoMap.m
// OptoMap
//
// Copyright 2006-2025 All rights reserved.
//

#import "OM.h"
#import "OptoMap.h"
#import "OMSummaryController.h"
#import "OMBehaviorController.h"
#import "OMMatlabController.h"
#import "OMUtilities.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kOMStimTableKey,kOMBlockLimitKey,kOMReactMSKey, kOMVisualDurMSKey,\
    kOMContrastScaleKey, kOMPowerScaleKey, kOMQuenchPowerMWKey, kOMSubjectNumberKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numStim", kNumParams, offsetof(BlockStatus, numStim)},
    {"float",  "contrastValuesPC", kMaxStimuli, offsetof(BlockStatus, contrastValuesPC)},
    {"float",  "directionValuesDeg", kMaxStimuli, offsetof(BlockStatus, directionValuesDeg)},
    {"float",  "powerValuesMW", kMaxStimuli, offsetof(BlockStatus, powerValuesMW)},
    {"long",   "stimDoneThisBlock", 1, offsetof(BlockStatus, stimDoneThisBlock)},
    {"long",   "stimPerBlock",  1, offsetof(BlockStatus, stimPerBlock)},
    {"long",   "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",   "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",   "contrastIndex", 1, offsetof(TrialDesc, contrastIndex)},
    {"long",   "directionIndex", 1, offsetof(TrialDesc, directionIndex)},
    {"long",   "powerIndex", 1, offsetof(TrialDesc, powerIndex)},
    {"float",  "contrastPC", 1, offsetof(TrialDesc, contrastPC)},
    {"float",  "directionDeg", 1, offsetof(TrialDesc, directionDeg)},
    {"float",  "optoPowerMW", 1, offsetof(TrialDesc, optoPowerMW)},
    {"float",  "quenchPowerMW", 1, offsetof(TrialDesc, quenchPowerMW)},
    {"long",   "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",   "optoRampMS", 1, offsetof(TrialDesc, optoRampMS)},
    {"long",   "optoDurMS", 1, offsetof(TrialDesc, optoDurMS)},
    {"long",   "quenchDurMS", 1, offsetof(TrialDesc, quenchDurMS)},
    {"long",   "optoDelayMS", 1, offsetof(TrialDesc, optoDelayMS)},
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

EventDefinition OMEvents[] = {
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
    {"optoStimOnTime",      0,              {"no data"}},
    {"optoStimOn",          sizeof(long),   {"long"}},
};

BlockStatus             blockStatus = {};
BOOL                    resetFlag;
LLTaskPlugIn            *task = nil;

@interface OptoMap()

@end

@implementation OptoMap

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
    [self.dataDoc defineEvents:OMEvents count:(sizeof(OMEvents) / sizeof(EventDefinition))];

    // Erase the stimulus display
    self.stimTable = [[OMStimTable alloc] init];
    self.stimuli = [[OMStimuli alloc] init];
    
    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"OMControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptoMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[OMBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[OMSummaryController alloc] initWithPrefix:self.prefix];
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
    [self.stimTable updateBlockStatus];
    [OMUtilities postFileEvents];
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

    long subjectNumber = [[NSUserDefaults standardUserDefaults] integerForKey:kOMSubjectNumberKey];
    if (lastSubjectNumber != subjectNumber) {           // called twice for each change if we don't stop it.
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOMMinRunTimeS];
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kOMTotalRunTimeS];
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
    [self.controlPanel.window saveFrameUsingName:@"OMControlPanel"];
    [self.controlPanel.window close];

    // Remove our settings from NSUserDefaults

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    self.stimTable = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"OMControlPanel"];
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
    [OMUtilities requestReset];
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
    self.stimuli = [[OMStimuli alloc] init];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptoMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"OM"])) {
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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"OptoMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[OMStateSystem alloc] init];
    self.matlabController = [[OMMatlabController alloc] initWithMatFile:@"OMMatlab"
                            subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kOMSubjectNumberKey]];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"OMControlPanel";
    [self.controlPanel.window setFrameUsingName:@"OMControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"OptoMap", @"OptoMap")];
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
    if ([key isEqualTo:kOMReactMSKey]) {
        longValue = task.behaveMonitor.reactMS;
        [self.dataDoc putEvent:@"reactMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOMVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOMVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOMContrastScaleKey] || [key isEqualTo:kOMPowerScaleKey]) {
        [self.stimTable updateBlockStatus];
    }
    else if ([key isEqualTo:kOMStimTableKey]) {
        [self.stimTable updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOMSubjectNumberKey]) {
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kOMTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [OMUtilities postFileEvents];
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
}

#define kAOChannels 2

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long c;
    float maxPower;
    NSAttributedString *aString;
    NSTextField *fields[kAOPairChannels] = {maxPowerOptoText, maxPowerQuenchText};
    NSString *powerTypes[kAOPairChannels] = {@"Optocal", @"Quench"};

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
