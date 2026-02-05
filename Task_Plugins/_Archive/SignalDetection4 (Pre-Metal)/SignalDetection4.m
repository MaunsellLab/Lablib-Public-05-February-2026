//
//  SignalDetection4.m
//  SignalDetection4
//
//  Copyright 2006-2020 All rights reserved.
//

#import "SDS.h"
#import "SignalDetection4.h"
#import "SDSSummaryController.h"
#import "SDSSignalController.h"
#import "SDSSpikeController.h"
#import "SDSXTController.h"
#import "SDSUtilities.h"
#import <LablibITC18/LLITC18PulseTrainDevice.h>

#define        kRewardBit                0x0001

// Behavioral parameters

//NSString *SDSAcquireMSKey = @"SDSAcquireMS";
//NSString *SDSBreakPunishMSKey = @"SDSBreakPunishMS";
//NSString *SDSCountFAKey = @"SDSCountFA";
//NSString *SDSCueMSKey = @"SDSCueMS";
//NSString *SDSDoRWLossSoundsKey = @"SDSDoRWLossSounds";
//NSString *SDSDoSoundsKey = @"SDSDoSounds";
//NSString *SDSDoSideKey = @"SDSDoSide";
//NSString *SDSEyeToUseKey = @"SDSEyeToUse";
//NSString *SDSFixateKey = @"SDSFixate";
//NSString *SDSFixGraceMSKey = @"SDSFixGraceMS";
//NSString *SDSFixJitterPCKey = @"SDSFixJitterPC";
//NSString *SDSFixOffDelayMSKey = @"SDSFixOffDelayMS";
//NSString *SDSFixOffDelayJitterPCKey = @"SDSFixOffDelayJitterPC";
//NSString *SDSFixWindowWidthDegKey = @"SDSFixWindowWidthDeg";
//NSString *SDSIntertrialMSKey = @"SDSIntertrialMS";
//NSString *SDSIntertrialJitterPCKey = @"SDSIntertrialJitterPC";
//NSString *SDSInvalidFAPunishMSKey = @"SDSInvalidFAPunishMS";
//NSString *SDSInvalidMissPunishMSKey = @"SDSInvalidMissPunishMS";
//NSString *SDSInvalidRewardAdjustmentMSKey = @"SDSInvalidRewardAdjustmentMS";
//NSString *SDSLeftRewardPCKey = @"SDSLeftRewardPC";
//NSString *SDSMatchRewardMSKey = @"SDSMatchRewardMS";
//NSString *SDSNontargetContrastPCKey = @"SDSNontargetContrastPC";
//NSString *SDSRandomTargetSpotsKey = @"SDSRandomTargetSpots";
//NSString *SDSRedoIncompValidMatchKey = @"SDSRedoIncompValidMatch";
//NSString *SDSRedoIncompValidNonmatchKey = @"SDSRedoIncompValidNonmatch";
//NSString *SDSRedoIncompInvalidMatchKey = @"SDSRedoIncompInvalidMatch";
//NSString *SDSRedoIncompInvalidNonmatchKey = @"SDSRedoIncompInvalidNonmatch";
//NSString *SDSRespSpotSizeDegKey = @"SDSRespSpotSizeDeg";
//NSString *SDSRespWindowWidthDegKey = @"SDSRespWindowWidthDeg";
//NSString *SDSRewardInvalidCRMSKey = @"SDSRewardInvalidCRMS";
//NSString *SDSRewardInvalidHitMSKey = @"SDSRewardInvalidHitMS";
//NSString *SDSRewardValidCRMSKey = @"SDSRewardValidCRMS";
//NSString *SDSRewardValidHitMSKey = @"SDSRewardValidHitMS";
//NSString *SDSHighEffortRewardInvalidCRMSKey = @"SDSHighEffortRewardInvalidCRMS";
//NSString *SDSHighEffortRewardInvalidHitMSKey = @"SDSHighEffortRewardInvalidHitMS";
//NSString *SDSHighEffortRewardValidCRMSKey = @"SDSHighEffortRewardValidCRMS";
//NSString *SDSHighEffortRewardValidHitMSKey = @"SDSHighEffortRewardValidHitMS";
//NSString *SDSLowEffortRewardInvalidCRMSKey = @"SDSLowEffortRewardInvalidCRMS";
//NSString *SDSLowEffortRewardInvalidHitMSKey = @"SDSLowEffortRewardInvalidHitMS";
//NSString *SDSLowEffortRewardValidCRMSKey = @"SDSLowEffortRewardValidCRMS";
//NSString *SDSLowEffortRewardValidHitMSKey = @"SDSLowEffortRewardValidHitMS";
//NSString *SDSSaccadeTimeMSKey = @"SDSSaccadeTimeMS";
//NSString *SDSSpeakRewardKey = @"SDSSpeakReward";
//NSString *SDSTargetSpotDelayMSKey = @"SDSTargetSpotDelayMS";
//NSString *SDSTargetSpotDelayJitterPCKey = @"SDSTargetSpotDelayJitterPC";
#define kSDSTaskStatusKey   @"SDSTaskStatus"
//NSString *SDSTooFastMSKey = @"SDSTooFastMS";
//NSString *SDSTrialsToBonusKey = @"SDSTrialsToBonus";
//NSString *SDSValidFAPunishMSKey = @"SDSValidFAPunishMS";
//NSString *SDSValidMissPunishMSKey = @"SDSValidMissPunishMS";
//NSString *SDSValidRewardAdjustmentMSKey = @"SDSValidRewardAdjustmentMS";
////Temporary**
//NSString *SDSRewardValidMissMSKey = @"SDSRewardValidMissMS";
//NSString *SDSRewardValidFAMSKey = @"SDSRewardValidFAMS";
//NSString *SDSRewardInvalidMissMSKey = @"SDSRewardInvalidMissMS";
//NSString *SDSRewardInvalidFAMSKey = @"SDSRewardInvalidFAMS";
//NSString *SDSHighEffortRewardValidMissMSKey = @"SDSHighEffortRewardValidMissMS";
//NSString *SDSHighEffortRewardValidFAMSKey = @"SDSHighEffortRewardValidFAMS";
//NSString *SDSHighEffortRewardInvalidMissMSKey = @"SDSHighEffortRewardInvalidMissMS";
//NSString *SDSHighEffortRewardInvalidFAMSKey = @"SDSHighEffortRewardInvalidFAMS";
//NSString *SDSLowEffortRewardValidMissMSKey = @"SDSLowEffortRewardValidMissMS";
//NSString *SDSLowEffortRewardValidFAMSKey = @"SDSLowEffortRewardValidFAMS";
//NSString *SDSLowEffortRewardInvalidMissMSKey = @"SDSLowEffortRewardInvalidMissMS";
//NSString *SDSLowEffortRewardInvalidFAMSKey = @"SDSLowEffortRewardInvalidFAMS";
//
//
//NSString *SDSHighEffortRewardJitterKey = @"SDSHighEffortRewardJitter";
//NSString *SDSLowEffortRewardJitterKey = @"SDSLowEffortRewardJitter";
//NSString *SDSRewardJitterKey = @"SDSRewardJitter";

#define keys    @[kSDSBlockLimitKey, kSDSRespTimeMSKey, kSDSSampleMSKey, kSDSTestMSKey,kSDSInterstimMSKey, \
    kSDSFixateMSKey, kSDSTargetCueAlphaKey, kSDSChangeArrayKey, kSDSOrientationChangesKey, \
    kSDSMinDirChangeDegKey, kSDSMaxDirChangeDegKey, kSDSChangeScaleKey,kSDSAttentionTypeKey]

NSString *keyPaths[] = {@"values.SDSBlockLimit", @"values.SDSRespTimeMS", @"values.SDSSampleMS", @"values.SDSTestMS",
                    @"values.SDSInterstimMS", @"values.SDSFixateMS", @"values.SDSTargetSpotAlpha",
                    @"values.SDSChangeArray", @"values.SDSOrientationChanges",@"values.SDSMinDirChangeDeg",
                    @"values.SDSMaxDirChangeDeg", @"values.SDSChangeScale",@"values.SDSAttentionType",
                    nil};

EventDataDef gaborStructDef[] = kLLGaborEventDesc;
EventDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

EventDataDef blockStatusDef[] = {
    {"long",    "numOri", 1, offsetof(BlockStatus, numOri)},
    {"float",   "orientationsDeg", kMaxOriChanges, offsetof(BlockStatus, orientationsDeg)},
    {"long",    "validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
    {"long",    "validStimReps", kMaxOriChanges, offsetof(BlockStatus, validStimReps)},
    {"long",    "invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
    {"long",    "invalidStimReps", kMaxOriChanges, offsetof(BlockStatus, invalidStimReps)},
    {"long",    "repsPerSide", 1, offsetof(BlockStatus, repsPerSide)},
    {"long",    "validRepsRemaining",  2 * kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
    {"long",    "validStimRepsRemaining",  2 * kMaxOriChanges, offsetof(BlockStatus, validStimRepsRemaining)},
    {"long",    "invalidRepsRemaining", 2 * kMaxOriChanges, offsetof(BlockStatus, invalidRepsRemaining)},
    {"long",    "invalidStimRepsRemaining", 2 * kMaxOriChanges, offsetof(BlockStatus, invalidStimRepsRemaining)},
    {"long",    "validInstructTrials", 1, offsetof(BlockStatus, validInstructTrials)},
    {"long",    "invalidInstructTrials", 1, offsetof(BlockStatus, invalidInstructTrials)},
    {"long",    "validInstructDone", 1, offsetof(BlockStatus, validInstructDone)},
    {"long",    "invalidInstructDone", 1, offsetof(BlockStatus, invalidInstructDone)},
    {"long",    "validDecoyTrials", 1, offsetof(BlockStatus, validDecoyTrials)},
    {"long",    "invalidDecoyTrials", 1, offsetof(BlockStatus, invalidDecoyTrials)},
    {"long",    "validDecoyDone", 1, offsetof(BlockStatus, validDecoyDone)},
    {"long",    "invalidDecoyDone", 1, offsetof(BlockStatus, invalidDecoyDone)},
    {"long",    "sidesDone", 1, offsetof(BlockStatus, sidesDone)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
//    {"float",    "invalidChangeDeg", 1, offsetof(BlockStatus, invalidChangeDeg)},

    {nil}};

EventDataDef stimDescDef[] = {
    {"long",    "stimType", 1, offsetof(StimDesc, stimType)},
    {"long",    "stimFrames", 1, offsetof(StimDesc, stimFrames)},
    {"long",    "gaborStartFrame", 1, offsetof(StimDesc, gaborStartFrame)},
    {"long",    "gaborEndFrame", 1, offsetof(StimDesc, gaborEndFrame)},
    {"boolean", "doLaser", 1, offsetof(StimDesc, doLaser)},
    {"long",    "laserStartFrame", 1, offsetof(StimDesc, laserStartFrame)},
    {"long",    "laserGateMS", 1, offsetof(StimDesc, laserGateMS)},
    {"long",    "stimEndFrame", 1, offsetof(StimDesc, stimEndFrame)},
    {"float",   "contrastPC", 2, offsetof(StimDesc, contrastPC)},
    {"float",   "directionDeg", 2, offsetof(StimDesc, directionDeg)},
    {"boolean", "isTarget", 1, offsetof(StimDesc, isTarget)},
    {nil}};

EventDataDef trialSideDef[] = {
    {"long",    "oriIndices", kStimTypes, offsetof(TrialSide, oriIndices)},
    {"float",    "oriDegs", kStimTypes, offsetof(TrialSide, oriDegs)},
    {"float",    "oriChangeDeg", 1, offsetof(TrialSide, oriChangeDeg)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean",    "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"boolean",    "validTrial", 1, offsetof(TrialDesc, validTrial)},
    {"boolean",    "decoyTrial", 1, offsetof(TrialDesc, decoyTrial)},
    {"boolean",    "nonTargetTrial", 1, offsetof(TrialDesc, nonTargetTrial)},
    {"boolean",    "stimTrial", 1, offsetof(TrialDesc, stimTrial)},
    {"boolean",    "toBeRedone", 1, offsetof(TrialDesc, toBeRedone)},
    {"long",       "rewardMS", 1, offsetof(TrialDesc, rewardMS)},
    {"long",       "attendLoc", 1, offsetof(TrialDesc, attendLoc)},
    {"long",       "correctLoc", 1, offsetof(TrialDesc, correctLoc)},
    {"struct",     "trialSide", kLocations, offsetof(TrialDesc, trialSide), sizeof(TrialSide), trialSideDef},
    //Temporary*SG
    {"long",       "attentionType", 1, offsetof(TrialDesc, attentionType)},
    {nil}};

EventDataDef behaviorSettingDef[] = {
    {"long",    "blocks", 1, offsetof(BehaviorSetting, blocks)},
    {"long",    "intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {"long",    "intertrialJitterPC", 1, offsetof(BehaviorSetting, intertrialJitterPC)},
    {"long",    "acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
    {"long",    "fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
    {"long",    "fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
    {"long",    "fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
    {"long",    "responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
    {"long",    "tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
    {"long",    "minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {nil}};

EventDataDef stimSettingDef[] = {
    {"long",    "sampleMS", 1, offsetof(StimSetting, sampleMS)},
    {"long",    "testMS", 1, offsetof(StimSetting, testMS)},
    {"long",    "interstimMS", 1, offsetof(StimSetting, interstimMS)},
    {"long",    "targetSpotDelayMS", 1, offsetof(StimSetting, targetSpotDelayMS)},
    {"long",    "targetSpotDelayJitterPC", 1, offsetof(StimSetting, targetSpotDelayJitterPC)},
    {"long",    "fixOffDelayMS", 1, offsetof(StimSetting, fixOffDelayMS)},
    {"long",    "fixOffDelayJitterPC", 1, offsetof(StimSetting, fixOffDelayJitterPC)},
    {"long",    "stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
    {"long",    "interstimJitterPC", 1, offsetof(StimSetting, interstimJitterPC)},
    {"float",   "stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
    {"float",   "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",   "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",   "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",   "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"short",   "numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
    {"long",    "changeScale", 1, offsetof(StimSetting, changeScale)},
    {"long",    "orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
    {"float",   "maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
    {"float",   "minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
    {"float",   "wrongTargetAlpha", 1, offsetof(StimSetting, wrongTargetAlpha)},
    {"float",   "nonTargetCueAlpha", 1, offsetof(StimSetting, nonTargetCueAlpha)},
    {"float",   "targetCueAlpha", 1, offsetof(StimSetting, targetCueAlpha)},
    {nil}};

EventDataDef pulseTrainDataDef[] = {
    {"long",    "pulseType", 1, offsetof(PulseTrainData, pulseType)},
    {"float",   "amplitude", 1, offsetof(PulseTrainData, amplitude)},
    {"long",    "DAChannel", 1, offsetof(PulseTrainData, DAChannel)},
    {"boolean", "doPulseMarkers", 1, offsetof(PulseTrainData, doPulseMarkers)},
    {"boolean", "doGate", 1, offsetof(PulseTrainData, doGate)},
    {"long",    "durationMS", 1, offsetof(PulseTrainData, durationMS)},
    {"float",   "frequencyHZ", 1, offsetof(PulseTrainData, frequencyHZ)},
    {"float",   "fullRangeV", 1, offsetof(PulseTrainData, fullRangeV)},
    {"long",    "gateBit", 1, offsetof(PulseTrainData, gateBit)},
    {"long",    "gatePorchMS", 1, offsetof(PulseTrainData, gatePorchMS)},
    {"boolean", "pulseBiphasic", 1, offsetof(PulseTrainData, pulseBiphasic)},
    {"long",    "pulseMarkerBit", 1, offsetof(PulseTrainData, pulseMarkerBit)},
    {"long",    "pulseWidthUS", 1, offsetof(PulseTrainData, pulseWidthUS)},
    {"float",   "UAPerV", 1, offsetof(PulseTrainData, UAPerV)},
    {nil}};

DataAssignment eyeRXDataAssignment = {"eyeRXData",     "Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {"eyeRYData",     "Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {"eyeRPData",     "Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {"eyeLXData",     "Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {"eyeLYData",     "Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {"eyeLPData",     "Synthetic", 7, 5.0};
DataAssignment spikeDataAssignment = {"spikeData",     "Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {"VBLData",       "Synthetic", 1, 1};
EventDefinition SDSEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
    {"gabor0",                sizeof(Gabor),            {"struct", "gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"gabor1",                sizeof(Gabor),            {"struct", "gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting",    sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"stimSetting",        sizeof(StimSetting),    {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"pulseTrainData",     sizeof(PulseTrainData), {"struct", "pulseTrainData", 1, 0, sizeof(PulseTrainData), pulseTrainDataDef}},
    {"eccentricityDeg",    sizeof(float),            {"float"}},
    {"polarAngleDeg",        sizeof(float),            {"float"}},
// timing parameters
    {"sampleMS",           sizeof(long),            {"long"}},
    {"testMS",             sizeof(long),            {"long"}},
    {"interstimMS",        sizeof(long),            {"long"}},
    {"responseTimeMS",        sizeof(long),            {"long"}},
    {"fixateMS",            sizeof(long),            {"long"}},
    {"tooFastTimeMS",        sizeof(long),            {"long"}},
    {"blockStatus",        sizeof(BlockStatus),    {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

// declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
//    {"responseWindow",        sizeof(FixWindowData),    {"struct", "responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
    {"targetWindow",        sizeof(FixWindowData),    {"struct", "targetWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},
    {"nonTargetWindow",    sizeof(FixWindowData),    {"struct", "nonTargetWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},

// marking the course of each trial
    {"stimulus",            sizeof(StimDesc),        {"struct", "stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {"pulseTrainOn",       0,                        {"no data"}},
    {"stimulusOffTime",    0,                        {"no data"}},
    {"stimulusOnTime",     0,                        {"no data"}},
    {"postSample",         0,                        {"no data"}},
    {"targetSpots",        0,                        {"no data"}},
    {"react",              0,                        {"no data"}},
    {"saccade",            0,                        {"no data"}},
    {"tooFast",            0,                        {"no data"}},
    {"juiceOn",            0,                        {"no data"}},
    {"fixGrace",           0,                        {"no data"}},
    {"signalDetectResult", sizeof(long),             {"long"}},

    {"taskMode",             sizeof(long),            {"long"}},
    {"reset",                 sizeof(long),            {"long"}},
    {"deliveredRewardMS",     sizeof(long),            {"long"}}, //reward delivered
    {"targetSpotDelayMS",     sizeof(long),            {"long"}}, //targetSpotDelayMS
    {"fixOffDelayMS",         sizeof(long),            {"long"}}, //fixOff delayMS
};

long                    argRand;
long                    attendLoc = 0;
BlockStatus             IDBlockStatus = {};
BOOL                    brokeDuringStim = NO;
short                   keyCode = -1;
BOOL                    resetFlag;
SignalDetection4        *task = nil;
LLScheduleController    *scheduler = nil;
LLITC18PulseTrainDevice *stimTrainDevice;             // Device for laser stimulation
long                    trialCounter;

@implementation SignalDetection4

@synthesize laserCalibrator;

+ (NSInteger)version;
{
    return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
    long longValue;
    NSMenu *mainMenu;
    
    if (self.active) {
        return;
    }
    [self.settingsController loadSettings];
    [self.settingsController registerDefaults];

// Insert Actions and Settings menus into menu bar
     
    mainMenu = NSApp.mainMenu;
    [mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    [mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
    
// Erase the stimulus display

    self.stimuli = [[SDSStimuli alloc] init];

    stimTrainDevice = [[LLITC18PulseTrainDevice alloc]
                       initWithDataDevice:[task.self.dataController deviceWithName:@"ITC-18 1"]];

// Create on-line display windows
    
    [self.controlPanel.window setFrameUsingName:@"SDSControlPanel"];
    [self.controlPanel.window orderFront:self];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(doControls:) name:nil
                                                                                object:self.controlPanel];
    
    signalController = [[SDSSignalController alloc] init];
    [self.dataDoc addObserver:signalController];
    
    spikeController = [[SDSSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[SDSEyeXYController alloc] init];
    [self.dataDoc addObserver:eyeXYController];

    summaryController = [[SDSSummaryController alloc] init];
    [self.dataDoc addObserver:summaryController];
 
    xtController = [[SDSXTController alloc] init];
    [self.dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:SDSEvents count:(sizeof(SDSEvents) / sizeof(EventDefinition))];
    [SDSUtilities announceEvents];
    longValue = 0;
    [task.self.dataDoc putEvent:@"reset" withData:&longValue];
    
    // Set up to respond to changes to the values

    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
//    [self.observerKeys addObserver:self forKeys:observerKeys];

// Set up the data collector to handle our data types

    [self.dataController assignSampleData:eyeRXDataAssignment];
    [self.dataController assignSampleData:eyeRYDataAssignment];
    [self.dataController assignSampleData:eyeRPDataAssignment];
    [self.dataController assignSampleData:eyeLXDataAssignment];
    [self.dataController assignSampleData:eyeLYDataAssignment];
    [self.dataController assignSampleData:eyeLPDataAssignment];
    [self.dataController assignTimestampData:spikeDataAssignment];
    [self.dataController assignTimestampData:VBLDataAssignment];
    [self.dataController assignDigitalInputDevice:@"Synthetic"];
    [self.dataController assignDigitalOutputDevice:@"Synthetic"];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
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
    NSData *data;
    NSPoint newEyeDeg;
    float eyeFilter = [[NSUserDefaults standardUserDefaults] floatForKey:@"SDSEyeFilter"];
    
    if ((data = [self.dataController dataOfType:@"eyeLXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeLYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kLeftEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        newEyeDeg = [task.eyeCalibrator degPointFromUnitPoint:currentEyesUnits[kLeftEye] forEye:kLeftEye];
        self.currentEyesDeg[kLeftEye].x = newEyeDeg.x * eyeFilter + self.currentEyesDeg[kLeftEye].x * (1 - eyeFilter);
        self.currentEyesDeg[kLeftEye].y = newEyeDeg.y * eyeFilter + self.currentEyesDeg[kLeftEye].y * (1 - eyeFilter);
    }
    if ((data = [self.dataController dataOfType:@"eyeLPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeLPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"eyeRXData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRXData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].x = *(short *)(data.bytes + data.length - sizeof(short));
    }
    if ((data = [self.dataController dataOfType:@"eyeRYData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRYData" withData:(Ptr)data.bytes lengthBytes:data.length];
        currentEyesUnits[kRightEye].y = *(short *)(data.bytes + data.length - sizeof(short));
        newEyeDeg = [task.eyeCalibrator degPointFromUnitPoint:currentEyesUnits[kRightEye] forEye:kRightEye];
        self.currentEyesDeg[kRightEye].x = newEyeDeg.x * eyeFilter + self.currentEyesDeg[kRightEye].x * (1 - eyeFilter);
        self.currentEyesDeg[kRightEye].y = newEyeDeg.y * eyeFilter + self.currentEyesDeg[kRightEye].y * (1 - eyeFilter);
    }
    if ((data = [self.dataController dataOfType:@"eyeRPData"]) != nil) {
        [self.dataDoc putEvent:@"eyeRPData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"VBLData"]) != nil) {
        [self.dataDoc putEvent:@"VBLData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
    if ((data = [self.dataController dataOfType:@"spikeData"]) != nil) {
        [self.dataDoc putEvent:@"spikeData" withData:(Ptr)data.bytes lengthBytes:data.length];
    }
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
    [stimTrainDevice close];                        // note -- this closes the LLStimTrainDevice only, not its LLITC18DataDevice.

    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [[NSNotificationCenter defaultCenter] removeObserver:self];

    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:signalController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc removeObserver:xtController];
    [self.dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
     
    [NSApp.mainMenu removeItem:settingsMenuItem];
    [NSApp.mainMenu removeItem:actionsMenuItem];

// Release all the display windows

    [signalController close];
    signalController = nil;
    [spikeController close];
    spikeController = nil;
    [eyeXYController deactivate];            // requires a special call
    eyeXYController = nil;
    [summaryController close];
    summaryController = nil;
    [xtController close];
    xtController = nil;
    [self.controlPanel.window saveFrameUsingName:@"SDSControlPanel"];
    [self.controlPanel.window close];

    [self.stimuli unbindStimuli];           // force an immediate unbinding of stimuli (release is deferred)
    self.stimuli = nil;                     //   and we need the release before we extractSettings
    [self.settingsController extractSettings];

    self.active = NO;
}

- (void)dealloc;
{
//    long index;
 
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    self.controlPanel = nil;
    self.settingsController = nil;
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

- (IBAction)doFixSettings:(id)sender;
{
    [self.stimuli doFixSettings];
}

- (IBAction)doCueSettings:(id)sender;
{
    [self.stimuli doCueSettings];
}
- (IBAction)doGabor0Settings:(id)sender;
{
    [self.stimuli doGabor0Settings];
}

- (IBAction)doGabor1Settings:(id)sender;
{
    [self.stimuli doGabor1Settings];
}

- (IBAction)doJuice:(id)sender;
{
    long juiceMS;
    float juiceSoundVol;
    SEL selector = NSSelectorFromString(@"juiceMS");
    NSSound *juiceSound;
    IMP imp;
    
    if ([sender respondsToSelector:selector]) {                   // was this initiated by endTrial?
        imp = [sender methodForSelector:selector];
        NSNumber *(*func)(id, SEL) = (void *)imp;
        juiceMS = [func(sender, selector) floatValue];
        //        juiceUL = [[sender performSelector:selector] floatValue];   //   ask endTrial for reward size
    }
    else {                                                                  // otherwise it's keyboard or mouse driven
        juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSRewardValidHitMSKey];    // use valid hit size
    }
    juiceSoundVol= log10f(1 + 0.013 * juiceMS);
    [task.self.dataController digitalOutputBitsOff:kRewardBit];
    [scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
    juiceSound = [NSSound soundNamed:@"Correct"];
    
    juiceSound.volume = juiceSoundVol; // setting volume of juce sound proportional to the juice amount (Supriya)
    
    if (juiceSound.playing) {   // won't play again if it's still playing
        [juiceSound stop];
    }
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDSDoSoundsKey]) {
        [juiceSound play];                // play juice sound
        [task.self.dataDoc putEvent:@"deliveredRewardMS" withData:&juiceMS]; // Post delivered reward size
        NSLog(@"%ld ms of juice", juiceMS);
    }
}

- (IBAction)doLaserCalibrator:(id)sender;
{
    [laserCalibrator doDialog];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", laserCalibrator.maximumMW];
}

- (IBAction)doNonTargetSettings:(id)sender;
{
    [[self.stimuli nonTargetSpot] runSettingsDialog];
}

- (void)doJuiceOff;
{
    [task.self.dataController digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    [SDSUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    [self.stimuli unbindStimuli];           // force an immediate unbinding of stimuli (release is deferred)
    self.stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    self.stimuli = [[SDSStimuli alloc] init];
}

- (IBAction)doTargetSettings:(id)sender;
{
    [[self.stimuli targetSpot] runSettingsDialog];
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
    return ![[NSUserDefaults standardUserDefaults] boolForKey:kSDSFixateKey];
}


// After our -init is called, the host will provide essential pointers such as
// defaults, stimController, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    extern long argRand;
    NSArray *theArray;
    
    task = self;
    self.observerKeys = [[LLObserverKeys alloc] init];
    self.observerKeyArray = keys;
    self.settingsController = [[LLSettingsController alloc]
                                initForPlugin:[NSBundle bundleForClass:[self class]] prefix:@"SDS"];
    [NSValueTransformer setValueTransformer:[[LLFactorToOctaveStepTransformer alloc] init]
            forName:@"FactorToOctaveStepTransformer"];

// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

    self.taskStatus = [[LLTaskStatus alloc] init];
//    digitalOut = [[SDSDigitalOut alloc] init];

// Load the items in the nib

    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"SignalDetection4" owner:self
                                                  topLevelObjects:&theArray];
    topLevelObjects = theArray;
    laserCalibrator = [[LLLaserCalibrator alloc] init];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", laserCalibrator.maximumMW];

// Initialize other task objects

    scheduler = [[LLScheduleController alloc] init];
    self.stateSystem = [[SDSStateSystem alloc] init];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] init];
    self.controlPanel.windowFrameAutosaveName = @"SDSControlPanel";
    [self.controlPanel.window setFrameUsingName:@"SDSControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"Signal Detection 4", @"SignalDetection4")];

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
    return @"SignalDetection4";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kSDSRespTimeMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSRespTimeMSKey];
        [self.dataDoc putEvent:@"responseTimeMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDSSampleMSKey] || [key isEqualTo:kSDSTestMSKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDSUtilities getStimSetting]];
    }
    else if ([key isEqualTo:kSDSInterstimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDSOrientationChangesKey] || [key isEqualTo:kSDSMaxDirChangeDegKey] ||
             [key isEqualTo:kSDSMinDirChangeDegKey] || [key isEqualTo:kSDSChangeScaleKey]) {
             [self updateChangeTable];
    }
    else if ([key isEqualTo:kSDSChangeArrayKey]) {
        [SDSUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
        [SDSUtilities requestReset];
    }
    else if ([key isEqualTo:kSDSAttentionTypeKey]) {
        [SDSUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
        [SDSUtilities requestReset];
    }
    else if ([key isEqualTo:kSDSFixateMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSFixateMSKey];
        [task.self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDSWrongTargetAlphaKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDSUtilities getStimSetting]];
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 1024;
    displayMode.heightPix = 768;
    displayMode.pixelBits = 32;
    displayMode.frameRateHz = 100;
    return displayMode;
}

- (void)setMode:(long)newMode;
{
    self.taskStatus.mode = newMode;
    [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kSDSTaskStatusKey];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kSDSTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [SDSUtilities announceEvents];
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
//    long attentionType;
    float minChange, maxChange;
    float logMinChange, logMaxChange;
    float newValue;
    NSMutableArray *changeArray;
    NSMutableDictionary *changeEntry;

    [task.observerKeys removeObserver:task forKey:kSDSChangeArrayKey leaveLocked:YES];
    changeArray = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kSDSChangeArrayKey]];
    oldChanges = changeArray.count;
    changes = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSOrientationChangesKey];
    changeScale = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSChangeScaleKey];
    minChange = [[NSUserDefaults standardUserDefaults] floatForKey:kSDSMinDirChangeDegKey];
    maxChange = [[NSUserDefaults standardUserDefaults] floatForKey:kSDSMaxDirChangeDegKey];
    logMinChange = log(minChange);
    logMaxChange = log(maxChange);
//    attentionType = [[NSUserDefaults standardUserDefaults] integerForKey:kSDSAttentionTypeKey];

    if (oldChanges > changes) {                         // fewer changes than before, truncate the table
        [changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
    }
    else if (changes > oldChanges) {                    // more changes than before, pad the table
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       @10.0f, kSDSChangeKey,
                       @1L, kSDSValidRepsKey, @0L, kSDSValidStimRepsKey,
                       @0L, kSDSInvalidRepsKey, @0L, kSDSInvalidStimRepsKey,
                       @1L, kSDSValidRepsHEKey, @0, kSDSValidStimRepsHEKey,
                       @0L, kSDSInvalidRepsHEKey, @0L, kSDSInvalidStimRepsHEKey,
                       @1L, kSDSValidRepsLEKey, @0, kSDSValidStimRepsLEKey,
                       @0L, kSDSInvalidRepsLEKey, @0L, kSDSInvalidStimRepsLEKey,
                       nil];
//        switch (attentionType) {
//            case 0:
//                changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
//                    @10.0f, kSDSChangeKey, @1L, kSDSValidRepsKey, @0L, kSDSValidStimRepsKey,
//                    @0L, kSDSInvalidRepsKey, @0L, kSDSInvalidStimRepsKey, nil];
//                break;
//            case 1:
//            default:
//                switch (attendLoc) {
//                    case 0:
//                        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
//                            @10.0f, kSDSChangeKey, @1L, kSDSValidRepsLEKey, @0, kSDSValidStimRepsLEKey,
//                            @0L, kSDSInvalidRepsLEKey, @0L, kSDSInvalidStimRepsLEKey, nil];
//                        break;
//                    case 1:
//                    default:
//                        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
//                            @10.0f, kSDSChangeKey, @1L, kSDSValidRepsHEKey, @0, kSDSValidStimRepsHEKey,
//                            @0L, kSDSInvalidRepsHEKey, @0L, kSDSInvalidStimRepsHEKey, nil];
//                        break;
//                }
//        }
        for (index = oldChanges; index < changes; index++) {
            [changeArray addObject:changeEntry];
        }
    }
    for (index = newValue = 0; index < changes; index++) {
        if (changes <= 1) {
            newValue = minChange;
        }
        else {
            if (changeScale == kLinear) {
                newValue = minChange + index * (maxChange - minChange) / (changes - 1);
            }
            else if (changeScale == kLogarithmic) {
                newValue = exp(logMinChange + index * (logMaxChange - logMinChange) / (changes - 1));
            }
        }
        changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:changeArray[index]];
        changeEntry[kSDSChangeKey] = @(newValue);
        changeArray[index] = changeEntry;
    }
    [[NSUserDefaults standardUserDefaults] setObject:changeArray forKey:kSDSChangeArrayKey];
    [SDSUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
    [SDSUtilities requestReset];
    [task.observerKeys addObserver:task forKey:kSDSChangeArrayKey alreadyLocked:YES];
}

@end
