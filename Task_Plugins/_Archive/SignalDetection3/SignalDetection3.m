//
//  SignalDetection3.m
//  SignalDetection3
//
//  Copyright 2006. All rights reserved.
//

#import "SDR.h"
#import "SignalDetection3.h"
#import "SDRSummaryController.h"
#import "SDRSignalController.h"
#import "SDRSpikeController.h"
#import "SDRXTController.h"
#import "SDRUtilities.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *SDRAcquireMSKey = @"SDRAcquireMS";
NSString *SDRBlockLimitKey = @"SDRBlockLimit";
NSString *SDRBreakPunishMSKey = @"SDRBreakPunishMS";
NSString *SDRCountFAKay = @"SDRCountFA";
NSString *SDRCueMSKey = @"SDRCueMS";
NSString *SDRDoSoundsKey = @"SDRDoSounds";
NSString *SDREyeToUseKey = @"SDREyeToUse";
NSString *SDRFixateKey = @"SDRFixate";
NSString *SDRFixateMSKey = @"SDRFixateMS";
NSString *SDRFixGraceMSKey = @"SDRFixGraceMS";
NSString *SDRFixJitterPCKey = @"SDRFixJitterPC";
NSString *SDRFixWindowWidthDegKey = @"SDRFixWindowWidthDeg";
NSString *SDRIntertrialMSKey = @"SDRIntertrialMS";
NSString *SDRIntertrialJitterPCKey = @"SDRIntertrialJitterPC";
NSString *SDRInvalidDecoyTrialsKey = @"SDRInvalidDecoyTrials";
NSString *SDRInvalidFAPunishMSKey = @"SDRInvalidFAPunishMS";
NSString *SDRInvalidInstructTrialsKey = @"SDRInvalidInstructTrials";
NSString *SDRInvalidMissPunishMSKey = @"SDRInvalidMissPunishMS";
NSString *SDRInvalidRewardAdjustmentMSKey = @"SDRInvalidRewardAdjustmentMS";
NSString *SDRLeftRewardPCKey = @"SDRLeftRewardPC";
NSString *SDRMatchRewardMSKey = @"SDRMatchRewardMS";
NSString *SDRNontargetContrastPCKey = @"SDRNontargetContrastPC";
//NSString *SDRRedoIncompMatchKey = @"SDRRedoIncompMatch";

NSString *SDRRedoIncompValidMatchKey = @"SDRRedoIncompValidMatch";
NSString *SDRRedoIncompInvalidMatchKey = @"SDRRedoIncompInvalidMatch";
NSString *SDRRedoIncompValidNonmatchKey = @"SDRRedoIncompValidNonmatch";
NSString *SDRRedoIncompInvalidNonmatchKey = @"SDRRedoIncompInvalidNonmatch";

NSString *SDRRespSpotSizeDegKey = @"SDRRespSpotSizeDeg";
NSString *SDRRespTimeMSKey = @"SDRRespTimeMS";
NSString *SDRRespWindowWidthDegKey = @"SDRRespWindowWidthDeg";
NSString *SDRRewardInvalidCRMSKey = @"SDRRewardInvalidCRMS";
NSString *SDRRewardInvalidHitMSKey = @"SDRRewardInvalidHitMS";
NSString *SDRRewardValidCRMSKey = @"SDRRewardValidCRMS";
NSString *SDRRewardValidHitMSKey = @"SDRRewardValidHitMS";
NSString *SDRSaccadeTimeMSKey = @"SDRSaccadeTimeMS";
NSString *SDRSpeakRewardKey = @"SDRSpeakReward";
NSString *SDRStimRepsPerBlockKey = @"SDRStimRepsPerBlock";
NSString *SDRTaskStatusKey = @"SDRTaskStatus";
NSString *SDRTooFastMSKey = @"SDRTooFastMS";
NSString *SDRTrialsToBonusKey = @"SDRTrialsToBonus";
NSString *SDRValidDecoyTrialsKey = @"SDRValidDecoyTrials";
NSString *SDRValidFAPunishMSKey = @"SDRValidFAPunishMS";
NSString *SDRValidInstructTrialsKey = @"SDRValidInstructTrials";
NSString *SDRValidMissPunishMSKey = @"SDRValidMissPunishMS";
NSString *SDRValidRewardAdjustmentMSKey = @"SDRValidRewardAdjustmentMS";
//Temporary**
NSString *SDRRewardValidMissMSKey = @"SDRRewardValidMissMS";
NSString *SDRRewardValidFAMSKey = @"SDRRewardValidFAMS";
NSString *SDRRewardInvalidMissMSKey = @"SDRRewardInvalidMissMS";
NSString *SDRRewardInvalidFAMSKey = @"SDRRewardInvalidFAMS";
NSString *SDRDoSideKey = @"SDRDoSide";
NSString *SDRDoRWLossSoundsKey = @"SDRDoRWLossSounds";


// Stimulus Parameters

NSString *SDRSampleMSKey = @"SDRSampleMS";
NSString *SDRTestMSKey = @"SDRTestMS";
NSString *SDRInterstim1MSKey = @"SDRInterstim1MS";
NSString *SDRInterstim2MSKey = @"SDRInterstim2MS";
NSString *SDRStimJitterPCKey = @"SDRStimJitterPC";
NSString *SDRInterstim1JitterPCKey = @"SDRInterstim1JitterPC";
NSString *SDRInterstim2JitterPCKey = @"SDRInterstim2JitterPC";
NSString *SDRInvalidPCKey = @"SDRInvalidPC";
NSString *SDRTargetSpotAlphaKey = @"SDRTargetSpotAlpha";

NSString *SDROrientationChangesKey = @"SDROrientationChanges";          // Private settings
NSString *SDRMaxDirChangeDegKey = @"SDRMaxDirChangeDeg";
NSString *SDRMinDirChangeDegKey = @"SDRMinDirChangeDeg";
NSString *SDRChangeScaleKey = @"SDRChangeScale";

// Visual Stimulus Parameters 

NSString *SDRSpatialPhaseDegKey = @"SDRSpatialPhaseDeg";
NSString *SDRTemporalFreqHzKey = @"SDRTemporalFreqHz";

// Keys for change array

NSString *SDRChangeArrayKey = @"SDRChangeArray";                        // Private settings
NSString *SDRChangeKey = @"change";
NSString *SDRValidRepsKey = @"valid";
NSString *SDRInvalidRepsKey = @"invalid";

NSString *keyPaths[] = {@"values.SDRBlockLimit", @"values.SDRRespTimeMS", @"values.SDRSampleMS", @"values.SDRTestMS",
					@"values.SDRInterstim1MS", @"values.SDRInterstim2MS", @"values.SDRStimRepsPerBlock",
					@"values.SDRFixateMS", @"values.SDRTargetSpotAlpha",
                    @"values.SDRChangeArray", @"values.SDROrientationChanges",@"values.SDRMinDirChangeDeg",
                    @"values.SDRMaxDirChangeDeg", @"values.SDRChangeScale",
					nil};

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"numOri", 1, offsetof(BlockStatus, numOri)},
	{@"float",	@"orientationsDeg", kMaxOriChanges, offsetof(BlockStatus, orientationsDeg)},
    {@"long",	@"validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
    {@"long",	@"invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
    {@"long",	@"repsPerSide", 1, offsetof(BlockStatus, repsPerSide)},
	{@"long",	@"validRepsRemaining",  2 * kMaxOriChanges, offsetof(BlockStatus, validRepsRemaining)},
    {@"long",   @"invalidRepsRemaining", 2 * kMaxOriChanges, offsetof(BlockStatus, invalidRepsRemaining)},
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
//	{@"float",	@"invalidChangeDeg", 1, offsetof(BlockStatus, invalidChangeDeg)},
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
    {@"boolean",@"toBeRedone", 1, offsetof(TrialDesc, toBeRedone)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"correctLoc", 1, offsetof(TrialDesc, correctLoc)},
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
	{@"long",	@"minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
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
    {@"float",	@"targetSpotAlpha", 1, offsetof(StimSetting, targetSpotAlpha)},
	{nil}};

DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition SDREvents[] = {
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
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), fixWindowStructDef}},

// marking the course of each trial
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

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}},
    
    {@"deliveredRewardMS", 	sizeof(long),			{@"long"}}, //reward delivered
};

long            argRand;
long			attendLoc = 0;
BlockStatus		blockStatus = {};
BOOL			brokeDuringStim = NO;
SDRDigitalOut	*digitalOut = nil;
short           keyCode = -1;
BOOL            resetFlag;
LLTaskPlugIn	*task = nil;
LLScheduleController	*scheduler = nil;
SDRStimuli		*stimuli = nil;
long            trialCounter;

@implementation SignalDetection3

+ (NSInteger)version;
{
	return kLLPluginVersion;
}

// Start the method that will collect data from the event buffer

- (void)activate;
{ 
	long index, longValue;
	NSMenu *mainMenu;
	
	if (active) {
		return;
	}

// Set up to respond to changes to the values
    
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
                                                                     options:NSKeyValueObservingOptionNew context:nil];
    }
    
// Insert Actions and Settings menus into menu bar
	 
	mainMenu = [NSApp mainMenu];
	[mainMenu insertItem:actionsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	[mainMenu insertItem:settingsMenuItem atIndex:([mainMenu indexOfItemWithTitle:@"Tasks"] + 1)];
	
// Erase the stimulus display

	[stimuli erase];
	
// Create on-line display windows

	
	[[controlPanel window] orderFront:self];
  
	signalController = [[SDRSignalController alloc] init];
    [dataDoc addObserver:signalController];
    
	spikeController = [[SDRSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[SDREyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[SDRSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[SDRXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:SDREvents count:(sizeof(SDREvents) / sizeof(EventDefinition))];
	[SDRUtilities announceEvents];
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
	NSData *data;
    NSPoint newEyeDeg;
    float eyeFilter = [[task defaults] floatForKey:@"SDREyeFilter"];
	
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
    long index;
    
	if (!active) {
		return;
	}
    [dataController setDataEnabled:[NSNumber numberWithBool:NO]];
    [stateSystem stop];
	[collectorTimer invalidate];
 
    for (index = 0; keyPaths[index] != nil; index++) {
        [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
    }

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
//	long index;
 
	while ([stateSystem running]) {};		// wait for state system to stop, then release it
	
//	for (index = 0; keyPaths[index] != nil; index++) {
//		[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:keyPaths[index]];
//	}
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

//-(SDRDigitalOut *)digitalOut;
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
    float juiceSondVol;
    SEL selector = NSSelectorFromString(@"juiceMS");
	NSSound *juiceSound;
    
	if ([sender respondsToSelector:selector]) {                   // was this initiated by endTrial?
		juiceMS = (long)[sender performSelector:selector];        //   ask endTrial for reward size
	}
	else {                                                                  // otherwise it's keyboard or mouse driven
		juiceMS = [[task defaults] integerForKey:SDRRewardValidHitMSKey];    // use valid hit size
	}
    
     juiceSondVol= log10f(1 + 0.013*juiceMS);
    [[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
    juiceSound = [NSSound soundNamed:@"Correct"];
    
    [juiceSound setVolume: juiceSondVol]; // setting volume of juce sound proportional to the juice amount (Supriya)
    
    if ([juiceSound isPlaying]) {   // won't play again if it's still playing
        [juiceSound stop];
    }
    [juiceSound play];			    // play juice sound
    
    [[task dataDoc] putEvent:@"deliveredRewardMS" withData:&juiceMS]; // Post delivered reward size
    NSLog(@"%ld ms of juice", juiceMS);
}

- (void)doJuiceOff;
{
	[[task dataController] digitalOutputBitsOn:kRewardBit];
}

- (IBAction)doReset:(id)sender;
{
    [SDRUtilities requestReset];
}

- (IBAction)doRFMap:(id)sender;
{
    SEL selector = NSSelectorFromString(@"switchToTaskWithName:");

	[host performSelector:selector withObject:@"RFMap"];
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
	
	if ([theEvent type] == NSEventTypeKeyDown) {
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
	return ![[task defaults] boolForKey:SDRFixateKey];
}


// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
//	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
    BOOL result;
	
	extern long argRand;
	
	task = self;
	
// Register our default settings. This should be done first thing, before the
// nib is loaded, because items in the nib are linked to defaults

	userDefaultsValuesPath = [[NSBundle bundleForClass:[self class]]
						pathForResource:@"UserDefaults" ofType:@"plist"];
	userDefaultsValuesDict = [NSDictionary dictionaryWithContentsOfFile:userDefaultsValuesPath];
	[[task defaults] registerDefaults:userDefaultsValuesDict];
	[NSValueTransformer 
			setValueTransformer:[[[LLFactorToOctaveStepTransformer alloc] init] autorelease]
			forName:@"FactorToOctaveStepTransformer"];
//	[NSValueTransformer
//			setValueTransformer:[[[SDRRoundToStimCycle alloc] init] autorelease]
//			forName:@"RoundToStimCycle"];


// Set up to respond to changes to the values

//	for (index = 0; keyPaths[index] != nil; index++) {
//		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
//				options:NSKeyValueObservingOptionNew context:nil];
//	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[SDRStimuli alloc] init];
	digitalOut = [[SDRDigitalOut alloc] init];

// Load the items in the nib

	result = [[NSBundle bundleForClass:[self class]] loadNibNamed:@"SignalDetection3" owner:self
                                                  topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
    
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[SDRStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"SDRControlPanel"];
	[[controlPanel window] setFrameUsingName:@"SDRControlPanel"];
	[[controlPanel window] setTitle:@"SignalDetection3"];
	[[NSNotificationCenter defaultCenter] addObserver:self 
		selector:@selector(doControls:) name:nil object:controlPanel];
	
// initilize arg for randUnitInterval()
	srand((unsigned int)time(nil));
	argRand = -1 * abs(rand());
}

- (long)mode;
{
	return [taskStatus mode];
}

- (NSString *)name;
{
	return @"SignalDetection3";
}

// The release notes for 10.3 say that the options for addObserver are ignore
// (http://developer.apple.com/releasenotes/Cocoa/AppKit.html).   This means that the change dictionary
// will not contain the new values of the change.  For now it must be read directly from the model

- (void)observeValueForKeyPath:(NSString *)keyPath ofObject:(id)object change:(NSDictionary *)change context:(void *)context;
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
	if ([key isEqualTo:SDRRespTimeMSKey]) {
		longValue = [defaults integerForKey:SDRRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:SDRSampleMSKey] || [key isEqualTo:SDRTestMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDRUtilities getStimSetting]];
	}
	else if ([key isEqualTo:SDRInterstim1MSKey]) {
		longValue = [defaults integerForKey:SDRInterstim1MSKey];
		[dataDoc putEvent:@"interstim1MS" withData:&longValue];
	}
    else if ([key isEqualTo:SDRInterstim2MSKey]) {
		longValue = [defaults integerForKey:SDRInterstim2MSKey];
		[dataDoc putEvent:@"interstim2MS" withData:&longValue];
	}
	else if ([key isEqualTo:SDROrientationChangesKey] || [key isEqualTo:SDRMaxDirChangeDegKey] ||
				[key isEqualTo:SDRMinDirChangeDegKey] || [key isEqualTo:SDRChangeScaleKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:SDRChangeArrayKey]) {
		[SDRUtilities updateBlockStatus];
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
        [SDRUtilities requestReset];
	}
	else if ([key isEqualTo:SDRFixateMSKey]) {
		longValue = [defaults integerForKey:SDRFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:SDRStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:SDROrientationChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
    else if ([key isEqualTo:SDRTargetSpotAlphaKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDRUtilities getStimSetting]];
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
	[defaults setInteger:[taskStatus status] forKey:SDRTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:SDRTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[SDRUtilities announceEvents];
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

- (SDRStimuli *)stimuli;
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

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.SDRChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:SDRChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:SDROrientationChangesKey];
	changeScale = [defaults integerForKey:SDRChangeScaleKey];
	minChange = [defaults floatForKey:SDRMinDirChangeDegKey];
	maxChange = [defaults floatForKey:SDRMaxDirChangeDegKey];
	logMinChange = log(minChange);
	logMaxChange = log(maxChange);

    if (oldChanges > changes) {                         // fewer changes than before, truncate the table
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
    else if (changes > oldChanges) {                    // more changes than before, pad the table
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       [NSNumber numberWithFloat:10.0], SDRChangeKey,
                       [NSNumber numberWithLong:1], SDRValidRepsKey,
                       [NSNumber numberWithLong:0], SDRInvalidRepsKey,
                       nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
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
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:SDRChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}

	[defaults setObject:changeArray forKey:SDRChangeArrayKey];
	[SDRUtilities updateBlockStatus];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[SDRUtilities requestReset];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SDRChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];
}

@end
