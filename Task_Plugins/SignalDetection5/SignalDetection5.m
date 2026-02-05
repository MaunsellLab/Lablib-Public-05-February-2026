//
// SignalDetection5.m
// SignalDetection5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDT.h"
#import "SignalDetection5.h"
#import "SDTEndtrialState.h"
#import "SDTSummaryController.h"
#import "SDTSignalController.h"
#import "SDTSpikeController.h"
#import "SDTUtilities.h"

#define        kRewardBit                0x0001

#define keys @[kSDTBlockLimitKey, kSDTRespTimeMSKey, kSDTSampleMSKey, kSDTTestMSKey, \
    kSDTInterstimMSKey, kSDTFixateMSKey, kSDTTargetCueAlphaKey, kSDTChangeArrayKey, kSDTOrientationChangesKey, \
    kSDTMinDirChangeDegKey, kSDTMaxDirChangeDegKey, kSDTChangeScaleKey,kSDTAttentionTypeKey]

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
//    {"long",    "validRepsRemaining",  2 * kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
//    {"long",    "validStimRepsRemaining",  2 * kMaxOriChanges, offsetof(BlockStatus, validStimRepsRemaining)},
//    {"long",    "invalidRepsRemaining", 2 * kMaxOriChanges, offsetof(BlockStatus, invalidRepsRemaining)},
//    {"long",    "invalidStimRepsRemaining", 2 * kMaxOriChanges, offsetof(BlockStatus, invalidStimRepsRemaining)},
    {"long",    "validRepsRemaining",  1 * kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
    {"long",    "validStimRepsRemaining",  1 * kMaxOriChanges, offsetof(BlockStatus, validStimRepsRemaining)},
    {"long",    "invalidRepsRemaining", 1 * kMaxOriChanges, offsetof(BlockStatus, invalidRepsRemaining)},
    {"long",    "invalidStimRepsRemaining", 1 * kMaxOriChanges, offsetof(BlockStatus, invalidStimRepsRemaining)},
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
    {"long",    "superBlock", 1, offsetof(BlockStatus, superBlock)},
    {"long",    "blocksDoneSB", 1, offsetof(BlockStatus, blocksDoneSB)},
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
    {"boolean",    "validTrial", 1, offsetof(TrialDesc, validTrial)},
    {"boolean",    "decoyTrial", 1, offsetof(TrialDesc, decoyTrial)},
    {"boolean",    "nonTargetTrial", 1, offsetof(TrialDesc, nonTargetTrial)},
    {"boolean",    "stimTrial", 1, offsetof(TrialDesc, stimTrial)},
    {"float",      "laserPowerMW", 1, offsetof(TrialDesc, laserPowerMW)},
    {"boolean",    "toBeRedone", 1, offsetof(TrialDesc, toBeRedone)},
    {"long",       "rewardMS", 1, offsetof(TrialDesc, rewardMS)},
    {"long",       "attendLoc", 1, offsetof(TrialDesc, attendLoc)},
    {"long",       "correctLoc", 1, offsetof(TrialDesc, correctLoc)},
    {"struct",     "trialSide", kLocations, offsetof(TrialDesc, trialSide), sizeof(TrialSide), trialSideDef},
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
    {"long",    "postSaccadeDelayMS", 1, offsetof(BehaviorSetting, postSaccadeDelayMS)},
    {"long",    "breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
    {"float",    "fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
    {"float",    "respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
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

EventDefinition SDTEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
    {"gabor0",                sizeof(Gabor),            {"struct", "gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"gabor1",                sizeof(Gabor),            {"struct", "gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
    {"behaviorSetting",    sizeof(BehaviorSetting),{"struct", "behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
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
    {"postSaccade",        0,                        {"no data"}},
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
long                    attendLoc = 0;
BlockStatus             IDBlockStatus = {};
BOOL                    brokeDuringStim = NO;
short                   keyCode = -1;
LLLaserCalibrator       *laserCalibrator;
BOOL                    resetFlag;
SignalDetection5        *task = nil;
long                    trialCounter;

@interface SignalDetection5()

@property (strong) NSArray *observerKeyArray;

@end

@implementation SignalDetection5

- (void)activate;
{ 
    long longValue;
    
    [super activate];
    _stimuli = [[SDTStimuli alloc] init];
    // Make sure that the task status is in the right state
    self.taskStatus.mode = kTaskIdle;
    [self.taskStatus setDataFileOpen:NO];
    [task.dataController assignAIData:juiceFlowDataAssignment];

    // Create on-line display windows
    [self.controlPanel.window setFrameUsingName:@"SDTControlPanel"];
    [self.controlPanel.window orderFront:self];
    
    signalController = [[SDTSignalController alloc] init];
    [self.dataDoc addObserver:signalController];
    
    spikeController = [[SDTSpikeController alloc] init];
    [self.dataDoc addObserver:spikeController];

    eyeXYController = [[LLEyeXYController alloc] initForTask:self];
    [self.dataDoc addObserver:eyeXYController];
    float windowWidthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kSDTRespWindowWidthDegKey];
    targetWindow = [[LLEyeWindow alloc] initWithCalibrator:task.eyeCalibrator];
    [targetWindow setRadiusDeg:windowWidthDeg / 2.0];
    targetWindow.index = 0;
    [eyeXYController addEyeWindow:targetWindow];
    nonTargetWindow = [[LLEyeWindow alloc] initWithCalibrator:task.eyeCalibrator];
    [nonTargetWindow setRadiusDeg:windowWidthDeg / 2.0];
    nonTargetWindow.index = 1;
    [eyeXYController addEyeWindow:nonTargetWindow];

    summaryController = [[SDTSummaryController alloc] initWithTask:self];
    [self.dataDoc addObserver:summaryController];
 
    // Set up data events (after setting up windows to receive them)
    [self.dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs]
                                                        count:[LLStandardDataEvents countOfEventsWithDataDefs]];
    [self.dataDoc defineEvents:SDTEvents count:(sizeof(SDTEvents) / sizeof(EventDefinition))];
    [SDTUtilities postFileEvents];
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
    [self.controlPanel.window saveFrameUsingName:@"SDTControlPanel"];
    [super deactivate:self];
}

- (void)dealloc;
{
    while (self.stateSystem.running) {};        // wait for state system to stop, then release it
    [task.self.dataDoc removeObserver:self.stateSystem];
    self.stateSystem = nil;
    actionsMenuItem = settingsMenuItem = nil;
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
        juiceMS = (long)[(SDTEndtrialState *)sender juiceMS];
    }
    else {                                                                  // otherwise it's keyboard or mouse driven
        juiceMS = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTRewardValidHitMSKey];    // use valid hit size
    }
    [self.dataController rewardMS:juiceMS];
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kSDTPlaySoundsKey]) {
        juiceSoundVol = log10f(1 + 0.013 * juiceMS);
        juiceSound = [NSSound soundNamed:@"Correct"];
        juiceSound.volume = juiceSoundVol; // setting volume of juce sound proportional to the juice amount (Supriya)
        if (juiceSound.playing) {   // won't play again if it's still playing
            [juiceSound stop];
        }
        [juiceSound play];                // play juice sound
    }
    [task.self.dataDoc putEvent:@"deliveredRewardMS" withData:&juiceMS]; // Post delivered reward size
    NSLog(@"Delivered juice (ms) = %ld", juiceMS);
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
    [SDTUtilities requestReset];
}

- (IBAction)doSettings:(id)sender;
{
    [_stimuli unbindStimuli];           // force an immediate unbinding of stimuli (release is deferred)
    _stimuli = nil;
    [self.observerKeys removeObserver:self forKeyArray:self.observerKeyArray leaveLocked:YES];
    [self.settingsController selectSettings];
    [self.observerKeys addObserver:self forKeyArray:self.observerKeyArray alreadyLocked:YES];
    _stimuli = [[SDTStimuli alloc] init];
    self.controlPanel.window.title = [NSString stringWithFormat:@"SDT: %@",
                [[NSUserDefaults standardUserDefaults] objectForKey:kLLActiveAppSettingsKey]];
    [SDTUtilities postFileEvents];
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
    if ((self = [super initWithPrefix:@"SDT"])) {
   }
    return self;
}

DataAssignment juiceFlowDataAssignment = {"juiceFlowData",  "Synthetic", 0, 1.0};

// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
    task = self;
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
    [[NSBundle bundleForClass:[self class]] loadNibNamed:@"SignalDetection5" owner:self topLevelObjects:&theArray];
    topLevelObjects = theArray;
    laserCalibrator = [[LLLaserCalibrator alloc] init];
    maxLaserText.stringValue = [NSString stringWithFormat:@"Max. power %.3f mW", laserCalibrator.maximumMW];

// Initialize other task objects

    self.stateSystem = [[SDTStateSystem alloc] init];
    
    long subjN = rand();
    //    NSLog(@"MSSubject# = %ld", subjN);
    
    matlabController = [[SDTMatlabController alloc] initWithMatFile:@"SDTMatlab" subjectNumber:subjN];

// Set up control panel and observer for control panel

    self.controlPanel = [[LLControlPanel alloc] initWithTask:self];
    self.controlPanel.windowFrameAutosaveName = @"SDTControlPanel";
    [self.controlPanel.window setFrameUsingName:@"SDTControlPanel"];
    [self.controlPanel.window setTitle:NSLocalizedString(@"Signal Detection 5", @"SignalDetection5")];

// initilize arg for randUnitInterval()
    srand((unsigned int)time(nil));
}

- (NSString *)name;
{
    return @"SignalDetection5";
}

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
{
    NSString *key;
    long longValue;

    key = keyPath.pathExtension;
    if ([key isEqualTo:kSDTRespTimeMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTRespTimeMSKey];
        [self.dataDoc putEvent:@"responseTimeMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDTSampleMSKey] || [key isEqualTo:kSDTTestMSKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
    }
    else if ([key isEqualTo:kSDTInterstimMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTInterstimMSKey];
        [self.dataDoc putEvent:@"interstimMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDTOrientationChangesKey] || [key isEqualTo:kSDTMaxDirChangeDegKey] ||
             [key isEqualTo:kSDTMinDirChangeDegKey] || [key isEqualTo:kSDTChangeScaleKey]) {
             [self updateChangeTable];
    }
    else if ([key isEqualTo:kSDTChangeArrayKey]) {
        [SDTUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
        [SDTUtilities requestReset];
    }
    else if ([key isEqualTo:kSDTAttentionTypeKey]) {
        [SDTUtilities updateBlockStatus];
        [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
        [SDTUtilities requestReset];
    }
    else if ([key isEqualTo:kSDTFixateMSKey]) {
        longValue = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTFixateMSKey];
        [task.self.dataDoc putEvent:@"fixateMS" withData:&longValue];
    }
    else if ([key isEqualTo:kSDTWrongTargetAlphaKey]) {
        [self.dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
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
        [[NSUserDefaults standardUserDefaults] setInteger:self.taskStatus.status forKey:kSDTTaskStatusKey];
        if (self.taskStatus.dataFileOpen) {
            [SDTUtilities postFileEvents];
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

    [task.observerKeys removeObserver:task forKey:kSDTChangeArrayKey leaveLocked:YES];
    changeArray = [NSMutableArray arrayWithArray:[[NSUserDefaults standardUserDefaults] arrayForKey:kSDTChangeArrayKey]];
    oldChanges = changeArray.count;
    changes = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTOrientationChangesKey];
    changeScale = [[NSUserDefaults standardUserDefaults] integerForKey:kSDTChangeScaleKey];
    minChange = [[NSUserDefaults standardUserDefaults] floatForKey:kSDTMinDirChangeDegKey];
    maxChange = [[NSUserDefaults standardUserDefaults] floatForKey:kSDTMaxDirChangeDegKey];
    logMinChange = log(minChange);
    logMaxChange = log(maxChange);

    if (oldChanges > changes) {                         // fewer changes than before, truncate the table
        [changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
    }
    else if (changes > oldChanges) {                    // more changes than before, pad the table
        changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       @10.0f, kSDTChangeKey,
                       @1L, kSDTValidRepsKey, @0L, kSDTValidStimRepsKey,
                       @0L, kSDTInvalidRepsKey, @0L, kSDTInvalidStimRepsKey,
                       @1L, kSDTValidRepsHEKey, @0, kSDTValidStimRepsHEKey,
                       @0L, kSDTInvalidRepsHEKey, @0L, kSDTInvalidStimRepsHEKey,
                       @1L, kSDTValidRepsLEKey, @0, kSDTValidStimRepsLEKey,
                       @0L, kSDTInvalidRepsLEKey, @0L, kSDTInvalidStimRepsLEKey,
                       nil];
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
        changeEntry[kSDTChangeKey] = @(newValue);
        changeArray[index] = changeEntry;
    }
    [[NSUserDefaults standardUserDefaults] setObject:changeArray forKey:kSDTChangeArrayKey];
    [SDTUtilities updateBlockStatus];
    [task.self.dataDoc putEvent:@"blockStatus" withData:&IDBlockStatus];
    [SDTUtilities requestReset];
    [task.observerKeys addObserver:task forKey:kSDTChangeArrayKey alreadyLocked:YES];
}

@end
