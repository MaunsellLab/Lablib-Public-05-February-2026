//
// TwoOpto.m
// TwoOpto
//
// Copyright 2006-2026 All rights reserved.
//

#import "TO.h"
#import "TwoOpto.h"
#import "TOSummaryController.h"
#import "TOBehaviorController.h"
#import "TOMatlabController.h"
#import "TOUtilities.h"
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kTOBlockLimitKey,kTOReactMSKey, kTOVisualDurMSKey, kTOContrastPCKey, kTOTopUpContrastPCKey, \
    kTOOpto0PowerMWKey, kTOOpto1PowerMWKey, kLLSubjectNumberKey]

// Stimulus settings dialog for visual stimulus
#define kTOArrayTypeKey         @"type"
#define kTOArrayRepsKey       @"reps"

EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"float",  "contrastValuesPC", kTrialTypes, offsetof(BlockStatus, contrastValuesPC)},
    {"float",  "power0ValuesMW", kTrialTypes, offsetof(BlockStatus, power0ValuesMW)},
    {"float",  "power1ValuesMW", kTrialTypes, offsetof(BlockStatus, power1ValuesMW)},
    {"long",   "numRepsEachStim", kTrialTypes, offsetof(BlockStatus, numRepsEachStim)},
    {"long",   "repsRemainingEachStim", kTrialTypes, offsetof(BlockStatus, repsRemainingEachStim)},
    {"long",   "repsDoneThisBlock", 1, offsetof(BlockStatus, repsDoneThisBlock)},
    {"long",   "repsPerBlock",  1, offsetof(BlockStatus, repsPerBlock)},
    {"long",   "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {"long",   "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean","syntheticData", 1, offsetof(TrialDesc, syntheticData)},
    {"long",   "preStimMS", 1, offsetof(TrialDesc, preStimMS)},
    {"long",   "stimulusIndex", 1, offsetof(TrialDesc, stimulusIndex)},
    {"float",  "contrastPC", 1, offsetof(TrialDesc, contrastPC)},
    {"float",  "opto0PowerMW", 1, offsetof(TrialDesc, opto0PowerMW)},
    {"float",  "opto1PowerMW", 1, offsetof(TrialDesc, opto1PowerMW)},
    {"long",   "visualDurMS", 1, offsetof(TrialDesc, visualDurMS)},
    {"long",   "opto0DelayMS", 1, offsetof(TrialDesc, opto0DelayMS)},
    {"long",   "opto0DurMS", 1, offsetof(TrialDesc, opto0DurMS)},
    {"long",   "opto0RampMS", 1, offsetof(TrialDesc, opto0RampMS)},
    {"long",   "opto1DelayMS", 1, offsetof(TrialDesc, opto1DelayMS)},
    {"long",   "opto1DurMS", 1, offsetof(TrialDesc, opto1DurMS)},
    {"long",   "opto1RampMS", 1, offsetof(TrialDesc, opto1RampMS)},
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

EventDefinition TOEvents[] = {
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
};

BOOL                    resetFlag;
LLTaskPlugIn            *task = nil;
NSString                *typeStrings[kTrialTypes];

@interface TwoOpto()

@property long lastSubjectNumber;

@end

@implementation TwoOpto

// Start the method that will collect data from the event buffer
- (void)activate;
{ 
    long longValue;

    [super activate];

    NSArray *repsArray = [[NSUserDefaults standardUserDefaults] arrayForKey:kTORepsArrayKey];
    for (long index = 0; index < repsArray.count; index++) {
        _blockStatus.numRepsEachStim[index] = [repsArray[index] integerValue];
    }
    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];

    // Declare our data events
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                    count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:TOEvents count:(sizeof(TOEvents) / sizeof(EventDefinition))];

    // Erase the stimulus display
    self.stimuli = [[TOStimuli alloc] init];
    
    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"TOControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"TwoOpto: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[TOBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    summaryController = [[TOSummaryController alloc] initWithTask:self];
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
    [self updateBlockStatus];
    [TOUtilities postFileEvents];
    [[NSRunningApplication currentApplication] activateWithOptions:NSApplicationActivateAllWindows];   // in front Matlab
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
        [defaults setFloat:0.0 forKey:kTOMinRunTimeS];
        [defaults setFloat:0.0 forKey:kTOTotalRunTimeS];
        [self.dataDoc putEvent:@"subjectNumber" withData:&subjectNumber];
        self.lastSubjectNumber = subjectNumber;
    }
}

- (void)countTrial:(long)certificate;
{
    if (certificate == 0L) {                                           // count trial
        _blockStatus.repsRemainingEachStim[self.trial.stimulusIndex]--;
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
    
    [behaviorController close];
    behaviorController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"TOControlPanel"];
    [self.controlPanel.window close];

    // Remove our settings from NSUserDefaults

    [self.stimuli unbindGabor];                 // force an immediate unbinding of Gabor (release is deferred)
    self.stimuli = nil;
    [super deactivate:sender];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    [self.controlPanel.window saveFrameUsingName:@"TOControlPanel"];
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
    [TOUtilities requestReset];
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
    self.stimuli = [[TOStimuli alloc] init];
    [self checkSubjectNumber];
    self.controlPanel.window.title = [NSString stringWithFormat:@"TwoOpto: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"TO"])) {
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

    task = self;
    self.usesGit = YES;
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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"TwoOpto" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;

    // Initialize other task objects
    self.stateSystem = [[TOStateSystem alloc] init];
    self.matlabController = [[TOMatlabController alloc] initWithMatFile:@"TOMatlab"
                            subjectNumber:[[NSUserDefaults standardUserDefaults] integerForKey:kLLSubjectNumberKey]];

    // Set up control panel and observer for control panel
    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"TOControlPanel";
    [self.controlPanel.window setFrameUsingName:@"TOControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"TwoOpto", @"TwoOpto")];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView;
{
   return (tableView == self.stimTable) ? kTrialTypes : 0;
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
    if ([key isEqualTo:kTOReactMSKey]) {
        longValue = task.behaveMonitor.reactMS;
        [self.dataDoc putEvent:@"reactMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTOVisualDurMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kTOVisualDurMSKey];
        [self.dataDoc putEvent:@"stimDurMS" withData:&longValue];
    }
    else if ([key isEqualTo:kTOContrastPCKey] || [key isEqualTo:kTOTopUpContrastPCKey] ||
                                [key isEqualTo:kTOOpto0PowerMWKey] || [key isEqualTo:kTOOpto1PowerMWKey]) {
        [self updateBlockStatus];
        [self.stimTable reloadData];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&_blockStatus];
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

- (void)resetBlockStatus;
{
    _blockStatus.blocksDone = _blockStatus.repsDoneThisBlock = _blockStatus.repsPerBlock = 0;
    for (TrialType index = 0; index < kTrialTypes; index++) {
        _blockStatus.repsRemainingEachStim[index] = self.blockStatus.numRepsEachStim[index];
        _blockStatus.repsPerBlock += self.blockStatus.numRepsEachStim[index];
    }
}

// Decide which trial type to do next.
- (BOOL)selectTrial;
{
    // check whether we've completed a block, or completed all blocks
    [self updateBlockStatus];
    if (self.blockStatus.blocksDone >= self.blockStatus.blockLimit) {       // finished with all blocks?
        return NO;                                                          // stop running
    }
    // select the stimulus to do.  Draw so odds are in proportion to the number of each stim needed
    long sIndex, repSum;
    long index = rand() % (self.blockStatus.repsPerBlock - self.blockStatus.repsDoneThisBlock) + 1;
    for (sIndex = repSum = 0; sIndex < kTrialTypes; sIndex++) {         // scan to selected trial type
        if ((repSum += self.blockStatus.repsRemainingEachStim[sIndex]) >= index) {
            break;
        }
    }
    long preStimMaxMS = [task.defaults integerForKey:kTOPreStimMaxMSKey];
    long preStimMinMS = [task.defaults integerForKey:kTOPreStimMinMSKey];
    _trial.preStimMS = preStimMinMS + ((preStimMaxMS > preStimMinMS) ? (rand() % (preStimMaxMS - preStimMinMS)) : 0);
    _trial.syntheticData = task.dataController.usingSyntheticDevice;
    _trial.stimulusIndex = sIndex;
    _trial.contrastPC = MAX(0.0, self.blockStatus.contrastValuesPC[sIndex]);
    _trial.visualDurMS = [task.defaults integerForKey:kTOVisualDurMSKey];
    _trial.opto0DelayMS = [task.defaults integerForKey:kTOOpto0DelayMSKey];
    _trial.opto1DelayMS = [task.defaults integerForKey:kTOOpto1DelayMSKey];
    _trial.opto0DurMS = [task.defaults integerForKey:kTOOpto0DurMSKey];
    _trial.opto1DurMS = [task.defaults integerForKey:kTOOpto1DurMSKey];
    _trial.opto0PowerMW = MAX(0.0, self.blockStatus.power0ValuesMW[sIndex]);
    _trial.opto1PowerMW = MAX(0.0, self.blockStatus.power1ValuesMW[sIndex]);
    _trial.opto0RampMS = [task.defaults integerForKey:kTOOpto0RampMSKey];
    _trial.opto1RampMS = [task.defaults integerForKey:kTOOpto1RampMSKey];
    return YES;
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kTOTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [TOUtilities postFileEvents];
            [self.controlPanel displayFileName:self.dataDoc.filePath.lastPathComponent.stringByDeletingPathExtension];
            [self.controlPanel setResetButtonEnabled:NO];
        }
        else {
            [self.controlPanel displayFileName:@""];
            [self.controlPanel setResetButtonEnabled:YES];
        }
    }
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
    if ([tableColumn.identifier isEqualToString:@"reps"]) {
        return [NSString stringWithFormat:@"%ld", self.blockStatus.numRepsEachStim[row]];
    }
    else {
        return typeStrings[row];
    }
}

- (BOOL)tableView:(NSTableView *)tableView shouldEditTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row;
{
    return [tableColumn.identifier isEqualToString:@"reps"];
}

- (void)tableView:(NSTableView *)aTableView setObjectValue:(id)object forTableColumn:(NSTableColumn *)tableColumn
              row:(NSInteger)row
{
    if (object == nil) {
        return;
    }
    if ([tableColumn.identifier isEqualToString:@"reps"]) {
        long theValue = [object integerValue];
        _blockStatus.numRepsEachStim[row] = theValue;
        NSMutableArray *repsArray = [[NSMutableArray alloc] init];
        for (long index = 0; index < kTrialTypes; index++) {
            [repsArray addObject:[NSNumber numberWithInteger:self.blockStatus.numRepsEachStim[index]]];
        }
        [[NSUserDefaults standardUserDefaults] setObject:repsArray forKey:kTORepsArrayKey];
        _blockStatus.repsDoneThisBlock = _blockStatus.repsPerBlock = 0;
        for (TrialType index = 0; index < kTrialTypes; index++) {
            _blockStatus.repsRemainingEachStim[index] = self.blockStatus.numRepsEachStim[index];
            _blockStatus.repsPerBlock += self.blockStatus.numRepsEachStim[index];
        }
    }
}

// Reload the text that describes the trials in the stimulus settings dialog window. This is done at
// initialization and whenever relevant parameters change.
- (void)tableViewTypeStrings;
{
    float visContrastPC = [task.defaults floatForKey:kTOContrastPCKey];
    float visTopUpContrastPC = [task.defaults floatForKey:kTOTopUpContrastPCKey];
    float opto0PowerMW = [task.defaults floatForKey:kTOOpto0PowerMWKey];
    float opto1PowerMW = [task.defaults floatForKey:kTOOpto1PowerMWKey];
    typeStrings[kVisOnly] = [NSString stringWithFormat:@"%.0f%%", visContrastPC];
    typeStrings[kVisOpto0] = [typeStrings[kVisOnly] stringByAppendingFormat:@", 0 %.2f mW, 1 0.00 mW",
                               opto0PowerMW];
    typeStrings[kVisOpto1] = [typeStrings[kVisOnly] stringByAppendingFormat:@", 0 0.00 mW, 1 %.2f mW",
                               opto1PowerMW];
    typeStrings[kVisOpto01] = [typeStrings[kVisOnly] stringByAppendingFormat:@", 0 %.2f mW, 1 %.2f mW",
                               opto0PowerMW, opto1PowerMW];
    typeStrings[kVisTopUp] = [NSString stringWithFormat:@"%.0f%% (top up)", visTopUpContrastPC];
}

- (void)updateBlockStatus;
{
    _blockStatus.blockLimit = [task.defaults integerForKey:kTOBlockLimitKey];
    float contrastPC = [task.defaults floatForKey:kTOContrastPCKey];
    float topUpContrastPC = [task.defaults floatForKey:kTOTopUpContrastPCKey];
    float opto0PowerMW = [task.defaults floatForKey:kTOOpto0PowerMWKey];
    float opto1PowerMW = [task.defaults floatForKey:kTOOpto1PowerMWKey];
    BOOL mustReset = ([TOUtilities floatValueChanged:contrastPC oldValue:&_blockStatus.contrastValuesPC[kVisOnly]]);
    mustReset |= ([TOUtilities floatValueChanged:topUpContrastPC oldValue:&_blockStatus.contrastValuesPC[kVisTopUp]]);
    mustReset |= ([TOUtilities floatValueChanged:opto0PowerMW oldValue:&_blockStatus.power0ValuesMW[kVisOpto0]]);
    mustReset |= ([TOUtilities floatValueChanged:opto1PowerMW oldValue:&_blockStatus.power1ValuesMW[kVisOpto1]]);
    if (mustReset) {
        for (TrialType type = 0; type < kTrialTypes; type++) {
            _blockStatus.contrastValuesPC[type] = (type == kVisTopUp) ? topUpContrastPC : contrastPC;
            _blockStatus.power0ValuesMW[type] = (type == kVisOpto0 || type == kVisOpto01) ? opto0PowerMW : 0.0;
            _blockStatus.power1ValuesMW[type] = (type == kVisOpto1 || type == kVisOpto01) ? opto1PowerMW : 0.0;
        }
        [self resetBlockStatus];
        [self tableViewTypeStrings];            // update the type descriptions for the trial table
    }
    else {
        long repsDone = 0;
        for (TrialType index = 0; index < kTrialTypes; index++) {
            repsDone += _blockStatus.numRepsEachStim[index] - _blockStatus.repsRemainingEachStim[index];
        }
        _blockStatus.repsDoneThisBlock = repsDone;
        if (_blockStatus.repsPerBlock - _blockStatus.repsDoneThisBlock <= 0) {    // finished with a block?
            _blockStatus.repsDoneThisBlock = 0;
            _blockStatus.blocksDone++;
            for (long sIndex = 0; sIndex < kTrialTypes; sIndex++) {
                _blockStatus.repsRemainingEachStim[sIndex] = _blockStatus.numRepsEachStim[sIndex];
            }
        }
    }
}

- (void)windowDidBecomeKey:(NSNotification *)notification;
{
    long c;
    float maxPower;
    NSAttributedString *aString;
    NSTextField *fields[kAOPairChannels] = {maxPowerOpto0Text, maxPowerOpto1Text};
    NSString *powerTypes[kAOPairChannels] = {@"Opto 0", @"Opto 1"};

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
