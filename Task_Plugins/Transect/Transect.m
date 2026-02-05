//
// Transect.m
// Transect
//
// Copyright 2006-2026 All rights reserved.
//

#import "TR.h"
#import "Transect.h"
#import "TRSummaryController.h"
#import "TRBehaviorController.h"
#import "TRMatlabController.h"
#import "TRUtilities.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLSystemUtil.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>

#define keys @[kTRStimCountsArrayKey, kTRStimValuesArrayKey, kTRBlockLimitKey, kTRReactMSKey, kTRVisualDurMSKey,\
    kTRQuenchPowerMWKey, kLLSubjectNumberKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "numAzimuths", 1, offsetof(TRBlockStatus, numAzimuths)},
    {"long",   "numElevations", 1, offsetof(TRBlockStatus, numElevations)},
    {"long",   "numContrasts", 1, offsetof(TRBlockStatus, numContrasts)},
    {"long",   "numPowers", 1, offsetof(TRBlockStatus, numPowers)},
    {"float",  "azimuthsDeg", kMaxStimuli, offsetof(TRBlockStatus, azimuthsDeg)},
    {"float",  "elevationsDeg", kMaxStimuli, offsetof(TRBlockStatus, elevationsDeg)},
    {"float",  "contrastsPC", kMaxStimuli, offsetof(TRBlockStatus, contrastsPC)},
    {"float",  "powersMW", kMaxStimuli, offsetof(TRBlockStatus, powersMW)},
    {"long",   "stimDoneThisBlock", 1, offsetof(TRBlockStatus, stimDoneThisBlock)},
    {"long",   "stimPerBlock",  1, offsetof(TRBlockStatus, stimPerBlock)},
    {"long",   "blocksDone", 1, offsetof(TRBlockStatus, blocksDone)},
    {"long",   "blockLimit", 1, offsetof(TRBlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"boolean","topUpStimulus", 1, offsetof(StimDesc, topUpStimulus)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"long",    "frameRendered", 1, offsetof(StimDesc, frameRendered)},
    {"long",    "frameRateHz", 1, offsetof(StimDesc, frameRateHz)},
    {"float",   "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",   "contrastPC", 1, offsetof(StimDesc, contrastPC)},
    {"float",   "powerMW", 1, offsetof(StimDesc, powerMW)},
    {"long",    "azimuthIndex", 1, offsetof(StimDesc, azimuthIndex)},
    {"long",    "elevationIndex", 1, offsetof(StimDesc, elevationIndex)},
    {"long",    "contrastIndex", 1, offsetof(StimDesc, contrastIndex)},
    {"long",    "powerIndex", 1, offsetof(StimDesc, powerIndex)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"boolean","topUpStimulus", 1, offsetof(TrialDesc, topUpStimulus)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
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

EventDefinition TREvents[] = {
// recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"syntheticData",      sizeof(long),           {"long"}},
    {"gabor",              sizeof(Gabor),          {"struct", "gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"stimDesc",           sizeof(StimDesc),        {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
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
    {"blockStatus",        sizeof(TRBlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(TRBlockStatus), blockStatusDef}},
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

TRBlockStatus           trBlockStatus = {};
Transect                *task = nil;

@implementation Transect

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
    [self.dataDoc defineEvents:TREvents count:(sizeof(TREvents) / sizeof(EventDefinition))];

    // Erase the stimulus display

    self.stimuli = [[TRStimuli alloc] init];
    [self.stimuli updateBlockStatus];
    
    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"TRControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Transect: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[TRBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[TRSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
    longValue = 0;
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    [self checkSubjectNumber];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [self.stimuli updateBlockStatus];
    [TRUtilities postFileEvents];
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
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kTRMinRunTimeS];
        [[NSUserDefaults standardUserDefaults] setFloat:0.0 forKey:kTRTotalRunTimeS];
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
    [self.controlPanel.window saveFrameUsingName:@"TRControlPanel"];
    [self.controlPanel.window close];

    // Remove our settings from NSUserDefaults
    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"TRControlPanel"];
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
    [TRUtilities requestReset];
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
    self.stimuli = [[TRStimuli alloc] init];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Transect: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"TR"])) {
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
    self.usesGit = NO;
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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"Transect" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[TRStateSystem alloc] init];
    self.matlabController = [[TRMatlabController alloc] initWithMatFile:@"TRMatlab"
                    subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey]];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"TRControlPanel";
    [self.controlPanel.window setFrameUsingName:@"TRControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"Transect", @"Transect")];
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
    if ([key isEqualTo:kTRReactMSKey]) {
        longValue = task.behaveMonitor.reactMS;
        [self.dataDoc putEvent:@"reactMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTRVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTRVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTRStimCountsArrayKey] || [key isEqualTo:kTRStimValuesArrayKey]) {
        [self.stimuli updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&trBlockStatus];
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

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kTRTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [TRUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

#define kAOChannels 2

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long c;
    float maxPower;
    NSAttributedString *aString;
    NSTextField *fields[kAOChannels] = {maxPowerOptiText, maxPowerQuenchText};
    NSString *powerTypes[kAOChannels] = {@"Optical", @"Quench"};

    if (notification.object == stimulusDialog) {
        for (c = 0; c < kAOChannels; c++) {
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
