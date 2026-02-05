//
//  OptiPulse2.m
//  OptiPulse2
//
//  Copyright 2018-2020. All rights reserved.
//

#import "OPASummaryController.h"
#import "OPABehaviorController.h"
#import "OPAUtilities.h"

#define keys    @[kOPABlockLimitKey, kOPAVisualStimTypeKey, kOPARespLimitMSKey, kOPAStimDurMSKey,\
    kOPAGaborArrayKey, kOPAContrastsKey, kOPAMinContrastPCKey, kOPAMaxContrastPCKey, kOPAContrastScaleKey, kOPALEDArrayKey,\
    kOPAPowersKey, kOPAMinPowerMWKey, kOPAMaxPowerMWKey, kOPAPowerScaleKey, kOPAPulsePowerMWKey, kOPAPulseDurMSKey,\
    kOPANumDelaysKey, kOPADelay0MSKey, kOPADelay1MSKey, kOPASubjectNumberKey, kOPAMaxPreStimMSKey,\
    kOPABlockLimitKey, kKNAO0CalibrationKey, kKNAO1CalibrationKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "delaysMS", kMaxDelays, offsetof(BlockStatus, delaysMS)},
    {"long",    "numDelays", 1, offsetof(BlockStatus, numDelays)},
    {"long",    "visualStimType", 1, offsetof(BlockStatus, visualStimType)},
    {"long",    "numVisualStim", 1, offsetof(BlockStatus, numVisualStim)},
    {"float",   "stimValues", kMaxStim, offsetof(BlockStatus, stimValues)},
    {"long",    "numRepsEachValue", kMaxStim * kMaxDelays, offsetof(BlockStatus, numRepsEachValue)},
    {"long",    "repsRemainingEachValue",  kMaxStim * kMaxDelays, offsetof(BlockStatus, repsRemainingEachValue)},
    {"long",    "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",       "visualStimType", 1, offsetof(TrialDesc, visualStimType)},
    {"long",       "visualStimIndex", 1, offsetof(TrialDesc, visualStimIndex)},
    {"float",      "visualStimValue", 1, offsetof(TrialDesc, visualStimValue)},
    {"long",       "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",       "visualRampDurMS", 1, offsetof(TrialDesc, visualRampDurMS)},
    {"long",       "gaborStartFrame", 1, offsetof(TrialDesc, gaborStartFrame)},
    {"long",       "gaborRampEndFrame", 1, offsetof(TrialDesc, gaborRampEndFrame)},
    {"long",       "gaborEndFrame", 1, offsetof(TrialDesc, gaborEndFrame)},
    {"long",       "stimEndFrame", 1, offsetof(TrialDesc, stimEndFrame)},
    {"long",       "delayIndex", 1, offsetof(TrialDesc, delayIndex)},
    {"long",       "delayMS", 1, offsetof(TrialDesc, delayMS)},
    {"long",       "pulseDurMS", 1, offsetof(TrialDesc, pulseDurMS)},
    {"long",       "delayLEDFromTriggerMS", 1, offsetof(TrialDesc, delayLEDFromTriggerMS)},
    {"long",       "delayOptoFromTriggerMS", 1, offsetof(TrialDesc, delayOptoFromTriggerMS)},
    {"float",      "powerMW", 1, offsetof(TrialDesc, powerMW)},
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
    {"float",      "powerMW", 1, offsetof(StimSetting, powerMW)},
    {"long",       "powers", 1, offsetof(StimSetting, powers)},
    {"long",       "powerScale", 1, offsetof(StimSetting, powerScale)},
    {"float",      "maxPowerMW", 1, offsetof(StimSetting, maxPowerMW)},
    {"float",      "minPowerMW", 1, offsetof(StimSetting, minPowerMW)},
    {nil}};

DataAssignment VBLDataAssignment =   {"VBLData",    "Synthetic", 1, 1};
    
EventDefinition OPAEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
    {"subjectNumber",      sizeof(long),           {"long"}},
    {"stimSetting",        sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"eccentricityDeg",    sizeof(float),          {"float"}},
    {"polarAngleDeg",      sizeof(float),          {"float"}},
    {"blockLimit",         sizeof(long),           {"long"}},
    {"intertrialMS",       sizeof(long),           {"long"}},
    {"intertrialJitterPC", sizeof(long),           {"long"}},
    {"acquireMS",          sizeof(long),           {"long"}},
    {"responseLimitMS",    sizeof(long),           {"long"}},
    {"tooFastMS",          sizeof(long),           {"long"}},
    // timing parameters
    {"stimDurMS",          sizeof(long),           {"long"}},
    {"preStimMinMS",       sizeof(long),           {"long"}},
    {"preStimMaxMS",       sizeof(long),           {"long"}},
    {"tooFastTimeMS",      sizeof(long),           {"long"}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    // declared at start of each trial
    {"trial",              sizeof(TrialDesc),      {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    // marking the course of each trial
    {"powerMW",            sizeof(float),          {"float"}},
    {"visualStimValue",    sizeof(float),          {"float"}},
    {"waitLeverDown",      0,                      {"no data"}},
    {"leverUp",            0,                      {"no data"}},      // "leverDown is a standard event"
    {"stimulusOnTime",     0,                      {"no data"}},
    {"stimulusRampDoneTime",    0,                 {"no data"}},
    {"stimulusOffTime",    0,                      {"no data"}},
    {"tooFast",            0,                      {"no data"}},
    {"waitResponse",       0,                      {"no data"}},
    {"rewardedLimitMS",    sizeof(long),           {"long"}},
    {"reactTimeMS",        sizeof(long),           {"long"}},
    {"falseHitRate",       sizeof(float),          {"float"}},
    {"totalRunTimeS",      sizeof(float),          {"float"}},
    {"minRunTimeS",        sizeof(float),          {"float"}},
    {"rewardUL",           sizeof(float),          {"float"}},
    // others
    {"taskMode",           sizeof(long),           {"long"}},
    {"reset",              sizeof(long),           {"long"}},
};

BlockStatus             blockStatus = {};
OptiPulse2               *task = nil;

short                   keyCode = -1;
id                      nidaqTask;
BOOL                    resetFlag;
LLScheduleController    *scheduler = nil;
double                  stimulusOnTimeS;
//long                    trialCounter;

@implementation OptiPulse2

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

// Load the self.active settings for this plugin into StandardUserDefaults.  After that, register defaults,
// to cover any settings that have never been set

    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];

// Insert Actions and Settings menus into menu bar
     
    [NSApp.mainMenu insertItem:actionsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    [NSApp.mainMenu insertItem:settingsMenuItem atIndex:([NSApp.mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];

    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:OPAEvents count:(sizeof(OPAEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                               object:self.controlPanel];

// Erase the stimulus display

    self.stimuli = [[OPAStimuli alloc] init];
    
// Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"OPAControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptiPulse2: %@", self.settingsController.settingsFileName];

    behaviorController = [[OPABehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[OPASummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];

    self.rewardCompute = [[LLRewardCompute alloc] initWithPrefix:@"OPA" andKeys:
                          [NSDictionary dictionaryWithObjectsAndKeys:kOPARewardedTimeMSKey, kLLReactTimeMax, kOPATooFastMSKey,
                           kLLReactTimeMin, kOPAMaxPreStimMSKey, kLLTrialTimeMax, kOPAMinPreStimMSKey, kLLTrialTimeMin, nil]];

// Set up the data collector to handle our data types

    [self.dataController assignTimestampData:VBLDataAssignment];
    [self.dataController assignDigitalInputDevice:@"Synthetic"];
    [self.dataController assignDigitalOutputDevice:@"Synthetic"];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [OPAUtilities updateBlockStatus];
    [OPAUtilities postFileEvents];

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

- (void)checkSubjectNumber;
{
    long longValue;
    static long lastSubjectNumber = -1;

    longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPASubjectNumberKey];
    if (lastSubjectNumber != longValue) {           // called twice for each change if we don't stop it.
        lastSubjectNumber = longValue;
        [self.dataDoc putEvent:@"subjectNumber" withData:&longValue];
    }
}

- (void)dataCollect:(NSTimer *)timer;
{
    unsigned short digitalInputBits;
    NSData *data;
    static BOOL lastLeverDown = NO;
    
    if ((data = [self.dataController dataOfType:@"VBLData"]) != nil) {
        [self.dataDoc putEvent:@"VBLData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    digitalInputBits = self.dataController.digitalInputBits;
    self.leverDown = (digitalInputBits & kLeverBit) > 0;
    if (self.leverDown != lastLeverDown) {
        if (self.taskStatus.mode == kTaskRunning) {        // don't update if we're stopping or stopped already
            [self.dataDoc putEvent:(self.leverDown) ? @"leverDown" : @"leverUp"];
        }
        lastLeverDown = self.leverDown;
    }
}
    
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    [self.collectorTimer invalidate];

    [self.matlabController deactivate];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:behaviorController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];
    
// Remove Actions and Settings menus from menu bar
     
    [NSApp.mainMenu removeItem:settingsMenuItem];
    [NSApp.mainMenu removeItem:actionsMenuItem];

// Release all the display windowsv

    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"OPAControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;                        //   and we need the release before we extractSettings
    [self.rewardCompute unbindAll];
    self.rewardCompute = nil;
    [self.settingsController extractSettings];
    self.active = NO;
}

- (void)dealloc;
{
    self.stateSystem = nil;
    self.controlPanel = nil;
    self.observerKeys = nil;
    self.falseHits = nil;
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
    [self.stimuli.gabor runSettingsDialog];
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
    }
    else {                                                          // otherwise it's keyboard or mouse driven
        juiceUL = [task.rewardCompute baseReward];
    }
    [self.rewardPump doMicroliters:juiceUL];
    [self.dataDoc putEvent:@"rewardUL" withData:(void *)&juiceUL];
    [self playSoundNamed:@"correct" ifDefaultsKey:kOPADoSoundsKey];
}

- (IBAction)doRewardSettings:(id)sender;
{
    [self.rewardCompute doSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    [OPAUtilities requestReset];
}

// We need to remove ourselves from observing KVB before we change settings. Otherwise the observer
// actions get called as each setting is removed, which can lead to some unexpected behavior.

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.gabor unbindValues];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    [self.stimuli.gabor bindValuesToKeysWithPrefix:@"OPA"];
    [OPAUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [OPAUtilities requestReset];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"OptiPulse2: %@",
                                                                (self.settingsController).settingsFileName];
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
    //    return ![[NSUserDefaults standardUserDefaults] boolForKey:kOPAFixateKey];
    return NO;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
//    LLMultiplierTransformer *multTrans;
    LLGETransformer *transformGE1, *transformGE2;
    LLIntToTextTransformer *transformInt2Str;
    NSArray *theArray;
    
    task = self;

    self.usesGit = YES;

    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;

// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

    transformGE1 = [[LLGETransformer alloc] init];
    transformGE1.value = 1;
    [NSValueTransformer setValueTransformer:transformGE1 forName:@"OPATransformGE1"];
    transformGE2 = [[LLGETransformer alloc] init];
    transformGE2.value = 2;
    [NSValueTransformer setValueTransformer:transformGE2 forName:@"OPATransformGE2"];
    transformInt2Str = [[LLIntToTextTransformer alloc] init];
    transformInt2Str.format = @"%d ms Delay";
    [NSValueTransformer setValueTransformer:transformInt2Str forName:@"OPATransformInt2Str"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
    LLDataDevice *digitalOutDevice = [task.dataController deviceWithName:@"ITC-18 1"];
    if (digitalOutDevice == nil) {
        [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
                @"Can't find data device named \"ITC-18 1\", trying \"ITC-18\" instead."];
        digitalOutDevice = [task.dataController deviceWithName:@"ITC-18"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:self.className informativeText:
             @"Can't find data device named \"ITC-18\". No output possible" ];
        }
    }
    _digitalOut = [[LLDigitalOut alloc] initWithController:task.dataController device:digitalOutDevice];
    self.settingsController = [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]]
                                                prefix:@"OPA"];

    // Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"OptiPulse2" owner:self
                                                  topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    scheduler = [[LLScheduleController alloc] init];
    self.stateSystem = [[OPAStateSystem alloc] init];
    self.matlabController = [[OPAMatlabController alloc] initWithMatFile:@"OPAMatlab"
                        subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kOPASubjectNumberKey]];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"OPAControlPanel";
    [self.controlPanel.window setFrameUsingName:@"OPAControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"OptiPulse2", @"OptiPulse2")];
    self.falseHits = [[LLFalseHits alloc] initWithMaxMSKey:kOPAMaxPreStimMSKey minMSKey:kOPAMinPreStimMSKey
                                    tooFastMSKey:kOPATooFastMSKey responseTimeMSKey:kOPARespLimitMSKey];
    
// initilize arg for randUnitInterval()
    
//    srand((unsigned int)time(nil));
//    argRand = -1 * abs(rand());
}

- (long)mode;
{
    return self.taskStatus.mode;
}

- (NSString *)name;
{
    return @"OptiPulse2";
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

    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kOPARespLimitMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPARespLimitMSKey];
        [self.dataDoc putEvent:@"responseLimitMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOPARewardedTimeMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPARewardedTimeMSKey];
        [self.dataDoc putEvent:@"rewardedLimitMS" withData:&longValue];
    }
    else if ([key isEqualTo:kOPAVisualStimTypeKey]) {
        [OPAUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
        [visualStimTabView selectTabViewItemAtIndex:[[NSUserDefaults standardUserDefaults]
                                                     integerForKey:kOPAVisualStimTypeKey]];
    }
    else if ([key isEqualTo:kOPAStimDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPAStimDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }    
    else if ([key isEqualTo:kOPAContrastsKey] || [key isEqualTo:kOPAMaxContrastPCKey] ||
             [key isEqualTo:kOPAMinContrastPCKey] || [key isEqualTo:kOPAContrastScaleKey]) {
        [OPAUtilities setArrayToCount:kGaborType];
        [OPAUtilities setArrayValues:kGaborType];
        [OPAUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOPAPowersKey] || [key isEqualTo:kOPAMaxPowerMWKey] ||
             [key isEqualTo:kOPAMinPowerMWKey] || [key isEqualTo:kOPAPowerScaleKey]) {
        [OPAUtilities setArrayToCount:kLEDType];
        [OPAUtilities setArrayValues:kLEDType];
        [OPAUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOPANumDelaysKey] || [key isEqualTo:kOPADelay0MSKey] || [key isEqualTo:kOPADelay1MSKey]) {
        [OPAUtilities setArrayToCount:blockStatus.visualStimType];
        [OPAUtilities setArrayValues:blockStatus.visualStimType];
        [OPAUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOPAGaborArrayKey] || [key isEqualTo:kOPALEDArrayKey] || [key isEqualTo:kOPABlockLimitKey]) {
        [OPAUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kOPASubjectNumberKey]) {
        [self checkSubjectNumber];
    }
    else if ([key isEqualTo:kOPAMaxPreStimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kOPAMaxPreStimMSKey];
        [self.dataDoc putEvent:@"preStimMaxMS" withData:&longValue];
    }
    else if ([key isEqualTo:@"KNAO0Calibration"] || [key isEqualTo:@"KNAO1Calibration"]) {
        channel = ([key isEqualTo:@"KNAO0Calibration"]) ? 0 : 1;
        NSLog(@"%@", [NSString stringWithFormat:@"Calibration file changed for %@", key]);
        maxAvailablePower = [self.nidaq maximumMWForChannel:channel];
        if ([self clipPower:maxAvailablePower forChannel:channel]) {
            [LLSystemUtil runAlertPanelWithMessageText:@"OptiPulse2" informativeText:
             @"Calibration file required an adjustment to maximum power"];
        }
    }
}

- (BOOL)clipPower:(float)maxPower forChannel:(long)channel;
{
    long index;
    BOOL didClip = NO;
    NSArray *theArray;
    NSArray *channel0Keys = @[@"OPAPulsePowerMW"];
    NSArray *channel1Keys = @[@"OPAMaxPowerMW", @"OPAMinPowerMW"];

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
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kOPATaskStatusKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kOPATaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [OPAUtilities postFileEvents];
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
                                                                            integerForKey:kOPAVisualStimTypeKey]];
        for (channel = 0; channel < 2; channel++) {
            maxPower = [self.nidaq maximumMWForChannel:channel];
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
