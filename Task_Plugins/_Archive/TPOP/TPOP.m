//
//  TPOP.m
//  TPOP
//
//  Copyright 2006-2020 All rights reserved.
//

#import "TP.h"
#import "TPOP.h"
#import "TPArrayKeys.h"
#import "TPSummaryController.h"
#import "TPBehaviorController.h"
#import "TPXTController.h"
#import "TPUtilities.h"

#define keys @[kTPBlockLimitKey, kTPRespLimitMSKey, kTPStimDurMSKey,kTPVisualArrayKey, kTPContrastsKey,\
    kTPMinContrastPCKey, kTPMaxContrastPCKey, kTPContrastScaleKey, kTP1PArrayKey, kTPPowersKey, kTPMinPowerMWKey,\
    kTPMaxPowerMWKey, kTPPowerScaleKey, kTPPulsePowerMWKey, kTPSubjectNumberKey, kTPPrimaryStimulusKey,\
    kTPProbeStimulusKey, @"KNAO0Calibration", @"KNAO1Calibration"]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "primaryStimType", 1, offsetof(BlockStatus, primaryStimType)},
    {"long",    "probeStimType", 1, offsetof(BlockStatus, probeStimType)},
    {"long",    "numStim", 1, offsetof(BlockStatus, numStim)},
    {"float",    "stimValues", kMaxStimuli, offsetof(BlockStatus, stimValues)},
    {"long",    "numRepsEachStim", kMaxStimuli, offsetof(BlockStatus, numRepsEachStim)},
    {"long",    "repsRemainingEachStim",  2 * kMaxStimuli, offsetof(BlockStatus, repsRemainingEachStim)},
    {"long",   "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",    "primaryStimType", 1, offsetof(TrialDesc, primaryStimType)},
    {"long",    "primaryStimIndex", 1, offsetof(TrialDesc, primaryStimIndex)},
    {"float",    "primaryStimValue", 1, offsetof(TrialDesc, primaryStimValue)},
    {"boolean","probeTrial", 1, offsetof(TrialDesc, probeTrial)},
    {"long",    "probeStimType", 1, offsetof(TrialDesc, probeStimType)},
    {"float",    "probeStimValue", 1, offsetof(TrialDesc, probeStimValue)},
    {"long",    "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurMS", 1, offsetof(StimSetting, stimDurMS)},
    {"long",    "stimOnTimeMS", 1, offsetof(StimSetting, stimOnTimeMS)},
    {"float",    "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",    "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",    "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},

    {"float",    "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"long",    "contrasts", 1, offsetof(StimSetting, contrasts)},
    {"long",    "contrastScale", 1, offsetof(StimSetting, contrastScale)},
    {"float",    "maxContrastPC", 1, offsetof(StimSetting, maxContrastPC)},
    {"float",    "minContrastPC", 1, offsetof(StimSetting, minContrastPC)},
    {nil}};

DataAssignment VBLDataAssignment =   {"VBLData",    "Synthetic", 1, 1};
    
EventDefinition TPEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
    {"subjectNumber",      sizeof(long),            {"long"}},
    {"syntheticData",      sizeof(long),            {"long"}},
    {"gabor",                sizeof(Gabor),            {"struct", "gabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"stimSetting",        sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"eccentricityDeg",    sizeof(float),            {"float"}},
    {"polarAngleDeg",        sizeof(float),            {"float"}},
    {"blockLimit",         sizeof(long),            {"long"}},
    {"intertrialMS",       sizeof(long),            {"long"}},
    {"intertrialJitterPC", sizeof(long),            {"long"}},
    {"acquireMS",          sizeof(long),            {"long"}},
    {"responseLimitMS",    sizeof(long),            {"long"}},
    {"tooFastMS",          sizeof(long),            {"long"}},
    // timing parameters
    {"stimDurMS",          sizeof(long),            {"long"}},
    {"preStimMinMS",        sizeof(long),            {"long"}},
    {"preStimMaxMS",        sizeof(long),            {"long"}},
    {"tooFastTimeMS",        sizeof(long),            {"long"}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
// declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
// marking the course of each trial

    {"primaryStimValue",   sizeof(float),            {"float"}},
    {"probeTrial",         sizeof(BOOL),           {"boolean"}},
    {"waitLeverDown",      0,                        {"no data"}},
    {"stimulusOffTime",    0,                        {"no data"}},
    {"stimulusOnTime",        0,                        {"no data"}},
    {"tooFast",            0,                        {"no data"}},
    {"waitResponse",       0,                        {"no data"}},
    {"reactTimeMS",        sizeof(long),            {"long"}},
    {"totalRunTimeS",      sizeof(float),            {"float"}},
    {"minRunTimeS",        sizeof(float),            {"float"}},
    {"rewardUL",           sizeof(float),            {"float"}},
    {"taskMode",             sizeof(long),            {"long"}},
    {"reset",                 sizeof(long),            {"long"}}, 
};

BlockStatus             blockStatus = {};
short                   keyCode = -1;
id                      nidaqTask;
BOOL                    resetFlag;
LLTaskPlugIn            *task = nil;
LLScheduleController    *scheduler = nil;
TPStimuli               *stimuli = nil;
double                  stimulusOnTimeS;
long                    trialCounter;
float                   trialRewardUL = 0;

@implementation TPOP

+ (NSInteger)version;
{
    return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    if (self.active) {
        return;
    }

    // Load the active settings for this plugin into StandardUserDefaults.  After that, register defaults,
    // to cover any settings that have never been set

    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];

    // Insert Actions and Settings menus into menu bar

    [NSApp.mainMenu insertItem:actionsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    [NSApp.mainMenu insertItem:settingsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];

    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:TPEvents count:(sizeof(TPEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values
    
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

    // Erase the stimulus display

    stimuli = [[TPStimuli alloc] init];
    
    // Create on-line display windows

    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"TPOP: %@", self.settingsController.settingsFileName];

    behaviorController = [[TPBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[TPSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
    xtController = [[TPXTController alloc] init];
    [self.dataDoc addObserver:xtController];

    // Set up the data collector to handle our data types

    [self.dataController assignTimestampData:VBLDataAssignment];
    [self.dataController assignDigitalInputDevice:@"Synthetic"];
    [self.dataController assignDigitalOutputDevice:@"Synthetic"];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [matlabController activate:self];
    [self validateMenus];
    [TPUtilities updateBlockStatus];
    [TPUtilities postFileEvents];
    [[NSRunningApplication currentApplication] activateWithOptions:
        (NSApplicationActivateAllWindows | NSApplicationActivateIgnoringOtherApps)];   // get in front of Matlab

    self.active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
    if (actionsMenuItem == nil) {
        actionsMenuItem = [[NSMenuItem alloc] init]; 
        [actionsMenu setTitle:NSLocalizedString(@"Actions", @"Actions")];
        actionsMenuItem.submenu = actionsMenu;
        [actionsMenuItem setEnabled:YES];
    }
    if (settingsMenuItem == nil) {
        settingsMenuItem = [[NSMenuItem alloc] init]; 
        [settingsMenu setTitle:NSLocalizedString(@"Settings", @"Settings")];
        settingsMenuItem.submenu = settingsMenu;
        [settingsMenuItem setEnabled:YES];
    }
}

- (void)dataCollect:(NSTimer *)timer;
{
    unsigned short digitalInputBits;
    NSData *data;
    
    if ((data = [self.dataController dataOfType:@"VBLData"]) != nil) {
        [self.dataDoc putEvent:@"VBLData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    digitalInputBits = self.dataController.digitalInputBits;
    self.leverDown = (digitalInputBits & kLeverBit) > 0;
}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];

    [matlabController deactivate];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc removeObserver:xtController];
    [self.dataDoc clearEventDefinitions];
    
    // Remove Actions and Settings menus from menu bar
     
    [NSApp.mainMenu removeItem:settingsMenuItem];
    [NSApp.mainMenu removeItem:actionsMenuItem];

    // Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [xtController close];
    xtController = nil;
    [self.controlPanel.window close];

    // Remove our settings from NSUserDefaults

    [stimuli unbindGabor];
    stimuli = nil;
    [self.settingsController extractSettings];
    self.active = NO;
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"TPControlPanel"];
    self.controlPanel = nil;
    self.observerKeys = nil;
}

- (void)doControls:(NSNotification *)notification;
{
    if ([notification.name isEqualToString:LLTaskModeButtonKey]) {
        [self doRunStop:self];
    }
    else if ([notification.name isEqualToString:LLJuiceButtonKey]) {
        [self doJuice:self];
    }
    if ([notification.name isEqualToString:LLResetButtonKey]) {
        [self doReset:self];
    }
}

- (IBAction)doGaborSettings:(id)sender;
{
    [stimuli doGaborSettings];
}

- (IBAction)doJuice:(id)sender;
{
    float juiceUL;
    IMP imp;
    SEL selector = NSSelectorFromString(@"juiceUL");

    if ([sender respondsToSelector:selector]) {                     // was this initiated by endTrial?
        imp = [sender methodForSelector:selector];
        NSNumber *(*func)(id, SEL) = (void *)imp;
        juiceUL = [func(sender, selector) floatValue];
        //        juiceUL = [[sender performSelector:selector] floatValue];   //   ask endTrial for reward size
    }
    else {                                                          // otherwise it's keyboard or mouse driven
        juiceUL = [[NSUserDefaults standardUserDefaults] floatForKey:kTPRewardULKey];  //  Need to read reward size
    }
    [self.rewardPump doMicroliters:juiceUL];
    trialRewardUL += juiceUL;
    [task playSoundNamed:@"correct" ifDefaultsKey:kTPDoSoundsKey];
}

- (void)doPreferences;
{
    [preferencesDialog makeKeyAndOrderFront:self];
}

- (IBAction)doReset:(id)sender;
{
    [TPUtilities requestReset];
}

// Changing settings requires that all plugin bindings be release, including those for visual stimuli.  For that
// reason, we must destroy and reinstantiate the stimuli.  Needless to say, this shouldn't be done while the task
// is running.

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.gabor unbindValues];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    [self.stimuli.gabor bindValuesToKeysWithPrefix:@"TP"];
    self.controlPanel.window.title = [NSString stringWithFormat:@"TPOP: %@", (self.settingsController).settingsFileName];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    long keyHit;
    
    if (theEvent.type == NSEventTypeKeyDown) {
        keyHit = theEvent.keyCode;
        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
            keyCode = keyHit;
            return YES;
        }
    }
    return NO;
}

- (BOOL)handlesEvents;
{
    return NO;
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
    
    self.usesGit = YES;

    [NSValueTransformer  setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    self.settingsController =
        [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"TP"];
//    stimuli = [[TPStimuli alloc] init];

    // Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"TPOP" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

// Initialize other task objects

    scheduler = [[LLScheduleController alloc] init];
    self.stateSystem = [[TPStateSystem alloc] init];
    matlabController = [[TPMatlabController alloc] initWithMatFile:@"TPMatlab"
            subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kTPSubjectNumberKey]];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"TPControlPanel";
    [self.controlPanel.window setFrameUsingName:@"TPControlPanel"];
    self.controlPanel.window.title = [NSString stringWithFormat:@"TPOP: %@",
                                                (self.settingsController).settingsFileName];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                               object:self.controlPanel];
}

- (long)mode;
{
    return self.taskStatus.mode;
}

- (NSString *)name;
{
    return @"TPOP";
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
    long longValue, channel;
    float maxAvailablePower;
    static long lastSubjectNumber = -1;

    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kTPRespLimitMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPRespLimitMSKey];
        [self.dataDoc putEvent:@"responseLimitMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTPStimDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPStimDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTPContrastsKey] || [key isEqualTo:kTPMaxContrastPCKey] ||
             [key isEqualTo:kTPMinContrastPCKey] || [key isEqualTo:kTPContrastScaleKey]) {
        [self updateArrayUsingKeys:[[TPArrayKeys alloc] initWithType:kVisual]];
    }
    else if ([key isEqualTo:kTPPowersKey] || [key isEqualTo:kTPMaxPowerMWKey] ||
             [key isEqualTo:kTPMinPowerMWKey] || [key isEqualTo:kTPPowerScaleKey]) {
        [self updateArrayUsingKeys:[[TPArrayKeys alloc] initWithType:kOnePhoton]];
    }
    else if ([key isEqualTo:kTPVisualArrayKey] || [key isEqualTo:kTP1PArrayKey]) {
        [TPUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kTPSubjectNumberKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTPSubjectNumberKey];
        if (lastSubjectNumber != longValue) {           // called twice for each change if we don't stop it.
            lastSubjectNumber = longValue;
            [task.self.dataDoc putEvent:@"subjectNumber" withData:&longValue];
        }
    }
    else if ([key isEqualTo:kTPPrimaryStimulusKey] || [key isEqualTo:kTPProbeStimulusKey]) {
        [self validateMenus];
        [TPUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:@"KNAO0Calibration"] || [key isEqualTo:@"KNAO1Calibration"]) {
        channel = ([key isEqualTo:@"KNAO0Calibration"]) ? 0 : 1;
        NSLog(@"%@", [NSString stringWithFormat:@"Calibration file changed for %@", key]);
        maxAvailablePower = [self.nidaq maximumMWForChannel:channel];
        if ([self clipPower:maxAvailablePower forChannel:channel]) {
            [LLSystemUtil runAlertPanelWithMessageText:@"TPOP" informativeText:
                        @"Calibration file required an adjustment to maximum power"];
        }
    }
}

- (BOOL)clipPower:(float)maxPower forChannel:(long)channel;
{
    long index;
    BOOL didClip = NO;
    NSArray *theArray;
    NSArray *channel0Keys = @[@"TPMaxPowerMW", @"TPMinPowerMW", @"TP1PulsePowerMW"];
    NSArray *channel1Keys = @[@"TP2PulsePowerMW"];

    theArray = (channel == 0) ? channel0Keys : channel1Keys;
    for (index = 0; index < theArray.count; index++) {
        if ([[NSUserDefaults standardUserDefaults] floatForKey:theArray[index]] > maxPower) {
            [[NSUserDefaults standardUserDefaults] setFloat:maxPower forKey:theArray[index]];
            didClip = YES;
        }
    }
    return didClip;
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1920;
    displayMode.heightPix = 1080;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 60;
    return displayMode;
}

- (void)setMode:(long)newMode;
{
    self.taskStatus.mode = newMode;
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kTPTaskStatusKey];
    self.controlPanel.taskMode = self.taskStatus.mode;
    [self.dataDoc putEvent:@"taskMode" withData:&newMode];
    switch (self.taskStatus.mode) {
        case kTaskRunning:
            runStopMenuItem.title = NSLocalizedString(@"Stop", @"Stop");
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskStopping:
            runStopMenuItem.title = NSLocalizedString(@"Stop Now", @"Stop Now");
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskIdle:
            runStopMenuItem.title = NSLocalizedString(@"Run", @"Run");
            runStopMenuItem.keyEquivalent = @"r";
            break;
        default:
            break;
    }
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kTPTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [TPUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

- (TPStimuli *)stimuli;
{
    return stimuli;
}

// The change table (array) contains information about what changes will be tested and
// how often each change will be tested in each block

- (void)updateArrayUsingKeys:(TPArrayKeys *)theKeys;
{
    long index, count, oldCount, scale;
    float minValue, maxValue, logMinContrast, logMaxContrast;
    float newValue;
    NSMutableArray *array;
    NSMutableDictionary *changeEntry;

    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:
                            [NSString stringWithFormat:@"values.%@", theKeys.arrayKey]];
    array = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:theKeys.arrayKey]];
    oldCount = array.count;
    count = [[NSUserDefaults standardUserDefaults] integerForKey:theKeys.countKey];
    minValue = [[NSUserDefaults standardUserDefaults] floatForKey:theKeys.minKey];
    maxValue = [[NSUserDefaults standardUserDefaults] floatForKey:theKeys.maxKey];
    scale = (theKeys.scaleKey == nil) ? kLinear : [[NSUserDefaults standardUserDefaults] integerForKey:theKeys.scaleKey];
    if (oldCount > count) {                         // fewer than before, truncate the table
        [array removeObjectsInRange:NSMakeRange(count, oldCount - count)];
    }
    else if (count > oldCount) {                    // more than before, pad the table
        if ([theKeys.arrayKey isEqualToString:kTPVisualArrayKey]) {
            changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                           @10.0f, kTPArrayValueKey,
                           @1L, kTPArrayRepsKey,
                           nil];
        }
        else {
            changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                           @10.0f, kTPArrayValueKey,
                           @1L, kTPArrayRepsKey,
                           nil];
        }
        for (index = oldCount; index < count; index++) {
            [array addObject:changeEntry];
        }
    }
    for (index = newValue = 0; index < count; index++) {
        if (count <= 1) {
            newValue = minValue;
        }
        else {
            if (scale == kLinear) {
                newValue = minValue + index * (maxValue - minValue) / (count - 1);
            }
            else if (scale == kLogarithmic) {
                logMinContrast = log(minValue);
                logMaxContrast = log(maxValue);
                newValue = exp(logMinContrast + index * (logMaxContrast - logMinContrast) / (count - 1));
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:array[index]];
        changeEntry[@"value"] = @(newValue);
        array[index] = changeEntry;
    }

    [[NSUserDefaults standardUserDefaults] setObject:array forKey:theKeys.arrayKey];
    [TPUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                                forKeyPath:[NSString stringWithFormat:@"values.%@", theKeys.arrayKey]
                                options:NSKeyValueObservingOptionNew context:nil];
}

// Make sure that one-photon is not selected for both primary and probe.  The indices from the pop-up menus
// need to be offset because they are different lengths.

- (void)validateMenus;
{
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                forKeyPath:[NSString stringWithFormat:@"values.%@", kTPPrimaryStimulusKey]];
    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                forKeyPath:[NSString stringWithFormat:@"values.%@", kTPProbeStimulusKey]];
    if ([[NSUserDefaults standardUserDefaults] integerForKey:kTPPrimaryStimulusKey] == kOnePhoton - kVisual) {
        if ([[NSUserDefaults standardUserDefaults] integerForKey:kTPProbeStimulusKey] == kOnePhoton - kVisual) {
            [[NSUserDefaults standardUserDefaults] setInteger:kNoProbe forKey:kTPProbeStimulusKey]; // Force to kNoProbe
        }
        probeMenuItem.enabled = NO;
    }
    else {
        probeMenuItem.enabled = YES;
    }
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                            forKeyPath:[NSString stringWithFormat:@"values.%@", kTPPrimaryStimulusKey]
                            options:NSKeyValueObservingOptionNew context:nil];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                            forKeyPath:[NSString stringWithFormat:@"values.%@", kTPProbeStimulusKey]
                            options:NSKeyValueObservingOptionNew context:nil];
}

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long c;
    float maxPower;
    NSAttributedString *aString;
    NSTextField *fields[kAOChannels] = {maxPower1PText, maxPower2PText};

    if (notification.object == stimulusDialog) {
        for (c = 0; c < kAOChannels; c++) {
            maxPower = [task.nidaq maximumMWForChannel:c];
            if (maxPower > 0) {
                aString = [[NSAttributedString alloc]
                           initWithString:[NSString stringWithFormat:@"%ldP max %0.2f mW", c + 1, maxPower]
                           attributes:@{NSForegroundColorAttributeName: [NSColor blackColor]}];
            }
            else {
                aString = [[NSAttributedString alloc]
                           initWithString:[NSString stringWithFormat: @"No calibration for %ldP", c + 1]
                           attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
            }
            fields[c].attributedStringValue = aString;
//            [aString release];
        }
    }
}

@end
