//
// GaborARFMap.m
// GaborARFMap
//
// Copyright 2006-2026. All rights reserved.
//

#import "GARF.h"
#import "GaborARFMap.h"
#import "GARFSummaryController.h"
#import "GARFBehaviorController.h"
#import "GARFSpikeController.h"
#import "GARFUtilities.h"
#import "GARFStimuli.h"
#import "GARFMapStimTable.h"
#import <Lablib/LLEyeXYController.h>
#import <Lablib/LLFactorToOctaveStepTransformer.h>
#import <Lablib/LLSystemUtil.h>
//#import <Lablib/LLSummaryController.h>

#define keys @[kGARFStimTableCountsKey, kGARFStimTablesKey, kGARFStimDurationMSKey, \
    kGARFMapStimDurationMSKey, kGARFMapInterstimDurationMSKey,kGARFInterstimMSKey, kGARFOrientationChangesKey,\
    kGARFMappingBlocksKey, kGARFMinDirChangeDegKey, kGARFMaxDirChangeDegKey, kGARFStimRepsPerBlockKey, kGARFPreStimMinMSKey,\
    kGARFPreStimMaxMSKey, kGARFChangeArrayKey, kGARFChangeScaleKey, kGARFMeanTargetMSKey, kGARFFixateMSKey,\
    kGARFMapStimRadiusSigmaRatioKey, kGARFHideTaskGaborKey, kGARFHideLeftKey, kGARFHideRightKey, \
    kGARFSpike0StimKey, kGARFSpike1StimKey, \
    kGARFMapToneDurationMSKey, kGARFMapToneDelayMSKey]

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
    {"long",    "toneIntensity", 1, offsetof(StimDesc, toneIntensity)},
    {"long",    "toneIntensityIndex", 1, offsetof(StimDesc, toneIntensityIndex)},
    {"long",    "toneDurationMS", 1, offsetof(StimDesc, toneDurationMS)},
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
    {"struct",  "toneIntenity", 1, offsetof(MapSettings, toneIntensity), sizeof(MapParams), mapParamsDef},
    {"struct",  "laserIntenity", 1, offsetof(MapSettings, laserIntensity), sizeof(MapParams), mapParamsDef},
    {nil}};
 
EventDefinition GARFEvents[] = {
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
    {"mapToneDelayMS",          sizeof(long),               {"long"}},   // for auditoty stimulus
    {"mapToneDurationMS",       sizeof(long),               {"long"}},   // for auditoty stimulus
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
    {"toneOn",              0,                      {"no data"}},
    {"numMap0Stim",         sizeof(long),           {"long"}},
    {"numMap1Stim",         sizeof(long),           {"long"}},
    {"taskMode",            sizeof(long),           {"long"}},
    {"reset",               sizeof(long),           {"long"}},
    {"stopDataCollection",    0,                       {"no data"}},
};

long                argRand;
BlockStatus         blockStatus;
MappingBlockStatus  mappingBlockStatus;
BOOL                resetFlag;
LLTaskPlugIn        *task = nil;

@interface GaborARFMap()

@property (strong) NSArray *observerKeyArray;

@end

@implementation GaborARFMap
{
    LLEyeXYController   *eyeXYController;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    [super activate];
    self.stimuli = [[GARFStimuli alloc] init]; // Erase the stimulus display
    
    // Make sure that the task status is in the right state
    
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];

    _mapStimTable0 = [[GARFMapStimTable alloc] initWithIndex:0];
    _mapStimTable1 = [[GARFMapStimTable alloc] initWithIndex:1];

    // Create on-line display windows

    [self.controlPanel.window setFrameUsingName:@"GARFControlPanel"];
    [self.controlPanel.window orderFront:self];
    self.controlPanel.window.title = [NSString stringWithFormat:@"GaborARFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];

    behaviorController = [[GARFBehaviorController alloc] init];
    [self.dataDoc addObserver:behaviorController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];

    spikeController = [[GARFSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];
    _respWindow = [[LLEyeWindow alloc] init];
    _respWindow.color = [NSColor colorWithDeviceRed:0.25 green:0.85 blue:0.50 alpha:1.0];
    _respWindow.index = 0;
    [eyeXYController addEyeWindow:_respWindow];
    summaryController = [[GARFSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:GARFEvents count:(sizeof(GARFEvents) / sizeof(EventDefinition))];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    [GARFUtilities updateBlockStatus];
    [GARFUtilities postFileEvents];
    long longValue = 0;
    [self.dataDoc putEvent:@"reset" withData:&longValue];
    [self.digitalOut outputEventName:@"reset" withData:longValue];
    // We need to specify NSRunLoopCommonModes to prevent dataCollect from being blocked by menu access, etc.
    self.collectorTimer = [NSTimer timerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [[NSRunLoop mainRunLoop] addTimer:self.collectorTimer forMode:NSRunLoopCommonModes];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
    [matlabController activate:self];
    [matlabController doDParams];
}

- (void)dataCollect:(NSTimer *)timer;
{
    [self.behaveMonitor update];
    NSData *data = [self.dataController dataOfType:@"spike0"];
    if (data != nil) {
        [self postSpikeData:data channel:0];
        long numSpikes = data.length / sizeof(short);
        short *spikePtr = (short *)data.bytes;
        for (long spikeIndex = 0; spikeIndex < numSpikes; spikeIndex++) {
            long spikeTimestamp = *spikePtr++;
            [self.dataDoc putEvent:@"spike0" withData:(Ptr)&spikeTimestamp];
        }
    }
}

// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    
    [matlabController deactivate];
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
    [self.controlPanel.window saveFrameUsingName:@"GARFControlPanel"];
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
    matlabController  = nil;
    self.controlPanel = nil;
}

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doReset:(id)sender;
{
    [GARFUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[GARFStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"GaborARFMap: %@",
                                      [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [GARFUtilities postFileEvents];
}

- (IBAction)doTaskGaborSettings:(id)sender;
{
    [self.stimuli doGabor0Settings];
}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"GARF"])) {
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
    [NSValueTransformer setValueTransformer:[[GARFRoundToStimCycle alloc] init]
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

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"GaborARFMap" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    
// Initialize other task objects

    self.stateSystem = [[GARFStateSystem alloc] init];
    long subjN = rand();
    matlabController = [[GARFMatlabController alloc] initWithMatFile:@"GARFMatlab" subjectNumber:subjN];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"GARFControlPanel";
    [self.controlPanel.window setFrameUsingName:@"GARFControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"GaborARFMap", @"GaborARFMap")];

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
    if ([key isEqualTo:kGARFStimTablesKey] || [key isEqualTo:kGARFStimTableCountsKey]) {
        [self.mapStimTable0 updateBlockParameters];
        settings = [self.mapStimTable0 mapSettings];
        [self.dataDoc putEvent:@"map0Settings" withData:&settings];
        [self.mapStimTable1 updateBlockParameters];
        settings = [self.mapStimTable1 mapSettings];
        [self.dataDoc putEvent:@"map1Settings" withData:&settings];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFSpike0StimKey]) {
        longValue = [task.defaults integerForKey:kGARFSpike0StimKey];
        [self.dataDoc putEvent:@"spike0Stim" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFSpike1StimKey]) {
        longValue = [task.defaults integerForKey:kGARFSpike1StimKey];
        [self.dataDoc putEvent:@"spike1Stim" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFMapStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGARFMapStimDurationMSKey];
        [self.dataDoc putEvent:@"mapStimDurationMS" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFMapInterstimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGARFMapInterstimDurationMSKey];
        [self.dataDoc putEvent:@"mapInterstimDurationMS" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFMapToneDelayMSKey]) {
        longValue = [task.defaults integerForKey:kGARFMapToneDelayMSKey];
        [self.dataDoc putEvent:@"mapToneDelayMS" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFMapToneDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGARFMapToneDurationMSKey];
        [self.dataDoc putEvent:@"mapToneDurationMS" withData:&longValue];
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFStimDurationMSKey]) {
        longValue = [task.defaults integerForKey:kGARFStimDurationMSKey];
        [self.dataDoc putEvent:@"stimDurationMS" withData:&longValue];
        if ([task.defaults integerForKey:kGARFStimDistributionKey] == kExponential) {
            [GARFUtilities updateCatchTrialPC];
        }
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFMeanTargetMSKey]) {
        longValue = [task.defaults integerForKey:kGARFMeanTargetMSKey];
        [self.dataDoc putEvent:@"meanTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGARFStimDistributionKey] == kExponential) {
            [GARFUtilities updateCatchTrialPC];
        }
    }
    else if ([key isEqualTo:kGARFPreStimMaxMSKey]) {
        longValue = [task.defaults integerForKey:kGARFPreStimMaxMSKey];
        [self.dataDoc putEvent:@"maxTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGARFStimDistributionKey] == kUniform) {
            longValue = [task.defaults integerForKey:kGARFPreStimMinMSKey] + ([task.defaults integerForKey:kGARFPreStimMaxMSKey] -
                         [task.defaults integerForKey:kGARFPreStimMinMSKey]) / 2.0;
        }
        else {
            [GARFUtilities updateCatchTrialPC];
        }
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFPreStimMinMSKey]) {
        longValue = [task.defaults integerForKey:kGARFPreStimMinMSKey];
        [self.dataDoc putEvent:@"minTargetTimeMS" withData:&longValue];
        if ([task.defaults integerForKey:kGARFStimDistributionKey] == kUniform) {
            longValue = [task.defaults integerForKey:kGARFPreStimMinMSKey] + ([task.defaults integerForKey:kGARFPreStimMaxMSKey] -
                         [task.defaults integerForKey:kGARFPreStimMinMSKey]) / 2.0;
        }
        else {
            [GARFUtilities updateCatchTrialPC];
        }
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFInterstimMSKey]) {
        longValue = [task.defaults integerForKey:kGARFInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
        if ([task.defaults integerForKey:kGARFStimDistributionKey] == kExponential) {
            [GARFUtilities updateCatchTrialPC];
        }
        [GARFUtilities requestReset];
    }
    else if ([key isEqualTo:kGARFOrientationChangesKey] || [key isEqualTo:kGARFMaxDirChangeDegKey] ||
                [key isEqualTo:kGARFMinDirChangeDegKey] || [key isEqualTo:kGARFChangeScaleKey]) {
        [self updateChangeTable];
    }
    else if ([key isEqualTo:kGARFChangeArrayKey] || [key isEqualTo:kGARFStimRepsPerBlockKey]) {
        [GARFUtilities updateBlockStatus];        
        [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    }
    else if ([key isEqualTo:kGARFMappingBlocksKey]) {
        mappingBlockStatus.blockLimit = [task.defaults integerForKey:kGARFMappingBlocksKey];
        [self.dataDoc putEvent:@"mappingBlockStatus" withData:&mappingBlockStatus];
    }
    else if ([key isEqualTo:kGARFFixateMSKey]) {
        longValue = [task.defaults integerForKey:kGARFFixateMSKey];
        [self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kGARFMapStimContrastPCKey]) {
        [self.stimuli clearStimLists:&_trial];
    }
    else if ([key isEqualTo:kGARFHideTaskGaborKey]) {
        [task.defaults setBool:YES forKey:kGARFIncludeCatchTrialsinDoneListKey];
        [task.defaults setInteger:100 forKey:kGARFCatchTrialPCKey];
    }
    else if ([key isEqualTo:kGARFHideLeftKey]) {
        [task.defaults setBool:[task.defaults boolForKey:key] forKey:kGARFHideLeftDigitalKey];
    }
    else if ([key isEqualTo:kGARFHideRightKey]) {
        [task.defaults setBool:[task.defaults boolForKey:key] forKey:kGARFHideRightDigitalKey];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
//    displayMode.widthPix = 1024; //1024, 1280;
//    displayMode.heightPix = 768; //768, 720;
//    displayMode.pixelBits = 32;
//    displayMode.frameRateHz = 85;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kGARFTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [GARFUtilities postFileEvents];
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

    [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.GARFChangeArray"];
    changeArray = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kGARFChangeArrayKey]];
    oldChanges = changeArray.count;
    changes = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFOrientationChangesKey];

    if (oldChanges > changes) {
        [changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
    }
    else if (changes > oldChanges) {
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                @10.0f, kGARFChangeKey,
                @1L, kGARFValidRepsKey,
                @0L, kGARFInvalidRepsKey,
                nil];
        for (index = oldChanges; index < changes; index++) {
            [changeArray addObject:changeEntry];
        }
    }
    changeScale = [[NSUserDefaults standardUserDefaults] integerForKey:kGARFChangeScaleKey];
    minChange = [[NSUserDefaults standardUserDefaults] floatForKey:kGARFMinDirChangeDegKey];
    maxChange = [[NSUserDefaults standardUserDefaults] floatForKey:kGARFMaxDirChangeDegKey];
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
        changeEntry[kGARFChangeKey] = @(newValue);
        changeArray[index] = changeEntry;
    }

    [[NSUserDefaults standardUserDefaults] setObject:changeArray forKey:kGARFChangeArrayKey];
    [GARFUtilities updateBlockStatus];
    [self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [GARFUtilities requestReset];
    [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.GARFChangeArray"
                options:NSKeyValueObservingOptionNew context:nil];

}

@end
