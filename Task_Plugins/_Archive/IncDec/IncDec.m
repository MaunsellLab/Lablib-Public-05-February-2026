//
//  IncDec.m
//  IncDec
//
//  Copyright 2019-2021. All rights reserved.
//

#import "ID.h"
#import "IncDec.h"
#import "IDSummaryController.h"
#import "IDBehaviorController.h"
#import "IDUtilities.h"

#define keys @[kIDStimTypeKey, kIDBlockLimitKey, kIDRespLimitMSKey, kIDStimDurMSKey,\
    kIDStepsKey, kIDMinContrastPCKey, kIDMaxContrastPCKey, kIDContrastScaleKey,\
    kIDPowerScaleKey, kIDPulseDurMSKey, kIDStimArrayKey, kIDSubjectNumberKey, kIDMaxPreStimMSKey,\
    kKNAO0CalibrationKey, kKNAO1CalibrationKey, kIDMinPowerMWKey, kIDMaxPowerMWKey, kIDBasePowerMWKey,\
    kIDBaseContrastKey]

#define stimKeys @[kIDStimTypeKey, kIDStepsKey, kIDMinContrastPCKey, kIDMaxContrastPCKey, kIDContrastScaleKey,\
kIDPowerScaleKey, kIDStimArrayKey, kIDMinPowerMWKey, kIDMaxPowerMWKey, kIDBasePowerMWKey, kIDBaseContrastKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "numDelays", 1, offsetof(BlockStatus, numDelays)},
    {"long",    "numStim", 1, offsetof(BlockStatus, numStim)},
    {"float",   "stimContrastsPC", kMaxStep, offsetof(BlockStatus, stimContrastsPC)},
    {"float",   "stimPowersMW", kMaxStep, offsetof(BlockStatus, stimPowersMW)},
    {"long",    "numRepsEachValue", kMaxStep, offsetof(BlockStatus, numRepsEachValue)},
    {"long",    "repsRemainingEachValue",  kMaxStep, offsetof(BlockStatus, repsRemainingEachValue)},
    {"long",    "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",    "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"long",       "stimIndex", 1, offsetof(TrialDesc, stimIndex)},
    {"float",      "visualBasePC", 1, offsetof(TrialDesc, visualBasePC)},
    {"float",      "visualStimPC", 1, offsetof(TrialDesc, visualStimPC)},
    {"long",       "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"float",      "powerBaseMW", 1, offsetof(TrialDesc, powerBaseMW)},
    {"float",      "powerStimMW", 1, offsetof(TrialDesc, powerStimMW)},
    {"long",       "powerDurMS", 1, offsetof(TrialDesc, powerDurMS)},
    {"long",       "gaborStartFrame", 1, offsetof(TrialDesc, gaborStartFrame)},
    {"long",       "gaborEndFrame", 1, offsetof(TrialDesc, gaborEndFrame)},
    {"long",       "stimEndFrame", 1, offsetof(TrialDesc, stimEndFrame)},
    {"long",       "delayMS", 1, offsetof(TrialDesc, delayMS)},
    {"long",       "delayOptoFromTriggerMS", 1, offsetof(TrialDesc, delayOptoFromTriggerMS)},
    {"long",       "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"boolean",    "syntheticData", 1, offsetof(TrialDesc, syntheticData)},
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
    
EventDefinition IDEvents[] = {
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
//    {"tooFastMS",          sizeof(long),           {"long"}},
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
    {"powerBaseMW",        sizeof(float),          {"float"}},
    {"visualStimPC",       sizeof(float),          {"float"}},
    {"visualBasePC",       sizeof(float),          {"float"}},
    {"powerStimMW",        sizeof(float),          {"float"}},
    {"waitLeverDown",      0,                      {"no data"}},
    {"stimulusOnTime",     0,                      {"no data"}},
    {"stimulusOffTime",    0,                      {"no data"}},
    {"tooFast",            0,                      {"no data"}},
    {"waitResponse",       0,                      {"no data"}},
    {"reactTimeMS",        sizeof(long),           {"long"}},
    {"falseHitRate",       sizeof(float),          {"float"}},
    {"totalRunTimeS",      sizeof(float),          {"float"}},
    {"minRunTimeS",        sizeof(float),          {"float"}},
    {"rewardUL",           sizeof(float),          {"float"}},
    // others
    {"taskMode",           sizeof(long),           {"long"}},
    {"reset",              sizeof(long),           {"long"}},
};

long                    argRand;
BlockStatus             blockStatus = {};
id                      nidaqTask;
BOOL                    resetFlag;
IncDec                  *task = nil;
LLScheduleController    *scheduler = nil;
double                  stimulusOnTimeS;
long                    trialCounter;
float                   trialRewardUL = 0;

@implementation IncDec

+ (NSInteger)version;
{
    return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{
// Load the self.active settings for this plugin into StandardUserDefaults.  After that, register defaults,
// to cover any settings that have never been set

    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];

    // Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:IDEvents count:(sizeof(IDEvents) / sizeof(EventDefinition))];

    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

// Erase the stimulus display

    self.stimuli = [[IDStimuli alloc] init];
//    [self.stimuli erase];

// Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"IDControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IncDec: %@", self.settingsController.settingsFileName];

    behaviorController = [[IDBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[IDSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];

// Set up the data collector to handle our data types

    [self.dataController assignTimestampData:VBLDataAssignment];
    [self.dataController assignDigitalInputDevice:@"Synthetic"];
    [self.dataController assignDigitalOutputDevice:@"Synthetic"];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system

    [self.matlabController activate:self];
    [IDUtilities updateBlockStatus];
    [IDUtilities postFileEvents];
    [super activate];
}

- (void)checkSubjectNumber;
{
    long longValue;
    static long lastSubjectNumber = -1;

    longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDSubjectNumberKey];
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
    digitalInputBits = [self.dataController digitalInputBits];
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
    [self.dataController setDataEnabled:@NO];
    [self.stateSystem stop];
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
    [self.controlPanel.window saveFrameUsingName:@"IDControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;                         //   and we need the release before we extractSettings
//    [self.rewardCompute unbindAll];
//    self.rewardCompute = nil;
    [self.settingsController extractSettings];
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.matlabController = nil;
    self.controlPanel = nil;
    self.observerKeys = nil;
    self.observerStimKeyArray = nil;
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
    [self.stimuli doGaborSettings];
}

- (IBAction)doJuice:(id)sender;
{
    float juiceUL;
    SEL selector = NSSelectorFromString(@"juiceUL");
    IMP imp;

    if ([sender respondsToSelector:selector]) {                     // was this initiated by endTrial?
        imp = [sender methodForSelector:selector];
        NSNumber *(*func)(id, SEL) = (void *)imp;
        juiceUL = [func(sender, selector) floatValue];
    }
    else {                                                          // otherwise it's keyboard or mouse driven
        juiceUL = [self.behaveMonitor.rewardCompute rewardBase];
    }
    [self.rewardPump doMicroliters:juiceUL];
    trialRewardUL += juiceUL;
    [self.dataDoc putEvent:@"rewardUL" withData:(void *)&juiceUL];
    [self playSoundNamed:@"correct" ifDefaultsKey:kIDDoSoundsKey];
}

- (IBAction)doReset:(id)sender;
{
    [IDUtilities requestReset];
}

// We need to remove ourselves from observing KVB before we change settings. Otherwise the observer
// actions get called as each setting is removed, which can lead to some unexpected behavior.

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli.backGabor unbindValues];
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    [self.stimuli.backGabor bindValuesToKeysWithPrefix:@"ID"];
    [IDUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [IDUtilities requestReset];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"IncDec: %@",
                                                                (self.settingsController).settingsFileName];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
    BOOL eventHandled = NO;

    if (theEvent.type == NSEventTypeKeyDown) {
        return [self.behaveMonitor handleKeyDown:theEvent.keyCode];
    }
    return eventHandled;
}

- (BOOL)handlesEvents;
{
    return (self.behaveMonitor.monitoredBehavior == kKeyboard);
}

- (BOOL)handlesEvents;
{
    //    return ![[NSUserDefaults standardUserDefaults] boolForKey:kIDFixateKey];
    return NO;
}

// After our -init is called, the host will provide essential pointers such as
// defaults, stimController, eyeCalibrator, etc.  Only after those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    extern long argRand;
    LLMultiplierTransformer *multTrans1000, *multTrans100;
    NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
    NSArray *theArray;
    
    task = self;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    self.observerStimKeyArray = stimKeys;

// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

    userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]]
                        pathForResource:@"UserDefaults" ofType:@"plist"];
    userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
    [[NSUserDefaults standardUserDefaults] registerDefaults:userDefaultsValuesDict];
    [NSValueTransformer  setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];
    multTrans1000 = [[LLMultiplierTransformer alloc] init];
    multTrans1000.multiplier = 1000.0;
    [NSValueTransformer  setValueTransformer:multTrans1000 forName:@"IDMultiplyBy1K"];
    multTrans100 = [[LLMultiplierTransformer alloc] init];
    multTrans100.multiplier = 100.0;
    [NSValueTransformer  setValueTransformer:multTrans100 forName:@"IDMultiplyBy100"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.settingsController = [[LLSettingsController alloc] initForPlugin:[NSBundle bundleForClass:[self class]]
                                                prefix:@"ID"];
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
    _digitalOut = [[LLDigitalOut alloc] initWithController:task.dataController device:digitalOutDevice];

    // Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"IncDec" owner:self
                                                  topLevelObjects:&theArray];
    topLevelObjects = theArray;

// Initialize other task objects

    scheduler = [[LLScheduleController alloc] init];
    self.stateSystem = [[IDStateSystem alloc] init];
    self.matlabController = [[IDMatlabController alloc] initWithMatFile:@"IDMatlab"
                        subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kIDSubjectNumberKey]];
    self.behaveMonitor = [[LLBehaveMonitorController alloc] initWithOwner:self];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"IDControlPanel";
    [self.controlPanel.window setFrameUsingName:@"IDControlPanel"];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                               object:self.controlPanel];
    self.falseHits = [[LLFalseHits alloc] initWithMaxMSKey:kIDMaxPreStimMSKey minMSKey:kIDMinPreStimMSKey
                                   tooFastMSKey:kIDTooFastMSKey responseTimeMSKey:kIDRespLimitMSKey];

// initilize arg for randUnitInterval()
    
    srand((unsigned int)time(nil));
    argRand = -1 * abs(rand());
}

- (long)mode;
{
    return self.taskStatus.mode;
}

- (NSString *)name;
{
    return @"IncDec";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change
                                                                                            context:(void *)context;
{
    NSString *key;
    long longValue, channel;
    float maxAvailablePower;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kIDRespLimitMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDRespLimitMSKey];
        [self.dataDoc putEvent:@"responseLimitMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDStimDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDStimDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDMaxPreStimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kIDMaxPreStimMSKey];
        [self.dataDoc putEvent:@"preStimMaxMS" withData:&longValue];
    }
    else if ([key isEqualTo:kIDStepsKey] || [key isEqualTo:kIDMaxContrastPCKey] ||
             [key isEqualTo:kIDMinContrastPCKey] || [key isEqualTo:kIDContrastScaleKey] ||
             [key isEqualTo:kIDMinPowerMWKey] || [key isEqualTo:kIDMaxPowerMWKey] ||
             [key isEqualTo:kIDPowerScaleKey] || [key isEqualTo:kIDBaseContrastKey] ||
             [key isEqualTo:kIDBasePowerMWKey] || [key isEqualTo:kIDStimTypeKey]) {
        [IDUtilities setArrayValues];
        [IDUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kIDStimArrayKey]) {
        [IDUtilities checkRepCount];
        [IDUtilities updateBlockStatus];
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kIDSubjectNumberKey]) {
        [self checkSubjectNumber];
    }
    else if ([key isEqualTo:@"KNAO0Calibration"] || [key isEqualTo:@"KNAO1Calibration"]) {
        channel = ([key isEqualTo:@"KNAO0Calibration"]) ? 0 : 1;
        NSLog(@"%@", [NSString stringWithFormat:@"Calibration file changed for %@", key]);
        maxAvailablePower = [self.nidaq maximumMWForChannel:channel];
        if ([self clipPower:maxAvailablePower forChannel:channel]) {
            [LLSystemUtil runAlertPanelWithMessageText:@"IncDec" informativeText:
             @"Calibration file required an adjustment to maximum power"];
        }
    }
}

- (NSString *)prefix;
{
    return @"ID";
}

- (BOOL)clipPower:(float)maxPower forChannel:(long)channel;
{
//    BOOL didClip = NO;
//    NSString **pKeys;
//    NSString *channel0Keys[] = {@"IDPulsePowerMW", nil};
//
//    pKeys = channel0Keys;
//    while (*pKeys != nil) {
//        if ([[NSUserDefaults standardUserDefaults] floatForKey:*pKeys] > maxPower) {
//            [[NSUserDefaults standardUserDefaults] setFloat:maxPower forKey:*pKeys];
//            didClip = YES;
//        }
//        pKeys++;
//    }
//    return didClip;
    return YES;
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
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDTaskStatusKey];
    self.controlPanel.taskMode = self.taskStatus.mode;
    [self.dataDoc putEvent:@"taskMode" withData:&newMode];
    switch (self.taskStatus.mode) {
        case kTaskRunning:
            runStopMenuItem.title = NSLocalizedString(@"Stop", @"Stop");
            runStopMenuItem.keyEquivalent = @".";
            [self.observerKeys removeObserver:self forKeyArray:self.observerStimKeyArray];
            break;
        case kTaskStopping:
            runStopMenuItem.title = NSLocalizedString(@"Stop Now", @"Stop Now");
            runStopMenuItem.keyEquivalent = @".";
            break;
        case kTaskIdle:
            runStopMenuItem.title = NSLocalizedString(@"Run", @"Run");
            runStopMenuItem.keyEquivalent = @"r";
            [self.observerKeys addObserver:self forKeyArray:self.observerStimKeyArray];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kIDTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [IDUtilities postFileEvents];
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
    float maxPower;
    NSAttributedString *aString;

    if (notification.object == stimulusDialog) {
        maxPower = [self.nidaq maximumMWForChannel:0];
        if (maxPower > 0) {
            aString = [[NSAttributedString alloc]
                initWithString:[NSString stringWithFormat:@"Max power %0.2f mW", maxPower]
                attributes:@{NSForegroundColorAttributeName:[NSColor blackColor]}];
        }
        else {
            aString = [[NSAttributedString alloc] initWithString:NSLocalizedString(@"No power calibration", nil)
                attributes:@{NSForegroundColorAttributeName: [NSColor redColor]}];
        }
        maxOpticalPowerText.attributedStringValue = aString;
        maxOpticalPowerText.alignment = NSTextAlignmentRight;
    }
}

@end
