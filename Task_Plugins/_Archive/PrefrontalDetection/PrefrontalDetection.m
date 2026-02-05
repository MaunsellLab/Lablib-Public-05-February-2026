//
//  PrefrontalDetection.m
//  PrefrontalDetection
//
//  Copyright 2006. All rights reserved.
//

#import "PD.h"
#import "PrefrontalDetection.h"
#import "PDSummaryController.h"
#import "PDSignalController.h"
#import "PDSpikeController.h"
#import "PDXTController.h"
#import "PDUtilities.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *PDAcquireMSKey = @"PDAcquireMS";
NSString *PDBlockLimitKey = @"PDBlockLimit";
NSString *PDBreakPunishMSKey = @"PDBreakPunishMS";
NSString *PDChangeScaleKey = @"PDChangeScale";
NSString *PDCueMSKey = @"PDCueMS";
NSString *PDCountMissedTest2Key = @"PDCountMissedTest2";
NSString *PDDoSoundsKey = @"PDDoSounds";
NSString *PDEyeToUseKey = @"PDEyeToUse";
NSString *PDFixateKey = @"PDFixate";
NSString *PDFixateMSKey = @"PDFixateMS";
NSString *PDFixGraceMSKey = @"PDFixGraceMS";
NSString *PDFixJitterPCKey = @"PDFixJitterPC";
NSString *PDFixWindowWidthDegKey = @"PDFixWindowWidthDeg";
NSString *PDIntertrialMSKey = @"PDIntertrialMS";
NSString *PDIntertrialJitterPCKey = @"PDIntertrialJitterPC";
NSString *PDInvalidDecoyTrialsKey = @"PDInvalidDecoyTrials";
NSString *PDInvalidFAPunishMSKey = @"PDInvalidFAPunishMS";
NSString *PDInvalidInstructTrialsKey = @"PDInvalidInstructTrials";
NSString *PDInvalidMissPunishMSKey = @"PDInvalidMissPunishMS";
NSString *PDInvalidRewardAdjustmentMSKey = @"PDInvalidRewardAdjustmentMS";
NSString *PDLeftRewardPCKey = @"PDLeftRewardPC";
NSString *PDMatchRewardMSKey = @"PDMatchRewardMS";
NSString *PDMinRewardMSKey = @"PDMinRewardMS";
NSString *PDNontargetContrastPCKey = @"PDNontargetContrastPC";
NSString *PDRedoInvalidErrorKey = @"PDRedoInvalidError";
NSString *PDRedoValidErrorKey = @"PDRedoValidError";
NSString *PDRedoIncompleteKey = @"PDRedoIncomplete";
NSString *PDRespSpotSizeDegKey = @"PDRespSpotSizeDeg";
NSString *PDRespTimeMSKey = @"PDRespTimeMS";
NSString *PDRespWindowWidthDegKey = @"PDRespWindowWidthDeg";
NSString *PDRewardInvalidCRMSKey = @"PDRewardInvalidCRMS";
NSString *PDRewardInvalidHitMSKey = @"PDRewardInvalidHitMS";
NSString *PDRewardValidCRMSKey = @"PDRewardValidCRMS";
NSString *PDRewardValidHitMSKey = @"PDRewardValidHitMS";
NSString *PDSaccadeTimeMSKey = @"PDSaccadeTimeMS";
NSString *PDSpeakRewardKey = @"PDSpeakReward";
NSString *PDSpeakSDResultKey = @"PDSpeakSDResult";
NSString *PDStimRepsPerBlockKey = @"PDStimRepsPerBlock";
NSString *PDTaskStatusKey = @"PDTaskStatus";
NSString *PDTooFastMSKey = @"PDTooFastMS";
NSString *PDTrialsToBonusKey = @"PDTrialsToBonus";
NSString *PDValidDecoyTrialsKey = @"PDValidDecoyTrials";
NSString *PDValidFAPunishMSKey = @"PDValidFAPunishMS";
NSString *PDValidInstructTrialsKey = @"PDValidInstructTrials";
NSString *PDValidMissPunishMSKey = @"PDValidMissPunishMS";
NSString *PDValidRewardAdjustmentMSKey = @"PDValidRewardAdjustmentMS";


// Stimulus Parameters

NSString *PDGoalAlphaKey = @"PDGoalAlpha";
NSString *PDGoalJitterPCKey = @"PDGoalJitterPC";
NSString *PDGoalOnMSKey = @"PDGoalOnMS";
NSString *PDGoal0AziDegKey = @"PDGoal0AziDeg";
NSString *PDGoal0EleDegKey = @"PDGoal0EleDeg";
NSString *PDGoal1AziDegKey = @"PDGoal1AziDeg";
NSString *PDGoal1EleDegKey = @"PDGoal1EleDeg";
NSString *PDInterstim1MSKey = @"PDInterstim1MS";
NSString *PDInterstim2MSKey = @"PDInterstim2MS";
NSString *PDStimJitterPCKey = @"PDStimJitterPC";
NSString *PDInterstim1JitterPCKey = @"PDInterstim1JitterPC";
NSString *PDInterstim2JitterPCKey = @"PDInterstim2JitterPC";
NSString *PDInvalidChangeDegKey = @"PDInvalidChangeDeg";
NSString *PDInvalidPCKey = @"PDInvalidPC";
NSString *PDInvalidRepsKey = @"PDInvalidReps";
NSString *PDOrientationChangesKey = @"PDOrientationChanges";
NSString *PDMaxDirChangeDegKey = @"PDMaxDirChangeDeg";
NSString *PDMinDirChangeDegKey = @"PDMinDirChangeDeg";
NSString *PDSampleMSKey = @"PDSampleMS";
NSString *PDTestMSKey = @"PDTestMS";
NSString *PDTrackCorrectLocKey = @"PDTrackCorrectLoc";

NSString *PDValidRepsKey = @"PDValidReps";

// Visual Stimulus Parameters 

NSString *PDSpatialPhaseDegKey = @"PDSpatialPhaseDeg";
NSString *PDTemporalFreqHzKey = @"PDTemporalFreqHz";

// Keys for change array

NSString *PDChangeArrayKey = @"PDChangeArray";
NSString *PDChangeKey = @"change";

NSString *keyPaths[] = {@"values.PDBlockLimit", @"values.PDRespTimeMS", @"values.PDSampleMS", @"values.PDTestMS",
					@"values.PDInterstim1MS", @"values.PDInterstim2MS", @"values.PDOrientationChanges",
					@"values.PDMinDirChangeDeg", @"values.PDMaxDirChangeDeg", @"values.PDStimRepsPerBlock",
					@"values.PDChangeArray", @"values.PDChangeScale", @"values.PDFixateMS",
                    @"values.PDInvalidChangeDeg", @"values.PDValidReps",
                    @"values.PDInvalidReps",
					nil};

LLDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef gaborStructDef[] = kLLGaborEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"numOri", 1, offsetof(BlockStatus, numOri)},
	{@"float",	@"orientationsDeg", kMaxOriChanges, offsetof(BlockStatus, orientationsDeg)},
    {@"long",	@"validReps", 1, offsetof(BlockStatus, validReps)},
    {@"long",	@"invalidReps", 1, offsetof(BlockStatus, invalidReps)},
    {@"long",	@"repsPerSide", 1, offsetof(BlockStatus, repsPerSide)},
	{@"long",	@"validRepsRemaining", kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
    {@"long",   @"invalidRepsRemaining", 2, offsetof(BlockStatus, invalidRepsRemaining)},
    {@"long",	@"validInstructTrials", 1, offsetof(BlockStatus, validInstructTrials)},
    {@"long",	@"invalidInstructTrials", 1, offsetof(BlockStatus, invalidInstructTrials)},
    {@"long",	@"validInstructDone", 1, offsetof(BlockStatus, validInstructDone)},
    {@"long",	@"invalidInstructDone", 1, offsetof(BlockStatus, invalidInstructDone)},
    {@"long",	@"validDecoyTrials", 1, offsetof(BlockStatus, validDecoyTrials)},
    {@"long",	@"invalidDecoyTrials", 1, offsetof(BlockStatus, invalidDecoyTrials)},
    {@"long",	@"validDecoyDone", 1, offsetof(BlockStatus, validDecoyDone)},
    {@"long",	@"invalidDecoyDone", 1, offsetof(BlockStatus, invalidDecoyDone)},
	{@"long",	@"sidesDone", 1, offsetof(BlockStatus, sidesDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{@"float",	@"invalidChangeDeg", 1, offsetof(BlockStatus, invalidChangeDeg)},
	{nil}};

LLDataDef stimDescDef[] = {
	{@"long",	@"stimType", 1, offsetof(StimDesc, stimType)},
	{@"long",	@"stimFrames", 1, offsetof(StimDesc, stimFrames)},
	{@"float",	@"contrastPC", 2, offsetof(StimDesc, contrastPC)},
	{@"float",	@"directionDeg", 2, offsetof(StimDesc, directionDeg)},
    {@"boolean",@"isTarget", 1, offsetof(StimDesc, isTarget)},
	{nil}};

LLDataDef trialSideDef[] = {
	{@"long",	@"oriIndices", kStimTypes, offsetof(TrialSide, oriIndices)},
	{@"float",	@"oriDegs", kStimTypes, offsetof(TrialSide, oriDegs)},
	{@"float",	@"oriChangeDeg", 1, offsetof(TrialSide, oriChangeDeg)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
	{@"boolean",@"validTrial", 1, offsetof(TrialDesc, validTrial)},
    {@"boolean",@"decoyTrial", 1, offsetof(TrialDesc, decoyTrial)},
    {@"boolean",@"matchTrial", 1, offsetof(TrialDesc, matchTrial)},
    {@"boolean",@"redoingError", 1, offsetof(TrialDesc, redoingError)},
    {@"boolean",@"redoingIncomplete", 1, offsetof(TrialDesc, redoingIncomplete)},
    {@"boolean",@"countMissedTest2", 1, offsetof(TrialDesc, countMissedTest2)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"correctLoc", 1, offsetof(TrialDesc, correctLoc)},
	{@"long",	@"goalLoc", 1, offsetof(TrialDesc, goalLoc)},
    {@"float",	@"goalAlpha", 1, offsetof(TrialDesc, goalAlpha)},
    {@"boolean",@"goalTracksCorrectloc", 1, offsetof(TrialDesc, goalTracksCorrectloc)},
	{@"struct",	@"trialSide", kLocations, offsetof(TrialDesc, trialSide), sizeof(TrialSide), trialSideDef},
	{nil}};

LLDataDef behaviorSettingDef[] = {
	{@"long",	@"blocks", 1, offsetof(BehaviorSetting, blocks)},
	{@"long",	@"intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
    {@"long",	@"intertrialJitterPC", 1, offsetof(BehaviorSetting, intertrialJitterPC)},
	{@"long",	@"acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
	{@"long",	@"fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
	{@"long",	@"fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
	{@"long",	@"fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
	{@"long",	@"responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
	{@"long",	@"tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
	{@"long",	@"maxSaccadeDurMS", 1, offsetof(BehaviorSetting, maxSaccadeDurMS)},
	{@"long",	@"breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
	{@"float",	@"fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
	{@"float",	@"respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
	{nil}};

LLDataDef stimSettingDef[] = {
	{@"long",	@"sampleMS", 1, offsetof(StimSetting, sampleMS)},
    {@"long",	@"testMS", 1, offsetof(StimSetting, testMS)},
    {@"long",	@"interstim1MS", 1, offsetof(StimSetting, interstim1MS)},
    {@"long",	@"interstim2MS", 1, offsetof(StimSetting, interstim2MS)},
	{@"long",	@"stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
	{@"long",	@"interstim1JitterPC", 1, offsetof(StimSetting, interstim1JitterPC)},
    {@"long",	@"interstim2JitterPC", 1, offsetof(StimSetting, interstim2JitterPC)},
	{@"float",	@"stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
	{@"float",	@"driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
	{@"float",	@"contrastPC", 1, offsetof(StimSetting, contrastPC)},
	{@"short",	@"numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
	{@"long",	@"changeScale", 1, offsetof(StimSetting, changeScale)},
	{@"long",	@"orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
	{@"float",	@"maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
	{@"float",	@"minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
    {@"float",	@"goalAlpha", 1, offsetof(StimSetting, goalAlpha)},
	{nil}};

DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition PDEvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"behaviorSetting",	sizeof(BehaviorSetting),{@"struct", @"behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
	{@"stimSetting",		sizeof(StimSetting),	{@"struct", @"stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
// timing parameters
	{@"sampleMS",           sizeof(long),			{@"long"}},
    {@"testMS",             sizeof(long),			{@"long"}},
	{@"interstim1MS",		sizeof(long),			{@"long"}},
    {@"interstim2MS",		sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"fixateMS",			sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
    {@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData),
                                                        eyeWindowStructDef}},

// marking the course of each trial
    {@"goalOn",             0,                      {@"no data"}},
    {@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
    {@"stimulusOffTime",	0,						{@"no data"}},
	{@"stimulusOnTime",		0,						{@"no data"}},
	{@"postSample",         0,						{@"no data"}},
	{@"postTest",           0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"tooFast",			0,						{@"no data"}},
	{@"react",				0,						{@"no data"}},
	{@"fixGrace",			0,						{@"no data"}},
	{@"signalDetectResult", sizeof(long),			{@"long"}},
    {@"incompleteCode",     sizeof(long),			{@"long"}},
    
	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

long			attendLoc = 0;
BlockStatus		blockStatus = {};
BOOL			brokeDuringStim = NO;
PDDigitalOut	*digitalOut = nil;
short           keyCode = -1;
LLTaskPlugIn	*task = nil;
LLScheduleController	*scheduler = nil;
PDStimuli		*stimuli = nil;
long            trialCounter;

@implementation PrefrontalDetection

+ (NSInteger)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	long longValue;
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	signalController = [[PDSignalController alloc] init];
    [dataDoc addObserver:signalController];
    
	spikeController = [[PDSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[PDEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[PDSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[PDXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:PDEvents count:(sizeof(PDEvents) / sizeof(EventDefinition))];
	[PDUtilities announceEvents];
	longValue = 0;
	[[task dataDoc] putEvent:@"reset" withData:&longValue];
	

// Set up the data collector to handle our data types

	[dataController assignSampleData:eyeRXDataAssignment];
	[dataController assignSampleData:eyeRYDataAssignment];
	[dataController assignSampleData:eyeRPDataAssignment];
	[dataController assignSampleData:eyeLXDataAssignment];
	[dataController assignSampleData:eyeLYDataAssignment];
	[dataController assignSampleData:eyeLPDataAssignment];
	[dataController assignTimestampData:spikeDataAssignment];
	[dataController assignTimestampData:VBLDataAssignment];
	[dataController assignDigitalInputDevice:@"Synthetic"];
	[dataController assignDigitalOutputDevice:@"Synthetic"];
	collectorTimer = [NSTimer scheduledTimerWithTimeInterval:0.025 target:self 
			selector:@selector(dataCollect:) userInfo:nil repeats:YES];
	[dataDoc addObserver:stateSystem];
    [stateSystem startWithCheckIntervalMS:5];				// Start the experiment state system
	
	active = YES;
}

// The following function is called after the nib has finished loading.  It is the correct
// place to initialize nib related components, such as menus.

- (void)awakeFromNib;
{
	if (actionsMenuItem == nil) {
		actionsMenuItem = [[NSMenuItem alloc] init]; 
		[actionsMenu setTitle:@"Actions"];
		[actionsMenuItem setSubmenu:actionsMenu];
		[actionsMenuItem setEnabled:YES];
	}
	if (settingsMenuItem == nil) {
		settingsMenuItem = [[NSMenuItem alloc] init]; 
		[settingsMenu setTitle:@"Settings"];
		[settingsMenuItem setSubmenu:settingsMenu];
		[settingsMenuItem setEnabled:YES];
	}
}

- (void)dataCollect:(NSTimer *)timer;
{
	NPData *data;
    NSPoint newEyeDeg;
    float eyeFilter = [[task defaults] floatForKey:@"PDEyeFilter"];
	
	if ((data = [dataController dataOfType:@"eyeLXData"]) != nil) {
		[dataDoc putEvent:@"eyeLXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeLYData"]) != nil) {
        [dataDoc putEvent:@"eyeLYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kLeftEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		newEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kLeftEye] forEye:kLeftEye];
        currentEyesDeg[kLeftEye].x = newEyeDeg.x * eyeFilter + currentEyesDeg[kLeftEye].x * (1 - eyeFilter);
        currentEyesDeg[kLeftEye].y = newEyeDeg.y * eyeFilter + currentEyesDeg[kLeftEye].y * (1 - eyeFilter);
	}
	if ((data = [dataController dataOfType:@"eyeLPData"]) != nil) {
		[dataDoc putEvent:@"eyeLPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"eyeRXData"]) != nil) {
		[dataDoc putEvent:@"eyeRXData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].x = *(short *)([data bytes] + [data length] - sizeof(short));
	}
	if ((data = [dataController dataOfType:@"eyeRYData"]) != nil) {
		[dataDoc putEvent:@"eyeRYData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
		currentEyesUnits[kRightEye].y = *(short *)([data bytes] + [data length] - sizeof(short));
		newEyeDeg = [[task eyeCalibrator] degPointFromUnitPoint:currentEyesUnits[kRightEye] forEye:kRightEye];
        currentEyesDeg[kRightEye].x = newEyeDeg.x * eyeFilter + currentEyesDeg[kRightEye].x * (1 - eyeFilter);
        currentEyesDeg[kRightEye].y = newEyeDeg.y * eyeFilter + currentEyesDeg[kRightEye].y * (1 - eyeFilter);
	}
	if ((data = [dataController dataOfType:@"eyeRPData"]) != nil) {
		[dataDoc putEvent:@"eyeRPData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"VBLData"]) != nil) {
		[dataDoc putEvent:@"VBLData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
	if ((data = [dataController dataOfType:@"spikeData"]) != nil) {
		[dataDoc putEvent:@"spikeData" withData:(Ptr)[data bytes] lengthBytes:[data length]];
	}
}
	
// Stop data collection and shut down the plug in

- (void)deactivate:(id)sender;
{
	if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[collectorTimer invalidate];
    [dataDoc removeObserver:stateSystem];
    [dataDoc removeObserver:signalController];
    [dataDoc removeObserver:spikeController];
    [dataDoc removeObserver:eyeXYController];
    [dataDoc removeObserver:summaryController];
    [dataDoc removeObserver:xtController];
	[dataDoc clearEventDefinitions];

// Remove Actions and Settings menus from menu bar
	 
	[[NSApp mainMenu] removeItem:settingsMenuItem];
	[[NSApp mainMenu] removeItem:actionsMenuItem];

// Release all the display windows

    [signalController close];
    [signalController release];
    [spikeController close];
    [spikeController release];
    [eyeXYController deactivate];			// requires a special call
    [eyeXYController release];
    [summaryController close];
    [summaryController release];
    [xtController close];
    [xtController release];
    [[controlPanel window] close];
	
	active = NO;
}

- (void)dealloc;
{
	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
	}
	[[NSNotificationCenter defaultCenter] removeObserver:self]; 

    [[task dataDoc] removeObserver:stateSystem];
    [stateSystem release];
	
	[actionsMenuItem release];
	[settingsMenuItem release];
	[scheduler release];
	[stimuli release];
	[digitalOut release];
	[controlPanel release];
	[taskStatus release];
    [topLevelObjects release];

	[super dealloc];
}

//-(PDDigitalOut *)digitalOut;
//{
//	return digitalOut;
//}

- (void)doControls:(NSNotification *)notification;
{
	if ([[notification name] isEqualToString:LLTaskModeButtonKey]) {
		[self doRunStop:self];
	}
	else if ([[notification name] isEqualToString:LLJuiceButtonKey]) {
		[self doJuice:self];
	}
	if ([[notification name] isEqualToString:LLResetButtonKey]) {
		[self doReset:self];
	}
}

- (IBAction)doFixSettings:(id)sender;
{
	[stimuli doFixSettings];
}

- (IBAction)doGoalSettings:(id)sender;
{
	[stimuli doGoalSettings];
}

- (IBAction)doGabor0Settings:(id)sender;
{
	[stimuli doGabor0Settings];
}

- (IBAction)doGabor1Settings:(id)sender;
{
	[stimuli doGabor1Settings];
}

- (IBAction)doJuice:(id)sender;
{
	long juiceMS;
	NSSound *juiceSound;
    
	if ([sender respondsToSelector:@selector(juiceMS)]) {                   // was this initiated by endTrial?
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];        //   ask endTrial for reward size
	}
	else {                                                                  // otherwise it's keyboard or mouse driven
		juiceMS = [[task defaults] integerForKey:PDRewardValidHitMSKey];    // use valid hit size
	}
    [[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
    if (juiceMS > 0) {
        juiceSound = [NSSound soundNamed:@"Correct"];
        if ([juiceSound isPlaying]) {   // won't play again if it's still playing
            [juiceSound stop];
        }
        [juiceSound play];			// play juice sound
    }
}

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    [PDUtilities requestReset];
}

- (IBAction)doRFMap:(id)sender;
{
	[host performSelector:@selector(switchToTaskWithName:) withObject:@"RFMap"];
}

- (IBAction)doRunStop:(id)sender;
{
	long newMode;
	
    switch ([taskStatus mode]) {
    case kTaskIdle:
		newMode = kTaskRunning;
        break;
    case kTaskRunning:
		newMode = kTaskStopping;
        break;
    case kTaskStopping:
    default:
		newMode = kTaskIdle;
        break;
    }
	[self setMode:newMode];
}

// Overwrite this method to handle OS events.  It should return YES if it consumes the event,
// and must return NO otherwise;

- (BOOL)handleEvent:(NSEvent *)theEvent;
{
	long keyHit;
	
	if ([theEvent type] == NSKeyDown) {
        keyHit = [theEvent keyCode];
        if (keyHit == kDownArrowKey || keyHit == kUpArrowKey) {
            keyCode = keyHit;
            return YES;
        }
	}
	return NO;
}

- (BOOL)handlesEvents;
{
	return ![[task defaults] boolForKey:PDFixateKey];
}


// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NPDictionary *userDefaultsValuesDict;
    BOOL result;
	
	extern long argRand;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]]
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NPDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];
//	[NSValueTransformer
//			setValueTransformer:[[[PDRoundToStimCycle alloc] init] autorelease]
//			forName:@"RoundToStimCycle"];


// Set up to respond to changes to the values

	for (index = 0; keyPaths[index] != nil; index++) {
		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
				options:NSKeyValueObservingOptionNew context:nil];
	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[PDStimuli alloc] init];
	digitalOut = [[PDDigitalOut alloc] init];

// Load the items in the nib

	result = [[NSBundle bundleForClass:[self class]] loadNibNamed:@"PrefrontalDetection" owner:self
                                                  topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
    
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[PDStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"PDControlPanel"];
	[[controlPanel window] setFrameUsingName:@"PDControlPanel"];
	[[controlPanel window] setTitle:@"PrefrontalDetection"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// initilize arg for randUnitInterval()
	srand(time(nil));
	argRand = -1 * abs(rand());
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"PrefrontalDetection";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NPDictionary *)change context:(void *)context;
{
	static BOOL tested = NO;
	NSString *key;
	id newValue;
	long longValue;

	if (!tested) {
		newValue = [change objectForKey:NSKeyValueChangeNewKey];
		if (![[newValue className] isEqualTo:@"NSNull"]) {
			NSLog(@"NSKeyValueChangeNewKey is not NSNull, JHRM needs to change how values are accessed");
		}
		tested = YES;
	}
	key = [keyPath pathExtension];
	if ([key isEqualTo:PDRespTimeMSKey]) {
		longValue = [defaults integerForKey:PDRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:PDSampleMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
//        [PDUtilities requestReset];
	}
    else if ([key isEqualTo:PDTestMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
//        [PDUtilities requestReset];
	}
	else if ([key isEqualTo:PDInterstim1MSKey]) {
		longValue = [defaults integerForKey:PDInterstim1MSKey];
		[dataDoc putEvent:@"interstim1MS" withData:&longValue];
	}
    else if ([key isEqualTo:PDInterstim2MSKey]) {
		longValue = [defaults integerForKey:PDInterstim2MSKey];
		[dataDoc putEvent:@"interstim2MS" withData:&longValue];
	}
	else if ([key isEqualTo:PDOrientationChangesKey] || [key isEqualTo:PDMaxDirChangeDegKey] ||
				[key isEqualTo:PDMinDirChangeDegKey] || [key isEqualTo:PDChangeScaleKey] ||
                [key isEqualTo:PDInvalidChangeDegKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:PDChangeArrayKey]) {
		[PDUtilities updateBlockStatus];
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	}
	else if ([key isEqualTo:PDFixateMSKey]) {
		longValue = [defaults integerForKey:PDFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:PDStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:PDOrientationChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
    else if ([key isEqualTo:PDGoalAlphaKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
	}
    else if ([key isEqualTo:PDValidRepsKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
        [PDUtilities requestReset];
    }
    else if ([key isEqualTo:PDInvalidRepsKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[PDUtilities getStimSetting]];
        [PDUtilities requestReset];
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
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:PDTaskStatusKey];
	[controlPanel setTaskMode:[taskStatus mode]];
	[dataDoc putEvent:@"taskMode" withData:&newMode];
	switch ([taskStatus mode]) {
	case kTaskRunning:
	case kTaskStopping:
		[runStopMenuItem setKeyEquivalent:@"."];
		break;
	case kTaskIdle:
		[runStopMenuItem setKeyEquivalent:@"r"];
		break;
	default:
		break;
	}
}
// Respond to changes in the stimulus settings

- (void)setWritingDataFile:(BOOL)state;
{
	if ([taskStatus dataFileOpen] != state) {
		[taskStatus setDataFileOpen:state];
		[defaults setInteger:[taskStatus status] forKey:PDTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[PDUtilities announceEvents];
			[controlPanel displayFileName:[[[dataDoc filePath] lastPathComponent] 
												stringByDeletingPathExtension]];
			[controlPanel setResetButtonEnabled:NO];
		}
		else {
			[controlPanel displayFileName:@""];
			[controlPanel setResetButtonEnabled:YES];
		}
	}
}

- (PDStimuli *)stimuli;
{
	return stimuli;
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

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.PDChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:PDChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:PDOrientationChangesKey];

	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:10.0], PDChangeKey,
				nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:PDChangeScaleKey];
	minChange = [defaults floatForKey:PDMinDirChangeDegKey];
	maxChange = [defaults floatForKey:PDMaxDirChangeDegKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);
	for (index = 0; index < changes; index++) {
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
		[changeEntry setDictionary:[changeArray objectAtIndex:index]];
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:PDChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}

	[defaults setObject:changeArray forKey:PDChangeArrayKey];
	[PDUtilities updateBlockStatus];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[PDUtilities requestReset];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.PDChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

@end
