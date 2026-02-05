//
// IDPsych.m
// IDPsych
//
// Copyright 2006-2026. All rights reserved.
//

#include <dlfcn.h>

#import "IDP.h"
#import "IDPsych.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLPlotView.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
#import "IDPSummaryController.h"
#import "IDPBehaviorController.h"
#import "IDPUtilities.h"
#import "IDPStimuli.h"

#define keys @[kIDPBaseDurMSKey, kIDPStepDurMSKey, kIDPBaseCohPCKey, kIDPRevBeforeChangeStepKey,\
    kIDPFixateMSKey, kIDPCohTaskModeKey, kIDPJointStairsKey, kIDPMaxCohStepPCKey,\
    kIDPCurrLIncCohStepPCKey, kIDPCurrRIncCohStepPCKey, kIDPCurrLRIncCohStepPCKey, \
    kIDPCurrLDecCohStepPCKey, kIDPCurrRDecCohStepPCKey, kIDPCurrLRDecCohStepPCKey, kIDPFixedStartCohStepPCKey];

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef dotsStructDef[] = kLLRandomDotsEventDesc;

EventDataDef behaviorSettingDef[] = {
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"long",    "rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"short",   "taskMode", 1, offsetof(TrialDesc, taskMode)},
    {"short",   "stairType", 1, offsetof(TrialDesc, stairType)},
    {"short",   "stepDir", 1, offsetof(TrialDesc, stepDir)},
    {"float",   "threshStepsPC", 1, offsetof(TrialDesc, threshStepsPC)},
    {"long",    "changeLoc", 1, offsetof(TrialDesc, changeLoc)},
    {"long",    "baseDurMS", 1, offsetof(TrialDesc, baseDurMS)},
    {"long",    "stepDurMS", 1, offsetof(TrialDesc, stepDurMS)},
    {"float",   "baseCohPC", 1, offsetof(TrialDesc, baseCohPC)},
    {"float",   "stepCohPC", 1, offsetof(TrialDesc, stepCohPC)},
    {nil}};

EventDefinition IDPEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"randomDots",      sizeof(RandomDots),     {"struct", "randomDots", 1, 0, sizeof(RandomDots), dotsStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting),
        behaviorSettingDef}},
    {"stairType",       sizeof(long),           {"long"}},
    {"taskMode",        sizeof(long),           {"long"}},
    {"reset",           sizeof(long),           {"long"}},

    // task parameters
    {"baseCohPC",       sizeof(long),           {"long"}},
    {"baseDurMS",       sizeof(long),           {"long"}},
    {"stepDurMS",       sizeof(long),           {"long"}},
    {"fixateMS",         sizeof(long),          {"long"}},

    // declared at start of each trial    
    {"trial",           sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",  sizeof(EyeWindowData),  {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData),
        eyeWindowStructDef}},

    // marking the course of each trial
    {"stimulusOnFrame", sizeof(long),       {"long"}},
    {"stimulusOffFrame",sizeof(long),       {"long"}},
    {"targetOn",        0,                  {"no data"}},
    {"saccade",         0,                  {"no data"}},
    {"reactTimeMS",     sizeof(long),       {"long"}},
    {"stimChosen",      sizeof(long),       {"long"}},
};

IDPsych *task = nil;

@interface IDPsych()
{
    LLSummaryController     *summaryController;
}

@property (strong) IBOutlet NSButton *fixedStartCohButton;
@property (strong) IBOutlet NSTextField *fixedStartCohText;
@property (strong) NSArray *observerKeyArray;

@end

@implementation IDPsych
{
    LLEyeXYController   *eyeXYController;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;

    [super activate];
    self.stimuli = [[IDPStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"IDPControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDPsych: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[IDPBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];
    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[IDPSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:IDPEvents count:(sizeof(IDPEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [IDPUtilities postFileEvents];
    longValue = 0;
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"IDPControlPanel"];
    [self.controlPanel.window close];
    [self.stimuli releaseStimuli];               // release the stimuli so they no longer have bindings
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it

    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.observerKeys = nil;
    self.controlPanel = nil;
}

- (IBAction)doChangeStartCoh:(id)sender;
{
    BOOL fixedStartCoh = self.fixedStartCohButton.intValue == YES;
    
    [task.defaults setBool:fixedStartCoh forKey:kIDPFixedStartCohKey];
    self.fixedStartCohText.enabled = fixedStartCoh;
    float fixedStartCohStepPC = [task.defaults floatForKey:kIDPFixedStartCohStepPCKey];
    for (LLStaircase *theStaircase in task.staircases.allValues) {
        theStaircase.doFixedStartValue = fixedStartCoh;
        theStaircase.fixedStartStep = fixedStartCohStepPC;
    }
    [IDPUtilities requestReset];
}

- (IBAction)doDotsSettings:(id)sender;
{
    [self.stimuli.dots[kDotsLeft] runSettingsDialog];
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli.fixSpot runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    [IDPUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[IDPStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IDPsych: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [IDPUtilities postFileEvents];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"IDP"])) {
        NSString *names[] = {@"LDec", @"RDec", @"LRDec", @"LInc", @"RInc", @"LRInc"};
        _staircases = [[NSMutableDictionary alloc] init];
        for (long s = 0; s < sizeof(names) / sizeof(NSString *); s++) {
            [_staircases setObject:[[LLStaircase alloc] initWithName:names[s]] forKey:names[s]];
        }
        _trialCounter = 0;
        NSMutableArray *rWindows = [[NSMutableArray alloc] init];
        for (LocType index = 0; index < kNumLocations; index++) {
            [rWindows addObject:[[LLEyeWindow alloc] init]];
        }
        _respWindows = [NSArray arrayWithArray:rWindows];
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
    self.usesGit = NO;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"IDPsych" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    [self doChangeStartCoh:self];                       // set up the radio buttons in stim dialog

    // Initialize other task objects
    self.stateSystem = [[IDPStateSystem alloc] init];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"IDPControlPanel";
    [self.controlPanel.window setFrameUsingName:@"IDPControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"IDPsych", @"IDPsych")];
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                       context:(void *)context;
{
    NSString *key;
    long longValue;
    float floatValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kIDPFixateMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDPBaseDurMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"baseDurMS" withData:&longValue];
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPBaseCohPCKey]) {
        floatValue = [task.defaults floatForKey:key];
        [self.dataDoc putEvent:@"baseCohPC" withData:&floatValue];
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPStepDurMSKey]) {
        longValue = [task.defaults integerForKey:key];
        [self.dataDoc putEvent:@"stepDurMS" withData:&longValue];
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPCohTaskModeKey]) {
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPRevBeforeChangeStepKey]) {
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPMaxCohStepPCKey]) {
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPFixedStartCohStepPCKey]) {
        [self doChangeStartCoh:self];
    }
    else if ([key isEqualTo:kIDPJointStairsKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDPJointStairsKey];
        [task.dataDoc putEvent:@"stairType" withData:&longValue];
        [IDPUtilities requestReset];
    }
    else if ([key isEqualTo:kIDPCurrLDecCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"LDec"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrLDecCohStepPCKey];
    }
    else if ([key isEqualTo:kIDPCurrRDecCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"RDec"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrRDecCohStepPCKey];
    }
    else if ([key isEqualTo:kIDPCurrLRDecCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"LRDec"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrLRDecCohStepPCKey];
    }
    else if ([key isEqualTo:kIDPCurrLIncCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"LInc"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrLIncCohStepPCKey];
    }
    else if ([key isEqualTo:kIDPCurrRIncCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"RInc"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrRIncCohStepPCKey];
    }
    else if ([key isEqualTo:kIDPCurrLRIncCohStepPCKey]) {
        LLStaircase *theStaircase = [task.staircases objectForKey:@"LRInc"];
        theStaircase.step = [task.defaults floatForKey:kIDPCurrLRIncCohStepPCKey];
   }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 2560;                                // 0 signifies don't care: video is left unchanged
    displayMode.heightPix = 1440;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 60;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDPTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [IDPUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

@end
