//
// PlaidRFMap.m
// PlaidRFMap
//
// Copyright 2006-2025. All rights reserved.
//

#import "PlaidRFMap.h"
#import "PRFSummaryController.h"
#import "PRFSpikeController.h"
#import "PRFStimuli.h"
#import "PRFStateSystem.h"
#import "PRFUtilities.h"

#define keys @[kPRFContrastsKey, kPRFContrastFactorKey, kPRFStimDurationMSKey, kPRFPoststimMSKey, kPRFBlockLimitKey,\
kPRFStimRepsPerBlockKey, kPRFPrestimMSKey, kPRFDoLeaderKey]

EventDataDef blockStatusDef[] = {
    {"long",    "contrasts", 1, offsetof(BlockStatus, contrasts)},
    {"float",   "maxContrast", 1, offsetof(BlockStatus, maxContrast)},
    {"float",   "contrastFraction", 1, offsetof(BlockStatus, contrastFraction)},
    {"float",   "contrastValues", kMaxContrasts, offsetof(BlockStatus, contrastValues)},
    {"long",    "contrastsDone", kMaxContrasts & kMaxContrasts, offsetof(BlockStatus, contrastsDone)},
    {"long",    "stimRemainingThisBlock", 1, offsetof(BlockStatus, stimRemainingThisBlock)},
    {"long",    "leaderStimRemaining", 1, offsetof(BlockStatus, leaderStimRemaining)},
    {"long",    "nextStimIndex", 1, offsetof(BlockStatus, nextStimIndex)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",    "stimType", 1, offsetof(TrialDesc, stimType)},
    {"long",    "stimIndex", 1, offsetof(TrialDesc, stimIndex)},
    {"long",    "contrast0Index", 1, offsetof(TrialDesc, contrast0Index)},
    {"long",    "contrast1Index", 1, offsetof(TrialDesc, contrast1Index)},
    {"float",   "contrast0Value", 1, offsetof(TrialDesc, contrast0Value)},
    {"float",   "contrast1Value", 1, offsetof(TrialDesc, contrast1Value)},
    {"long",    "stimulusMS", 1, offsetof(TrialDesc, stimulusMS)},
    {"long",    "poststimMS", 1, offsetof(TrialDesc, poststimMS)},
    {nil}};

EventDataDef plaidStructDef[] = kLLPlaidEventDesc;

EventDefinition PRFEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"plaid",           sizeof(Plaid),          {"struct", "plaid", 1, 0, sizeof(Plaid), plaidStructDef}},

    // timing parameters
    {"stimDurationMS",  sizeof(long),           {"long"}},
    {"poststimMS",      sizeof(long),           {"long"}},
    {"prestimMS",       sizeof(long),           {"long"}},
    {"blockStatus",     sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},

    // marking the course of each trial
    {"preStimulus",     0,                       {"no data"}},
    {"stimulusOffTime", 0,                      {"no data"}},
    {"stimulusOnTime",  0,                      {"no data"}},
    {"postStimulus",    0,                      {"no data"}},

    {"taskMode",        sizeof(long),           {"long"}},
    {"reset",           sizeof(long),           {"long"}},
};

LLTaskPlugIn        *task = nil;

@implementation PlaidRFMap

+ (NSInteger)version;
{
    return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{
    long lValue;

    [super activate];

    _stimuli = [[PRFStimuli alloc] init];
    [self.stimuli erase];
    
    // Make sure that the task status is in the right state
    
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"PRFControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"PlaidRFMap: %@",
                                                                    self.settingsController.settingsFileName];

    spikeController = [[PRFSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    summaryController = [[PRFSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:PRFEvents count:(sizeof(PRFEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

// Set up the data collector to handle our data types
        // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
        self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
                selector:@selector(dataCollect:) userInfo:nil repeats:YES];
        [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [PRFUtilities readBlockParameters];
    [PRFUtilities postFileEvents];
    lValue = 0;
    [PRFUtilities postFileEvents];
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
    [self postSpikeData:[self.dataController dataOfType:@"spike0"] channel:0];
}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
     
    [NSApp.mainMenu removeItem:settingsMenuItem];
    [NSApp.mainMenu removeItem:actionsMenuItem];

// Release all the display windows

    [spikeController close];
    spikeController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"PRFControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
    _stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.observerKeys = nil;
    self.controlPanel = nil;
}

- (void)dispatchSetResetButtonEnabled:(BOOL)state;
{
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.controlPanel setResetButtonEnabled:state];
    });
}

- (IBAction)doPlaidSettings:(id)sender;
{
    [self.stimuli doPlaidSettings];
}

- (IBAction)doReset:(id)sender;
{
    [PRFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[PRFStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"PlaidRFMap: %@",
                                                                    (self.settingsController).settingsFileName];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"PRF"])) {
   }
    return self;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    NSArray *theArray;

    task = self;

    self.observerKeys = [[LLObserverKeys alloc] init];
    _observerKeyArray = keys;

    self.settingsController = [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"PRF"];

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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"PlaidRFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[PRFStateSystem alloc] init];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"PRFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"PRFControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"PlaidRFMap", @"PlaidRFMap")];

    // initilize arg for randUnitInterval()

    srand((unsigned int)time(nil));
}

- (long)mode;
{
    return self.taskStatus.mode;
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;
    BlockStatus status;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kPRFContrastsKey] || [key isEqualTo:kPRFContrastFactorKey]) {
        [PRFUtilities readBlockParameters];
        [self.stimuli updateStimList];
        status = self.blockStatus;
        [self.dataDoc putEvent:@"blockStatus" withData:&status];
        [PRFUtilities requestReset];
    }
    if ([key isEqualTo:kPRFStimDurationMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFStimDurationMSKey];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        [PRFUtilities requestReset];
    }
    else if ([key isEqualTo:kPRFPoststimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPoststimMSKey];
        [self.dataDoc putEvent:@"poststimMS" withData:&longValue];
        [PRFUtilities requestReset];
    }
    else if ([key isEqualTo:kPRFPrestimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kPRFPrestimMSKey];
        [self.dataDoc putEvent:@"prestimMS" withData:&longValue];
        [PRFUtilities requestReset];
    }
    else if ([key isEqualTo:kPRFDoLeaderKey]) {
        [PRFUtilities setLeaderStimRemaining];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1280; //1024;
    displayMode.heightPix = 720; //768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 100;
    return displayMode;
}

- (void)setMode:(long)newMode;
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kPRFTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [PRFUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self dispatchSetResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self dispatchSetResetButtonEnabled:YES];
        }
    }
}

@end
