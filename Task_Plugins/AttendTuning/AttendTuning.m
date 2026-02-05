//
// AttendTuning.m
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "AST.h"
#import "AttendTuning.h"
#import "ASTEndtrialState.h"
#import "ASTSummaryController.h"
#import "ASTSignalController.h"
#import "ASTSpikeController.h"
#import "ASTUtilities.h"

#define        kRewardBit                0x0001

// Behavioral parameters
NSString *ASTAcquireMSKey = @"ASTAcquireMS";
NSString *ASTBreakPunishMSKey = @"ASTBreakPunishMS";
NSString *ASTCountFAKey = @"ASTCountFA";
NSString *ASTCueMSKey = @"ASTCueMS";
NSString *ASTDoRWLossSoundsKey = @"ASTDoRWLossSounds";
NSString *ASTDoSideKey = @"ASTDoSide";
NSString *ASTEyeToUseKey = @"ASTEyeToUse";
NSString *ASTFixGraceMSKey = @"ASTFixGraceMS";
NSString *ASTFixWindowWidthDegKey = @"ASTFixWindowWidthDeg";
NSString *ASTIntertrialMSKey = @"ASTIntertrialMS";
NSString *ASTIntertrialJitterPCKey = @"ASTIntertrialJitterPC";
NSString *ASTInvalidFAPunishMSKey = @"ASTInvalidFAPunishMS";
NSString *ASTInvalidMissPunishMSKey = @"ASTInvalidMissPunishMS";
NSString *ASTInvalidRewardAdjustmentMSKey = @"ASTInvalidRewardAdjustmentMS";
NSString *ASTLeftRewardPCKey = @"ASTLeftRewardPC";
NSString *ASTMatchRewardMSKey = @"ASTMatchRewardMS";
NSString *ASTNontargetContrastPCKey = @"ASTNontargetContrastPC";
NSString *ASTRandomTargetSpotsKey = @"ASTRandomTargetSpots";
NSString *ASTCueSpotInvalidKey = @"ASTCueSpotInvalid";
NSString *ASTRedoIncompValidMatchKey = @"ASTRedoIncompValidMatch";
NSString *ASTRedoIncompValidNonmatchKey = @"ASTRedoIncompValidNonmatch";
NSString *ASTRedoIncompInvalidMatchKey = @"ASTRedoIncompInvalidMatch";
NSString *ASTRedoIncompInvalidNonmatchKey = @"ASTRedoIncompInvalidNonmatch";
NSString *ASTRespSpotSizeDegKey = @"ASTRespSpotSizeDeg";
NSString *ASTRespWindowWidthDegKey = @"ASTRespWindowWidthDeg";
NSString *ASTRewardInvalidCRMSKey = @"ASTRewardInvalidCRMS";
NSString *ASTRewardInvalidHitMSKey = @"ASTRewardInvalidHitMS";
NSString *ASTRewardValidCRMSKey = @"ASTRewardValidCRMS";
NSString *ASTRewardValidHitMSKey = @"ASTRewardValidHitMS";
NSString *ASTSaccadeTimeMSKey = @"ASTSaccadeTimeMS";
NSString *ASTPostSaccadeDelayMSKey = @"ASTPostSaccadeDelayMS";
NSString *ASTSpeakRewardKey = @"ASTSpeakReward";
NSString *ASTTaskStatusKey = @"ASTTaskStatus";
NSString *ASTTooFastMSKey = @"ASTTooFastMS";
NSString *ASTTrialsToBonusKey = @"ASTTrialsToBonus";
NSString *ASTValidFAPunishMSKey = @"ASTValidFAPunishMS";
NSString *ASTValidMissPunishMSKey = @"ASTValidMissPunishMS";
NSString *ASTValidRewardAdjustmentMSKey = @"ASTValidRewardAdjustmentMS";
//Temporary**
NSString *ASTRewardValidMissMSKey = @"ASTRewardValidMissMS";
NSString *ASTRewardValidFAMSKey = @"ASTRewardValidFAMS";
NSString *ASTRewardInvalidMissMSKey = @"ASTRewardInvalidMissMS";
NSString *ASTRewardInvalidFAMSKey = @"ASTRewardInvalidFAMS";
NSString *ASTRewardJitterKey = @"ASTRewardJitter";

#define keys @[kASTBlockLimitKey, kASTRespTimeMSKey, kASTSampleMSKey, kASTTestMSKey, kASTInterstimMSKey, \
    kASTFixateMSKey, kASTTargetCueAlphaKey, kASTChangeArrayKey, kASTOrientationChangesKey, kASTNumSeparationsKey, \
    kASTSeparationArrayKey, kASTMinDirChangeDegKey, kASTMaxDirChangeDegKey, kASTChangeScaleKey, \
    kASTAzimuthDegKey, kASTEccentricityDegKey, kASTElevationDegKey, kASTPolarAngleDegKey]

EventDataDef gaborStructDef[] = kLLGaborEventDesc;
EventDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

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
    {"long",    "postSaccadeDelayMS", 1, offsetof(BehaviorSetting, postSaccadeDelayMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"long",    "leftRewardPC", 1, offsetof(BehaviorSetting, leftRewardPC)},
    {"float",   "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",   "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
    {"float",   "trialsToBonus", 1, offsetof(BehaviorSetting, trialsToBonus)},
    {"float",   "validRewardAdjustmentMS", 1, offsetof(BehaviorSetting, validRewardAdjustmentMS)},
    {"float",   "invalidRewardAdjustmentMS", 1, offsetof(BehaviorSetting, invalidRewardAdjustmentMS)},
    {nil}};

EventDataDef blockStatusDef[] = {
    {"long",    "numOri", 1, offsetof(BlockStatus, numOri)},
    {"long",    "numTrials", 1, offsetof(BlockStatus, numTrials)},
    {"long",    "numSideReps", 1, offsetof(BlockStatus, numSideReps)},
    {"long",    "numSeparations", 1, offsetof(BlockStatus, numSeparations)},
    {"long",    "blockLimit", 1, offsetof(BlockStatus, blockLimit)},
    {"long",    "validInstructTrials", 1, offsetof(BlockStatus, validInstructTrials)},
    {"long",    "invalidInstructTrials", 1, offsetof(BlockStatus, invalidInstructTrials)},
    {"long",    "validDecoyTrials", 1, offsetof(BlockStatus, validDecoyTrials)},
    {"long",    "invalidDecoyTrials", 1, offsetof(BlockStatus, invalidDecoyTrials)},
    {"float",   "orientationsDeg", kMaxOriChanges, offsetof(BlockStatus, orientationsDeg)},
    {"float",   "separationsDeg", kMaxSeparations, offsetof(BlockStatus, separationsDeg)},
    {"long",    "validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
    {"long",    "validStimReps", kMaxOriChanges, offsetof(BlockStatus, validStimReps)},
    {"long",    "invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
    {"long",    "invalidStimReps", kMaxOriChanges, offsetof(BlockStatus, invalidStimReps)},
    {"long",    "validInstructDone", 1, offsetof(BlockStatus, validInstructDone)},
    {"long",    "invalidInstructDone", 1, offsetof(BlockStatus, invalidInstructDone)},
    {"long",    "validDecoyDone", 1, offsetof(BlockStatus, validDecoyDone)},
    {"long",    "invalidDecoyDone", 1, offsetof(BlockStatus, invalidDecoyDone)},
    {"long",    "validRepsRemaining", kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
    {"long",    "validStimRepsRemaining", kMaxOriChanges, offsetof(BlockStatus, validStimRepsRemaining)},
    {"long",    "invalidRepsRemaining",kMaxOriChanges, offsetof(BlockStatus, invalidRepsRemaining)},
    {"long",    "invalidStimRepsRemaining", kMaxOriChanges, offsetof(BlockStatus, invalidStimRepsRemaining)},
    {"long",    "sideRepsRemaining", 1, offsetof(BlockStatus, sideRepsRemaining)},
    {"long",    "sidesRemaining", 1, offsetof(BlockStatus, sidesRemaining)},
    {"long",    "rotationsRemaining", 1, offsetof(BlockStatus, rotationsRemaining)},
    {"boolean", "sepsRemaining", kMaxSeparations, offsetof(BlockStatus, sepsRemaining)},
    {"long",    "blocksDone", 1, offsetof(BlockStatus, blocksDone)},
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
    {"float",   "oriDegs", kStimTypes, offsetof(TrialSide, oriDegs)},
    {"float",   "oriChangeDeg", 1, offsetof(TrialSide, oriChangeDeg)},
    {nil}};

EventDataDef trialDescDef[] = {
    {"boolean",    "instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {"boolean",    "decoyTrial", 1, offsetof(TrialDesc, decoyTrial)},
    {"boolean",    "validTrial", 1, offsetof(TrialDesc, validTrial)},
    {"boolean",    "nonTargetTrial", 1, offsetof(TrialDesc, nonTargetTrial)},
    {"boolean",    "stimTrial", 1, offsetof(TrialDesc, stimTrial)},
    {"float",      "laserPowerMW", 1, offsetof(TrialDesc, laserPowerMW)},
    {"boolean",    "toBeRedone", 1, offsetof(TrialDesc, toBeRedone)},
    {"long",       "rewardMS", 1, offsetof(TrialDesc, rewardMS)},
    {"long",       "attendLoc", 1, offsetof(TrialDesc, attendLoc)},
    {"long",       "rotationType", 1, offsetof(TrialDesc, rotationType)},
    {"long",       "separationIndex", 1, offsetof(TrialDesc, separationIndex)},
    {"float",      "separationDeg", 1, offsetof(TrialDesc, separationDeg)},
    {"long",       "correctLoc", 1, offsetof(TrialDesc, correctLoc)},
    {"struct",     "trialSide", kLocations, offsetof(TrialDesc, trialSide), sizeof(TrialSide), trialSideDef},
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
    {"float",    "stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
    {"float",    "eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
    {"float",    "polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
    {"float",    "driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
    {"float",    "contrastPC", 1, offsetof(StimSetting, contrastPC)},
    {"short",    "numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
    {"long",    "changeScale", 1, offsetof(StimSetting, changeScale)},
    {"long",    "orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
    {"float",    "maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
    {"float",    "minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
    {"float",    "wrongTargetAlpha", 1, offsetof(StimSetting, wrongTargetAlpha)},
    {"float",    "nonTargetCueAlpha", 1, offsetof(StimSetting, nonTargetCueAlpha)},
    {"float",    "targetCueAlpha", 1, offsetof(StimSetting, targetCueAlpha)},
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

EventDefinition ASTEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
    {"gabor0",                sizeof(Gabor),        {"struct", "gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"gabor1",                sizeof(Gabor),        {"struct", "gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting",    sizeof(BehaviorSetting), {"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
    {"stimSetting",        sizeof(StimSetting),     {"struct", "stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
    {"pulseTrainData",     sizeof(PulseTrainData),  {"struct", "pulseTrainData", 1, 0, sizeof(PulseTrainData), pulseTrainDataDef}},
    {"eccentricityDeg",    sizeof(float),           {"float"}},
    {"polarAngleDeg",        sizeof(float),         {"float"}},
// timing parameters
    {"sampleMS",           sizeof(long),            {"long"}},
    {"testMS",             sizeof(long),            {"long"}},
    {"interstimMS",        sizeof(long),            {"long"}},
    {"responseTimeMS",        sizeof(long),         {"long"}},
    {"fixateMS",            sizeof(long),           {"long"}},
    {"tooFastTimeMS",        sizeof(long),          {"long"}},
    {"blockStatus",        sizeof(BlockStatus),     {"struct", "blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

// declared at start of each trial    
    {"trial",                sizeof(TrialDesc),        {"struct", "trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {"targetWindow",        sizeof(EyeWindowData),    {"struct", "targetWindowData", 1, 0, sizeof(EyeWindowData), fixWindowStructDef}},
    {"nonTargetWindow",    sizeof(EyeWindowData),    {"struct", "nonTargetWindowData", 1, 0, sizeof(EyeWindowData), fixWindowStructDef}},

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
    {"laserOn",            0,                        {"no data"}},
    {"taskMode",             sizeof(long),            {"long"}},
    {"reset",                 sizeof(long),            {"long"}},
    {"deliveredRewardMS",     sizeof(long),            {"long"}}, //reward delivered
    {"targetSpotDelayMS",     sizeof(long),            {"long"}}, //targetSpotDelayMS
    {"fixOffDelayMS",         sizeof(long),            {"long"}}, //fixOff delayMS
    {"stopDataCollection",    0,                       {"no data"}},
    {"juiceFlowData",         sizeof(short),           {"short", "juiceFlowData", -1, 0, sizeof(short)}}
};

NSMenuItem              *actionsMenuItem;
long                    argRand;
long                    attendLoc = 0;
BOOL                    brokeDuringStim = NO;
short                   keyCode = -1;
LLLaserCalibrator       *laserCalibrator;
BOOL                    resetFlag;
AttendTuning            *task = nil;
long                    trialCounter;

@interface AttendTuning()

@property (strong) NSArray *observerKeyArray;
@end

@implementation AttendTuning
{
    BlockStatus blockStatus;
    NSLock *updateLock;
}

- (void)activate;
{ 
    long longValue;
    
    [super activate];
    _stimuli = [[ASTStimuli alloc] init];
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];
    [task.dataController assignAIData:juiceFlowDataAssignment];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"ASTControlPanel"];
    [self.controlPanel.window orderFront:self];
    
    signalController = [[ASTSignalController alloc] init];
    [self.dataDoc addObserver:signalController];
    
    spikeController = [[ASTSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];
    float windowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:ASTRespWindowWidthDegKey];
    targetWindow = [[LLEyeWindow alloc] initWithCalibrator:task.eyeCalibrator];
    [targetWindow setRadiusDeg:windowWidthDeg / 2.0];
    targetWindow.index = 0;
    [eyeXYController addEyeWindow:targetWindow];
    nonTargetWindow = [[LLEyeWindow alloc] initWithCalibrator:task.eyeCalibrator];
    [nonTargetWindow setRadiusDeg:windowWidthDeg / 2.0];
    nonTargetWindow.index = 1;
    [eyeXYController addEyeWindow:nonTargetWindow];

    summaryController = [[ASTSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:ASTEvents count:(sizeof(ASTEvents) / sizeof(EventDefinition))];
    [ASTUtilities postFileEvents];
    longValue = 0;
    [task.self.dataDoc putEvent:@"reset" withData:&longValue];
    [self.digitalOut outputEventName:@"reset" withData:longValue];
    
    // Set up to respond to changes to the values
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray];
    self.collectorTimer = [NSTimer scheduledTimerWithTimeInterval:kDataCollectPeriodS target:self
            selector:@selector(dataCollect:) userInfo:nil repeats:YES];
    [self.dataDoc addObserver:self.stateSystem];
    [self.stateSystem startWithCheckIntervalMS:5];                // Start the experiment state system
    
    [matlabController activate:self];
    [matlabController doDParams];
}

- (void)dataCollect:(NSTimer *)timer;
{
    
    [self.behaveMonitor update];
    //[self postSpikeData:[self.dataController dataOfType:@"spike0"] channel:0];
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
    
    
    // juice ammount as measured by flowmeter
    // the sampling rate is set to 1kHz (constant) in the LLMCCDAQ ai device.
    NSData *data_rw;
    if ((data_rw = [self.dataController dataOfType:@"juiceFlowData"]) != nil) {
[self.dataDoc putEvent:@"juiceFlowData" withData:(Ptr)data_rw.bytes lengthBytes:data_rw.length  / sizeof(short)];
        [self.dataDoc putEvent:@"juiceFlowData" withData:(Ptr)data_rw.bytes lengthBytes:data_rw.length ];
    }
}

// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
    if (!self.active) {
        return;
    }
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray];
    [self.dataController disableDevices];
    [self.stateSystem stop];
    [self.collectorTimer invalidate];
    [matlabController deactivate];
    [self.dataDoc removeObserver:self.stateSystem];
    [self.dataDoc removeObserver:signalController];
    [self.dataDoc removeObserver:spikeController];
    [self.dataDoc removeObserver:eyeXYController];
    [self.dataDoc removeObserver:summaryController];
    [self.dataDoc removeObserver:xtController];
    [self.dataDoc clearEventDefinitions];

    [signalController close];
    [spikeController close];
    [eyeXYController deactivate];            // requires a special call
    [summaryController close];
    [xtController close];
    [self.controlPanel.window close];
    signalController = spikeController = eyeXYController = nil;
    summaryController = xtController = nil;

    [_stimuli unbindStimuli];           // force an immediate unbinding of stimuli
    _stimuli = nil;                     
    [self.controlPanel.window saveFrameUsingName:@"ASTControlPanel"];
    [super deactivate:self];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    actionsMenuItem = settingsMenuItem = nil;
//    scheduler = nil;
    matlabController = nil;
    laserCalibrator = nil;
}

- (IBAction)doFixSettings:(id)sender;
{
    [_stimuli doFixSettings];
}

- (IBAction)doCueSettings:(id)sender;
{
    [_stimuli doCueSettings];
}
- (IBAction)doGabor0Settings:(id)sender;
{
    [_stimuli doGabor0Settings];
}

- (IBAction)doGabor1Settings:(id)sender;
{
    [_stimuli doGabor1Settings];
}

- (IBAction)doJuice:(id)sender;
{
    long juiceMS;
    float juiceSoundVol;
    SEL selector = NSSelectorFromString(@"juiceMS");
    NSSound *juiceSound;
    
    if ([sender respondsToSelector:selector]) {                   // was this initiated by endTrial?
        juiceMS = (long)[(ASTEndtrialState *)sender juiceMS];
    }
    else {                                                                  // otherwise it's keyboard or mouse driven
        juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:ASTRewardValidHitMSKey];    // use valid hit size
    }
    [self.dataController rewardMS:juiceMS];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kASTPlaySoundsKey]) {
        juiceSoundVol = log10f(1 + 0.013 * juiceMS);
        juiceSound = [NSSound soundNamed:@"Correct"];
        juiceSound.volume = juiceSoundVol; // setting volume of juce sound proportional to the juice amount (Supriya)
        if (juiceSound.playing) {   // won't play again if it's still playing
            [juiceSound stop];
        }
        [juiceSound play];                // play juice sound
    }
    [task.self.dataDoc putEvent:@"deliveredRewardMS" withData:&juiceMS]; // Post delivered reward size
//    NSLog(@"Delivered juice (ms) = %ld", juiceMS);
}

- (IBAction)doReward:(id)sender;
{
    [self doJuice:self];
}

- (IBAction)doLaserCalibrator:(id)sender;
{
    [laserCalibrator doDialog];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", laserCalibrator.maximumMW];
}

- (IBAction)doNonTargetSettings:(id)sender;
{
    [_stimuli.nonTargetSpot runSettingsDialog];
}

- (IBAction)doReset:(id)sender;
{
    [ASTUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    [_stimuli unbindStimuli];           // force an immediate unbinding of stimuli (release is deferred)
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[ASTStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"AST: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [ASTUtilities postFileEvents];
}

- (IBAction)doTargetSettings:(id)sender;
{
    [_stimuli.targetSpot runSettingsDialog];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise.

//- (BOOL)handleEvent:(NSEvent *)theEvent;
//{
//    long keyHit;
//    
//    if (theEvent.type == NSEventTypeKeyDown) {
//        keyHit = theEvent.keyCode;
//        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
//            keyCode = keyHit;
//            return YES;
//        }
//    }
//    return NO;
//}

- (instancetype)init;
{
    if ((self = [super initWithPrefix:@"AST"])) {
   }
    return self;
}

DataAssignment juiceFlowDataAssignment = {"juiceFlowData",  "Synthetic", 0, 1.0};

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    extern long argRand;
    
    task = self;
    _pBS = &blockStatus;
    updateLock = [[NSLock alloc] init];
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

    NSArray *theArray;
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"AttendTuning" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    laserCalibrator = [[LLLaserCalibrator alloc] init];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", laserCalibrator.maximumMW];

// Initialize other task objects

    self.stateSystem = [[ASTStateSystem alloc] init];
    
    long subjN = rand();
    //    NSLog(@"MSSubject# = %ld", subjN);
    
    matlabController = [[ASTMatlabController alloc] initWithMatFile:@"ASTMatlab" subjectNumber:subjN];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"ASTControlPanel";
    [self.controlPanel.window setFrameUsingName:@"ASTControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"AttendTuning", @"AttendTuning")];

// initilize arg for randUnitInterval()
    srand((unsigned int)time(nil));
    argRand = -1 * abs(rand());
}

- (NSString *)name;
{
    return @"AttendTuning";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ([key isEqualTo:kASTRespTimeMSKey]) {
        longValue = [defaults integerForKey:kASTRespTimeMSKey];
        [self.dataDoc putEvent:@"responseTimeMS" withData:&longValue];
    }
    else if ([key isEqualTo:kASTSampleMSKey] || [key isEqualTo:kASTTestMSKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[ASTUtilities getStimSetting]];
    }
    else if ([key isEqualTo:kASTInterstimMSKey]) {
        longValue = [defaults integerForKey:kASTInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
    }
    else if ([key isEqualTo:kASTOrientationChangesKey] || [key isEqualTo:kASTMaxDirChangeDegKey] ||
                                [key isEqualTo:kASTMinDirChangeDegKey] || [key isEqualTo:kASTChangeScaleKey]) {
             [self updateChangeTable];
    }
    else if ([key isEqualTo:kASTNumSeparationsKey]) {
        [self updateSeparationTable];
    }
    else if ([key isEqualTo:kASTChangeArrayKey] || [key isEqualTo:kASTSeparationArrayKey]) {
        [ASTUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
        [ASTUtilities requestReset];
    }
    else if ([key isEqualTo:kASTFixateMSKey]) {
        longValue = [defaults integerForKey:kASTFixateMSKey];
        [task.self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kASTWrongTargetAlphaKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[ASTUtilities getStimSetting]];
    }
    else if ([key isEqualTo:kASTAzimuthDegKey] || [key isEqualTo:kASTElevationDegKey]) {
        if ([updateLock tryLock]) {
            float aziDeg = [defaults floatForKey:kASTAzimuthDegKey];
            float eleDeg = [defaults floatForKey:kASTElevationDegKey];
            [defaults setFloat:sqrt(aziDeg * aziDeg + eleDeg * eleDeg) forKey:kASTEccentricityDegKey];
            [defaults setFloat:atan2(eleDeg, aziDeg) * kDegPerRadian forKey:kASTPolarAngleDegKey];
            [updateLock unlock];
        }
    }
    else if ([key isEqualTo:kASTEccentricityDegKey] || [key isEqualTo:kASTPolarAngleDegKey]) {
        if ([updateLock tryLock]) {
            float eccDeg = [defaults floatForKey:kASTEccentricityDegKey];
            float polarRad = [defaults floatForKey:kASTPolarAngleDegKey] * kRadiansPerDeg;
            [defaults setFloat:cos(polarRad) * eccDeg forKey:kASTAzimuthDegKey];
            [defaults setFloat:sin(polarRad) * eccDeg forKey:kASTElevationDegKey];
            [updateLock unlock];
        }
    }
}

- (DisplayModeParam)requestedDisplayMode;
{
    displayMode.widthPix = 2560;
    displayMode.heightPix = 1440;
    displayMode.pixelBits = 64;
    displayMode.frameRateHz = 120;
    return displayMode;
}

- (void)setWritingDataFile:(BOOL)state;
{
    if (self.taskStatus.dataFileOpen != state) {
        self.taskStatus.dataFileOpen = state;
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:ASTTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [ASTUtilities postFileEvents];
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
    [task.observerKeys removeObserver:task forKey:kASTChangeArrayKey leaveLocked:YES];
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSMutableArray *changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:kASTChangeArrayKey]];
    long oldChanges = changeArray.count;
    long changes = [defaults integerForKey:kASTOrientationChangesKey];
    long changeScale = [defaults integerForKey:kASTChangeScaleKey];
    float minChange = [defaults floatForKey:kASTMinDirChangeDegKey];
    float maxChange = [defaults floatForKey:kASTMaxDirChangeDegKey];
    float logMinChange = log(minChange);
    float logMaxChange = log(maxChange);

    if (oldChanges > changes) {                         // fewer changes than before, truncate the table
        [changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
    }
    else if (changes > oldChanges) {                    // more changes than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       @10.0f, kASTChangeKey,
                       @1L, kASTValidRepsKey, @0L, kASTValidStimRepsKey,
                       @0L, kASTInvalidRepsKey, @0L, kASTInvalidStimRepsKey,
                       nil];
        for (long index = oldChanges; index < changes; index++) {
            [changeArray addObject:changeEntry];
        }
    }
    float newValue;
    for (long index = newValue = 0; index < changes; index++) {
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
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithCapacity:1];
        [changeEntry setDictionary:changeArray[index]];
        changeEntry[kASTChangeKey] = @(newValue);
        changeArray[index] = changeEntry;
    }
    [defaults setObject:changeArray forKey:kASTChangeArrayKey];
    [ASTUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [ASTUtilities requestReset];
    [task.observerKeys addObserver:task forKey:kASTChangeArrayKey alreadyLocked:YES];
}

// The separation table (array) contains information about what separations will be tested
- (void)updateSeparationTable;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [task.observerKeys removeObserver:task forKey:kASTSeparationArrayKey leaveLocked:YES];
    NSMutableArray *sepArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:kASTSeparationArrayKey]];
    long oldNumSeps = sepArray.count;
    long numSeps = [defaults integerForKey:kASTNumSeparationsKey];
    if (oldNumSeps > numSeps) {                         // fewer numSeps than before, truncate the table
        [sepArray removeObjectsInRange:NSMakeRange(numSeps, oldNumSeps - numSeps)];
    }
    else if (numSeps > oldNumSeps) {                    // more numSeps than before, pad the table
        NSMutableDictionary *changeEntry = [NSMutableDictionary dictionaryWithObject:@45.0f forKey:kASTSepDegKey];
        for (long index = oldNumSeps; index < numSeps; index++) {
            [sepArray addObject:changeEntry];
        }
    }
    [defaults setObject:sepArray forKey:kASTSeparationArrayKey];
    [ASTUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&blockStatus];
    [ASTUtilities requestReset];
    [task.observerKeys addObserver:task forKey:kASTSeparationArrayKey alreadyLocked:YES];
}

@end
