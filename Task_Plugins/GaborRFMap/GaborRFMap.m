//
// GaborRFMap.m
// GaborRFMap
//
// Copyright 2006-2026. All rights reserved.
//

#import "GRF.h"
#import "GaborRFMap.h"
#import "GRFSummaryController.h"
#import "GRFBehaviorController.h"
#import "GRFSpikeController.h"
#import "GRFUtilities.h"
#import "GRFStimuli.h"
#import "GRFMapStimTable.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>

#define keys @[kGRFStimTableCountsKey, kGRFStimTablesKey, kGRFStimDurationMSKey, \
    kGRFMapStimDurationMSKey, kGRFMapInterstimDurationMSKey,kGRFInterstimMSKey, kGRFOrientationChangesKey,\
    kGRFMappingBlocksKey, kGRFMinDirChangeDegKey, kGRFMaxDirChangeDegKey, kGRFStimRepsPerBlockKey, kGRFPreStimMinMSKey,\
    kGRFPreStimMaxMSKey, kGRFChangeArrayKey, kGRFChangeScaleKey, kGRFMeanTargetMSKey, kGRFFixateMSKey,\
    kGRFMapStimRadiusSigmaRatioKey, kGRFHideTaskGaborKey, kGRFHideLeftKey, kGRFHideRightKey, \
    kGRFSpike0StimKey, kGRFSpike1StimKey]

EventDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
EventDataDef gaborStructDef[] = kLLGaborEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "changes", 1, offsetof(BlockStatus, changes)},
    {"float",   "orientationChangeDeg", kMaxOriChanges, offsetof(BlockStatus, orientationChangeDeg)},
    {"long",    "validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
    {"long",    "validRepsDone", kMaxOriChanges, offsetof(BlockStatus, validRepsDone)},
    {"long",    "invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
    {"long",    "invalidRepsDone", kMaxOriChanges, offsetof(BlockStatus, invalidRepsDone)},
    {"long",    "instructDone", 1, offsetof(BlockStatus, instructDone)},
    {"long",    "instructTrials", 1, offsetof(BlockStatus, instructTrials)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
    {nil}};

EventDataDef mappingBlockStatusDef[] = {
    {"long",    "stimDone", 1, offsetof(MappingBlockStatus, stimDone)},
    {"long",    "stimLimit", 1, offsetof(MappingBlockStatus, stimLimit)},
    {"long",    "blocksDone", 1, offsetof(MappingBlockStatus, blocksDone)},
    {"long",    "blockLimit", 1, offsetof(MappingBlockStatus, blockLimit)},
    {nil}};

EventDataDef stimDescDef[] = {
    {"short",    "stimType", 1, offsetof(StimDesc, stimType)},
    {"long",    "gaborIndex", 1, offsetof(StimDesc, gaborIndex)},
    {"long",    "sequenceIndex", 1, offsetof(StimDesc, sequenceIndex)},
    {"long",    "stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
    {"long",    "stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
    {"long",    "frameRendered", 1, offsetof(StimDesc, frameRendered)},
    {"long",    "frameRateHz", 1, offsetof(StimDesc, frameRateHz)},
    {"float",   "orientationChangeDeg", 1, offsetof(StimDesc, orientationChangeDeg)},
    {"float",   "contrastPC", 1, offsetof(StimDesc, contrastPC)},
    {"float",   "azimuthDeg", 1, offsetof(StimDesc, azimuthDeg)},
    {"float",   "elevationDeg", 1, offsetof(StimDesc, elevationDeg)},
    {"float",   "sigmaDeg", 1, offsetof(StimDesc, sigmaDeg)},
    {"float",   "radiusDeg", 1, offsetof(StimDesc, radiusDeg)},
    {"float",   "spatialFreqCPD", 1, offsetof(StimDesc, spatialFreqCPD)},
    {"float",   "directionDeg", 1, offsetof(StimDesc, directionDeg)},
    {"float",   "temporalFreqHz", 1, offsetof(StimDesc, temporalFreqHz)},
    {"long",    "azimuthIndex", 1, offsetof(StimDesc, azimuthIndex)},
    {"long",    "elevationIndex", 1, offsetof(StimDesc, elevationIndex)},
    {"long",    "sigmaIndex", 1, offsetof(StimDesc, sigmaIndex)},
    {"long",    "spatialFreqIndex", 1, offsetof(StimDesc, spatialFreqIndex)},
    {"long",    "directionIndex", 1, offsetof(StimDesc, directionIndex)},
    {"long",    "contrastIndex", 1, offsetof(StimDesc, contrastIndex)},
    {"long",    "temporalFreqIndex", 1, offsetof(StimDesc, temporalFreqIndex)},
    {"long",    "temporalModulation", 1, offsetof(StimDesc, temporalModulation)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean", "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"boolean", "catchTrial", 1, offsetof(TrialDesc, catchTrial)},
    {"long",    "numTaskStim", 1, offsetof(TrialDesc, numTaskStim)},
    {"long",    "targetIndex", 1, offsetof(TrialDesc, targetIndex)},
    {"long",    "targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
    {"long",    "orientationChangeIndex", 1, offsetof(TrialDesc, orientationChangeIndex)},
    {"float",    "orientationChangeDeg", 1, offsetof(TrialDesc, orientationChangeDeg)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "blocks", 1, offsetof(BehaviorSetting, blocks)},
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"float",    "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",    "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
    {"long",    "stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
    {"long",    "interStimMS", 1, offsetof(StimSetting, interStimMS)},
    {"long",    "interStimJitterPC", 1, offsetof(StimSetting, interStimJitterPC)},
    {"long",    "stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
    {"float",   "stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
    {"long",    "stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
    {"long",    "minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
    {"long",    "meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
    {"long",    "maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
    {"float",   "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",   "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",   "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",   "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"short",   "numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
    {"long",    "changeScale", 1, offsetof(StimSetting, changeScale)},
    {"long",    "orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
    {"float",   "maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
    {"float",   "minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
    {"long",    "changeRemains", 1, offsetof(StimSetting, changeRemains)},
    {nil}};

EventDataDef mapParamsDef[] = {
    {"long",    "n", 1, offsetof(MapParams, n)},
    {"float",   "minValue", 1, offsetof(MapParams, minValue)},
    {"float",   "maxValue", 1, offsetof(MapParams, maxValue)},
    {nil}};

EventDataDef mapSettingsDef[] = {
    {"struct",  "azimuthDeg", 1, offsetof(MapSettings, azimuthDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "elevationDeg", 1, offsetof(MapSettings, elevationDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "directionDeg", 1, offsetof(MapSettings, directionDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "spatialFreqCPD", 1, offsetof(MapSettings, spatialFreqCPD), sizeof(MapParams), mapParamsDef},
    {"struct",  "sigmaDeg", 1, offsetof(MapSettings, sigmaDeg), sizeof(MapParams), mapParamsDef},
    {"struct",  "contrastPC", 1, offsetof(MapSettings, contrastPC), sizeof(MapParams), mapParamsDef},
    {"struct",  "temporalFreqHz", 1, offsetof(MapSettings, temporalFreqHz), sizeof(MapParams), mapParamsDef},
    {nil}};
 
EventDefinition GRFEvents[] = {
    // recorded at start of file, these need to be announced using postFileEvents in UtilityFunctions.m
    {"taskGabor",       sizeof(Gabor),            {"struct", "taskGabor", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"mappingGabor0",   sizeof(Gabor),            {"struct", "mappingGabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"mappingGabor1",   sizeof(Gabor),            {"struct", "mappingGabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting", sizeof(BehaviorSetting),{"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"stimSetting",     sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"map0Settings",    sizeof(MapSettings),    {"struct", "map0Settings", 1, 0, sizeof(MapSettings), mapSettingsDef}},
    {"map1Settings",    sizeof(MapSettings),    {"struct", "map1Settings", 1, 0, sizeof(MapSettings), mapSettingsDef}},
    {"eccentricityDeg", sizeof(float),            {"float"}},
    {"polarAngleDeg",   sizeof(float),            {"float"}},
    {"spike0Stim",      sizeof(long),            {"long"}},             // which stim are driving spike 0
    {"spike1Stim",      sizeof(long),            {"long"}},             // which stim are driving spike 1

    // timing parameters
    {"stimDurationMS",          sizeof(long),               {"long"}},
    {"interstimMS",             sizeof(long),               {"long"}},
    {"mapStimDurationMS",       sizeof(long),               {"long"}},
    {"mapInterstimDurationMS",  sizeof(long),               {"long"}},
    {"stimLeadMS",              sizeof(long),               {"long"}},
    {"fixateMS",                sizeof(long),               {"long"}},
    {"tooFastTimeMS",           sizeof(long),               {"long"}},
    {"blockStatus",             sizeof(BlockStatus),        {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
    {"mappingBlockStatus",      sizeof(MappingBlockStatus), {"struct", "mappingBlockStatus", 1, 0, sizeof(MappingBlockStatus), mappingBlockStatusDef}},
    {"meanTargetTimeMS",        sizeof(long),               {"long"}},
    {"minTargetTimeMS",         sizeof(long),               {"long"}},
    {"maxTargetTimeMS",         sizeof(long),               {"long"}},

    // declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"responseWindow",        sizeof(EyeWindowData),    {"struct", "responseWindowData", 1, 0, sizeof(EyeWindowData), eyeWindowStructDef}},

    // marking the course of each trial
    {"preStimuli",          0,                      {"no data"}},
    {"stimDesc",            sizeof(StimDesc),       {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"stimulusOffTime",     0,                      {"no data"}},
    {"stimulusOnTime",      0,                      {"no data"}},
    {"postStimuli",         0,                      {"no data"}},
    {"targetOn",            0,                      {"no data"}},
    {"saccade",             0,                      {"no data"}},
    {"tooFast",             0,                      {"no data"}},
    {"react",               0,                      {"no data"}},
    {"fixGrace",            0,                      {"no data"}},
    {"numMap0Stim",         sizeof(long),           {"long"}},
    {"numMap1Stim",         sizeof(long),           {"long"}},
    {"taskMode",            sizeof(long),           {"long"}},
    {"reset",               sizeof(long),           {"long"}},
};

long                argRand;
BlockStatus         blockStatus;
MappingBlockStatus  mappingBlockStatus;
BOOL                resetFlag;
LLTaskPlugIn        *task = nil;

@interface GaborRFMap()

@property (strong) NSArray *observerKeyArray;

@end

@implementation GaborRFMap
{
    LLEyeXYController   *eyeXYController;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    [super activate];
    self.stimuli = [[GRFStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    _mapStimTable0 = [[GRFMapStimTable alloc] initWithIndex:0];
    _mapStimTable1 = [[GRFMapStimTable alloc] initWithIndex:1];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"GRFControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"GaborRFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[GRFBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];

    spikeController = [[GRFSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];
    _respWindow = [[LLEyeWindow alloc] init];
    _respWindow.color = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
    _respWindow.index = 0;
    [eyeXYController addEyeWindow:_respWindow];
    summaryController = [[GRFSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:GRFEvents count:(sizeof(GRFEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [GRFUtilities updateBlockStatus];
    [GRFUtilities postFileEvents];
    long longValue = 0;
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
    [self postSpikeData:[self.dataController dataOfType:@"spike0"] channel:0];
    [self postSpikeData:[self.dataController dataOfType:@"spike1"] channel:1];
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
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc clearEventDefinitions];

// Release all the display windows

    [behaviorController close];
    behaviorController = nil;
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [self.controlPanel.window saveFrameUsingName:@"GRFControlPanel"];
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

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doReset:(id)sender;
{
    [GRFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[GRFStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"GaborRFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [GRFUtilities postFileEvents];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [self.stimuli doGabor0Settings];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"GRF"])) {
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
    self.observerKeyArray = keys;

    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];
    [NSValueTransformer setValueTransformer:[[GRFRoundToStimCycle alloc] init]
            forName:@"RoundToStimCycle"];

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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"GaborRFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[GRFStateSystem alloc] init];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"GRFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"GRFControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"GaborRFMap", @"GaborRFMap")];

    // initilize arg for randUnitInterval

    srand((unsigned int)time(nil));
    argRand = -1 * abs(rand());
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html). This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    static BOOL tested = NO;
    NSString *key;
    id newValue;
    long longValue;
    MapSettings settings;

    if (!tested) {
        newValue = change[NSKeyValueChangeNewKey];
        if (![[newValue className] isEqualTo:@"NSNull"]) {
            NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
        }
        tested = YES;
    }
    key = keyPath.pathExtension;
    if ([key isEqualTo:kGRFStimTablesKey] || [key isEqualTo:kGRFStimTableCountsKey]) {
        [self.mapStimTable0 updateBlockParameters];
        settings = [self.mapStimTable0 mapSettings];
        [self.dataDoc putEvent:@"map0Settings" withData:&settings];
        [self.mapStimTable1 updateBlockParameters];
        settings = [self.mapStimTable1 mapSettings];
        [self.dataDoc putEvent:@"map1Settings" withData:&settings];
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFSpike0StimKey]) {
        longValue = [task.defaults integerForKey:kGRFSpike0StimKey];
        [self.dataDoc putEvent:@"spike0Stim" withData:&longValue];
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFSpike1StimKey]) {
        longValue = [task.defaults integerForKey:kGRFSpike1StimKey];
        [self.dataDoc putEvent:@"spike1Stim" withData:&longValue];
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFMapStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGRFMapStimDurationMSKey];
        [self.dataDoc putEvent:@"mapStimDurationMS" withData:&longValue];
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFMapInterstimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGRFMapInterstimDurationMSKey];
        [self.dataDoc putEvent:@"mapInterstimDurationMS" withData:&longValue];
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGRFStimDurationMSKey];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        if ([task.defaults integerForKey:kGRFStimDistributionKey] == kExponential) {
            [GRFUtilities updateCatchTrialPC];
        }
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFMeanTargetMSKey]) {
        longValue = [task.defaults integerForKey:kGRFMeanTargetMSKey];
        [self.dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGRFStimDistributionKey] == kExponential) {
            [GRFUtilities updateCatchTrialPC];
        }
    }
    else if ([key isEqualTo:kGRFPreStimMaxMSKey]) {
        longValue = [task.defaults integerForKey:kGRFPreStimMaxMSKey];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGRFStimDistributionKey] == kUniform) {
            longValue = [task.defaults integerForKey:kGRFPreStimMinMSKey] + ([task.defaults integerForKey:kGRFPreStimMaxMSKey] -
                         [task.defaults integerForKey:kGRFPreStimMinMSKey]) / 2.0;
        }
        else {
            [GRFUtilities updateCatchTrialPC];
        }
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFPreStimMinMSKey]) {
        longValue = [task.defaults integerForKey:kGRFPreStimMinMSKey];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGRFStimDistributionKey] == kUniform) {
            longValue = [task.defaults integerForKey:kGRFPreStimMinMSKey] + ([task.defaults integerForKey:kGRFPreStimMaxMSKey] -
                         [task.defaults integerForKey:kGRFPreStimMinMSKey]) / 2.0;
        }
        else {
            [GRFUtilities updateCatchTrialPC];
        }
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFInterstimMSKey]) {
        longValue = [task.defaults integerForKey:kGRFInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        if ([task.defaults integerForKey:kGRFStimDistributionKey] == kExponential) {
            [GRFUtilities updateCatchTrialPC];
        }
        [GRFUtilities requestReset];
    }
    else if ([key isEqualTo:kGRFOrientationChangesKey] || [key isEqualTo:kGRFMaxDirChangeDegKey] ||
                [key isEqualTo:kGRFMinDirChangeDegKey] || [key isEqualTo:kGRFChangeScaleKey]) {
        [self updateChangeTable];
    }
    else if ([key isEqualTo:kGRFChangeArrayKey] || [key isEqualTo:kGRFStimRepsPerBlockKey]) {
        [GRFUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kGRFMappingBlocksKey]) {
        mappingBlockStatus.blockLimit = [task.defaults integerForKey:kGRFMappingBlocksKey];
        [self.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    }
    else if ([key isEqualTo:kGRFFixateMSKey]) {
        longValue = [task.defaults integerForKey:kGRFFixateMSKey];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kGRFMapStimContrastPCKey]) {
        [self.stimuli clearStimLists:&_trial];
    }
    else if ([key isEqualTo:kGRFHideTaskGaborKey]) {
        [task.defaults setBool:YES forKey:kGRFIncludeCatchTrialsinDoneListKey];
        [task.defaults setInteger:100 forKey:kGRFCatchTrialPCKey];
    }
    else if ([key isEqualTo:kGRFHideLeftKey]) {
        [task.defaults setBool:[task.defaults boolForKey:key] forKey:kGRFHideLeftDigitalKey];
    }
    else if ([key isEqualTo:kGRFHideRightKey]) {
        [task.defaults setBool:[task.defaults boolForKey:key] forKey:kGRFHideRightDigitalKey];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1024; //1024, 1280;
    displayMode.heightPix = 768; //768, 720;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 85;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kGRFTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [GRFUtilities postFileEvents];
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
// how often each change will be tested in the valid and invalid mode in each block

- (void)updateChangeTable;
{
    long index, changes, oldChanges;
    long changeScale;
    float minChange, maxChange;
    float logMinChange, logMaxChange;
    float newValue;
    NSMutableArray *changeArray;
    NSMutableDictionary *changeEntry;

    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.GRFChangeArray"];
    changeArray = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kGRFChangeArrayKey]];
    oldChanges = changeArray.count;
    changes = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFOrientationChangesKey];

    if (oldChanges > changes) {
        [changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
    }
    else if (changes > oldChanges) {
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                @10.0f, kGRFChangeKey,
                @1L, kGRFValidRepsKey,
                @0L, kGRFInvalidRepsKey,
                nil];
        for (index = oldChanges; index < changes; index++) {
            [changeArray addObject:changeEntry];
        }
    }
    changeScale = [[NSUserDefaults standardUserDefaults] integerForKey:kGRFChangeScaleKey];
    minChange = [[NSUserDefaults standardUserDefaults] floatForKey:kGRFMinDirChangeDegKey];
    maxChange = [[NSUserDefaults standardUserDefaults] floatForKey:kGRFMaxDirChangeDegKey];
    logMinChange = log(minChange);
    logMaxChange = log(maxChange);
    for (index = 0; index < changes; index++) {
        if (changes <= 1) {
            newValue = minChange;
        }
        else if (changeScale == kLogarithmic) {
            newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
        }
        else {
            newValue = minChange + index * (maxChange - minChange) / (changes - 1);
        }
        changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:changeArray[index]];
        changeEntry[kGRFChangeKey] = @(newValue);
        changeArray[index] = changeEntry;
    }

    [[NSUserDefaults standardUserDefaults] setObject:changeArray forKey:kGRFChangeArrayKey];
    [GRFUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [GRFUtilities requestReset];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.GRFChangeArray"
                options:NSKeyValueObservingOptionNew context:nil];

}

@end
