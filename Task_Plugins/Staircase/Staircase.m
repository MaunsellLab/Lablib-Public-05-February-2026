//
// Staircase.m
// Staircase
//
// Copyright 2018-2026 All rights reserved.
//

#import "STC.h"
#import "Staircase.h"
#import "STCSummaryController.h"
#import "STCBehaviorController.h"
#import "STCMatlabController.h"
#import "STCUtilities.h"
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kSTCStimTypeKey, kSTCRespLimitMSKey, kSTCVisualDurMSKey, kSTCMinContrastPCKey, kSTCMaxContrastPCKey,\
    kSTCMinPowerMWKey, kSTCMaxPowerMWKey, kSTCQuenchPowerMWKey, kLLSubjectNumberKey,\
    kSTCContrastGuessKey, kSTCPowerGuessKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",   "stimType", 1, offsetof(BlockStatus, stimType)},
    {"long",   "visualDurMS", 1, offsetof(BlockStatus, visualDurMS)},
    {"long",   "minContrastPC", 1, offsetof(BlockStatus, minContrastPC)},
    {"long",   "maxContrastPC", 1, offsetof(BlockStatus, maxContrastPC)},
    {"long",   "optoDurMS", 1, offsetof(BlockStatus, optoDurMS)},
    {"long",   "optoDelayMS", 1, offsetof(BlockStatus, optoDelayMS)},
    {"float",  "minPowerMW", 1, offsetof(BlockStatus, minPowerMW)},
    {"float",  "maxPowerMW", 1, offsetof(BlockStatus, maxPowerMW)},
    {"long",   "quenchDurMS", 1, offsetof(BlockStatus, quenchDurMS)},
    {"long",   "quenchDelayMS", 1, offsetof(BlockStatus, quenchDelayMS)},
    {"float",  "quenchPowerMW", 1, offsetof(BlockStatus, quenchPowerMW)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"long",   "stimulusType", 1, offsetof(TrialDesc, stimulusType)},
    {"float",  "stimulusValue", 1, offsetof(TrialDesc, stimulusValue)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",   "contrastPC", 1, offsetof(TrialDesc, contrastPC)},
    {"float",  "optiPowerMW", 1, offsetof(TrialDesc, optiPowerMW)},
    {"float",  "quenchPowerMW", 1, offsetof(TrialDesc, quenchPowerMW)},
    {"long",   "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",   "optiDurMS", 1, offsetof(TrialDesc, optiDurMS)},
    {"long",   "quenchDurMS", 1, offsetof(TrialDesc, quenchDurMS)},
    {"long",   "optiDelayMS", 1, offsetof(TrialDesc, optiDelayMS)},
    {"long",   "quenchDelayMS", 1, offsetof(TrialDesc, quenchDelayMS)},
    {nil}};

EventDataDef questResultsDef[] = {
    {"boolean",    "valid", 1, offsetof(QuestResults, valid)},
    {"long",       "trials", 1, offsetof(QuestResults, trials)},
    {"float",      "threshold", 1, offsetof(QuestResults, threshold)},
    {"float",      "confidenceInterval", 1, offsetof(QuestResults, confidenceInterval)},
    {nil}};

EventDataDef timestampDef[] = {
    {"short",   "channel", 1, offsetof(TimestampData, channel)},
    {"long",    "time", 1, offsetof(TimestampData, time)},
    {nil}};

EventDefinition STCEvents[] = {
// recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"syntheticData",      sizeof(long),           {"long"}},
    {"gabor",              sizeof(Gabor),          {"struct", "gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"eccentricityDeg",    sizeof(float),          {"float"}},
    {"polarAngleDeg",      sizeof(float),          {"float"}},
    {"blockLimit",         sizeof(long),           {"long"}},
    {"intertrialMS",       sizeof(long),           {"long"}},
    {"intertrialJitterPC", sizeof(long),           {"long"}},
    {"acquireMS",          sizeof(long),           {"long"}},
    // timing parameters
    {"stimDurMS",          sizeof(long),           {"long"}},
    {"preStimMinMS",       sizeof(long),           {"long"}},
    {"preStimMaxMS",       sizeof(long),           {"long"}},
    {"tooFastTimeMS",      sizeof(long),           {"long"}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
// declared at start of each STCTrial
    {"trial",              sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
// marking the course of each STCTrial
    {"contrastPC",          sizeof(float),  {"float"}},
    {"startPrestim",        0,              {"no data"}},
    {"stimulusOffTime",     0,              {"no data"}},
    {"stimulusOnTime",      0,              {"no data"}},
    {"tooFast",             0,              {"no data"}},
    {"waitResponse",        0,              {"no data"}},
    {"reactTimeMS",         sizeof(long),   {"long"}},
    {"totalRunTimeS",       sizeof(float),  {"float"}},
    {"minRunTimeS",         sizeof(float),  {"float"}},
    {"questResults",        sizeof(QuestResults),    {"struct", "questResults", 1, 0, sizeof(QuestResults), questResultsDef}},
    {"taskMode",            sizeof(long),   {"long"}},
    {"reset",               sizeof(long),   {"long"}},
};

BlockStatus             blockStatus = {};
BOOL                    resetFlag;
Staircase               *task = nil;

@interface Staircase()

@property long lastSubjectNumber;
@property (retain) NSArray *observerKeyArray;

@end

@implementation Staircase

- (void)activate;
{ 
    long longValue;
    
    [super activate];

    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

    // Declare our data events

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:STCEvents count:(sizeof(STCEvents) / sizeof(EventDefinition))];

    // Erase the stimulus display

    self.stimuli = [[STCStimuli alloc] init];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"STCControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Staircase: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    behaviorController = [[STCBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[STCSummaryController alloc] initWithTask:self];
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
    [STCUtilities updateBlockStatus];
    [STCUtilities postFileEvents];
    [[NSRunningApplication currentApplication] activateWithOptions:NSApplicationActivateAllWindows];   // in front Matlab
}

- (void)checkSubjectNumber;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    long subjectNumber = [defaults integerForKey:kLLSubjectNumberKey];
    if (self.lastSubjectNumber != subjectNumber) {           // called twice for each change if we don't stop it.
        [defaults setFloat:0.0 forKey:kSTCMinRunTimeS];
        [defaults setFloat:0.0 forKey:kSTCTotalRunTimeS];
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
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions ];
    [self.matlabController deactivate];

    // Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window close];
    [self.controlPanel.window saveFrameUsingName:@"STCControlPanel"];

    // Remove our settings from NSUserDefaults

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    QuestClose(self.q);
    free(self.q);

    [self.dataDoc removeObserver:self.stateSystem];
}

- (IBAction)doGaborSettings:(id)sender;
{
    [self.stimuli doGaborSettings];
}

- (IBAction)doValidateMethod:(id)sender;
{
    NSLog(@"doValidateMethod:");
}

- (IBAction)doReset:(id)sender;
{
    [STCUtilities requestReset];
}

// Changing settings requires that all plugin bindings be release, including those for visual stimuli.  For that
// reason, we must destroy and reinstantiate the stimuli.  Needless to say, this shouldn't be done while the task
// is running.

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.gabor unbindValues];
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[STCStimuli alloc] init];
    [STCUtilities requestReset];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"Staircase: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"STC"])) {
        _lastSubjectNumber = -1;
  }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    srand((unsigned int)time(nil));                 // initialize random number generator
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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"Staircase" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[STCStateSystem alloc] init];
    self.matlabController = [[STCMatlabController alloc] initWithMatFile:@"STCMatlab"
                                            subjectNumber:task.behaveMonitor.subjectNumber];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"STCControlPanel";
    [self.controlPanel.window setTitle:NSLocalizedString(@"Staircase", @"Staircase")];

    // Initialize QUEST
    self.q = (Quest *)malloc(sizeof(Quest));
    NSAssert(self.q != nil, @"Staircase: failed to allocate memory for QUEST object");
    [STCUtilities initializeQuest];         // everyone expects an open Quest, and we can't close unti we're open
    QuestOpen(self.q);                      // and we can't open until we're initialized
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
    if ([key isEqualTo:kSTCStimTypeKey]) {                      // switched the type of stimulus
        [STCUtilities updateBlockStatus];                       // update will detect change and force update & reset
    }
    else if ([key isEqualTo:kSTCVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSTCVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSTCMaxContrastPCKey] || [key isEqualTo:kSTCMinContrastPCKey]) {
        [STCUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kSTCPowersKey] || [key isEqualTo:kSTCMaxPowerMWKey] || [key isEqualTo:kSTCMinPowerMWKey]) {
        [STCUtilities updateBlockStatus];
    }
    else if ([key isEqualTo:kLLSubjectNumberKey]) {
        [self checkSubjectNumber];
    }
    else if ([key isEqualTo:@"kSTCContrastGuessKey"]) {
        if ([[NSUserDefaults standardUserDefaults] integerForKey:kSTCStimTypeKey] == kGaborType) {
            [STCUtilities reset];
        }
    }
    else if ([key isEqualTo:@"kSTCPowerGuessKey"]) {
        if ([[NSUserDefaults standardUserDefaults] integerForKey:kSTCStimTypeKey] == kOptoType) {
            [STCUtilities reset];
        }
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

// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kSTCTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [STCUtilities postFileEvents];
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
    NSTextField *fields[kAOPairChannels] = {maxPowerOptiText, maxPowerQuenchText};
    NSString *powerTypes[kAOPairChannels] = {@"Optical", @"Quench"};

    if (notification.object == stimulusDialog) {
        for (c = 0; c < kAOPairChannels; c++) {
            maxPower = [self.dataController maxMWForChannel:c];
            if (maxPower > 0) {
                aString = [[NSAttributedString alloc]
                       initWithString:[NSString stringWithFormat:@"%@ max. power %0.3f mW", powerTypes[c], maxPower]
                       attributes:@{NSForegroundColorAttributeName: [NSColor blackColor]}];
            }
            else {
                aString = [[NSAttributedString alloc]
                                    initWithString:NSLocalizedString(@"No calibration", @"No calibration")
                                    attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
            }
            fields[c].attributedStringValue = aString;
        }
    }
}

@end
