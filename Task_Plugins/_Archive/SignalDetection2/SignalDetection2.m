//
//  SignalDetection2.m
//  SignalDetection2
//
//  Copyright 2006. All rights reserved.
//

#import "SDT.h"
#import "SignalDetection2.h"
#import "SDTSummaryController.h"
#import "SDTSignalController.h"
#import "SDTSpikeController.h"
#import "SDTXTController.h"
#import "SDTUtilities.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *SDTAcquireMSKey = @"SDTAcquireMS";
NSString *SDTBlockLimitKey = @"SDTBlockLimit";
NSString *SDTBreakPunishMSKey = @"SDTBreakPunishMS";
NSString *SDTChangeScaleKey = @"SDTChangeScale";
NSString *SDTCountFAKay = @"SDTCountFA";
NSString *SDTCueMSKey = @"SDTCueMS";
NSString *SDTDoSoundsKey = @"SDTDoSounds";
NSString *SDTEyeToUseKey = @"SDTEyeToUse";
NSString *SDTFixateKey = @"SDTFixate";
NSString *SDTFixateMSKey = @"SDTFixateMS";
NSString *SDTFixGraceMSKey = @"SDTFixGraceMS";
NSString *SDTFixJitterPCKey = @"SDTFixJitterPC";
NSString *SDTFixWindowWidthDegKey = @"SDTFixWindowWidthDeg";
NSString *SDTIntertrialMSKey = @"SDTIntertrialMS";
NSString *SDTIntertrialJitterPCKey = @"SDTIntertrialJitterPC";
NSString *SDTInvalidDecoyTrialsKey = @"SDTInvalidDecoyTrials";
NSString *SDTInvalidFAPunishMSKey = @"SDTInvalidFAPunishMS";
NSString *SDTInvalidInstructTrialsKey = @"SDTInvalidInstructTrials";
NSString *SDTInvalidMissPunishMSKey = @"SDTInvalidMissPunishMS";
NSString *SDTInvalidRewardAdjustmentMSKey = @"SDTInvalidRewardAdjustmentMS";
NSString *SDTLeftRewardPCKey = @"SDTLeftRewardPC";
NSString *SDTMatchRewardMSKey = @"SDTMatchRewardMS";
NSString *SDTNontargetContrastPCKey = @"SDTNontargetContrastPC";
NSString *SDTRedoIncompMatchKey = @"SDTRedoIncompMatch";
NSString *SDTRespSpotSizeDegKey = @"SDTRespSpotSizeDeg";
NSString *SDTRespTimeMSKey = @"SDTRespTimeMS";
NSString *SDTRespWindowWidthDegKey = @"SDTRespWindowWidthDeg";
NSString *SDTRewardInvalidCRMSKey = @"SDTRewardInvalidCRMS";
NSString *SDTRewardInvalidHitMSKey = @"SDTRewardInvalidHitMS";
NSString *SDTRewardValidCRMSKey = @"SDTRewardValidCRMS";
NSString *SDTRewardValidHitMSKey = @"SDTRewardValidHitMS";
NSString *SDTSaccadeTimeMSKey = @"SDTSaccadeTimeMS";
NSString *SDTSpeakRewardKey = @"SDTSpeakReward";
NSString *SDTStimRepsPerBlockKey = @"SDTStimRepsPerBlock";
NSString *SDTTaskStatusKey = @"SDTTaskStatus";
NSString *SDTTooFastMSKey = @"SDTTooFastMS";
NSString *SDTTrialsToBonusKey = @"SDTTrialsToBonus";
NSString *SDTValidDecoyTrialsKey = @"SDTValidDecoyTrials";
NSString *SDTValidFAPunishMSKey = @"SDTValidFAPunishMS";
NSString *SDTValidInstructTrialsKey = @"SDTValidInstructTrials";
NSString *SDTValidMissPunishMSKey = @"SDTValidMissPunishMS";
NSString *SDTValidRewardAdjustmentMSKey = @"SDTValidRewardAdjustmentMS";
//Temporary**
NSString *SDTRewardValidMissMSKey = @"SDTRewardValidMissMS";
NSString *SDTRewardValidFAMSKey = @"SDTRewardValidFAMS";
NSString *SDTRewardInvalidMissMSKey = @"SDTRewardInvalidMissMS";
NSString *SDTRewardInvalidFAMSKey = @"SDTRewardInvalidFAMS";



// Stimulus Parameters

NSString *SDTSampleMSKey = @"SDTSampleMS";
NSString *SDTTestMSKey = @"SDTTestMS";
NSString *SDTInterstim1MSKey = @"SDTInterstim1MS";
NSString *SDTInterstim2MSKey = @"SDTInterstim2MS";
NSString *SDTStimJitterPCKey = @"SDTStimJitterPC";
NSString *SDTInterstim1JitterPCKey = @"SDTInterstim1JitterPC";
NSString *SDTInterstim2JitterPCKey = @"SDTInterstim2JitterPC";
NSString *SDTInvalidChangeDegKey = @"SDTInvalidChangeDeg";
NSString *SDTInvalidPCKey = @"SDTInvalidPC";
NSString *SDTOLDInvalidRepsKey = @"SDTInvalidReps";
NSString *SDTOrientationChangesKey = @"SDTOrientationChanges";
NSString *SDTMaxDirChangeDegKey = @"SDTMaxDirChangeDeg";
NSString *SDTMinDirChangeDegKey = @"SDTMinDirChangeDeg";
NSString *SDTTargetSpotAlphaKey = @"SDTTargetSpotAlpha";
NSString *SDTOLDValidRepsKey = @"SDTValidReps";

// Visual Stimulus Parameters 

NSString *SDTSpatialPhaseDegKey = @"SDTSpatialPhaseDeg";
NSString *SDTTemporalFreqHzKey = @"SDTTemporalFreqHz";

// Keys for change array

NSString *SDTChangeArrayKey = @"SDTChangeArray";
NSString *SDTChangeKey = @"change";
NSString *SDTValidRepsKey = @"valid";
NSString *SDTInvalidRepsKey = @"invalid";

NSString *keyPaths[] = {@"values.SDTBlockLimit", @"values.SDTRespTimeMS", @"values.SDTSampleMS", @"values.SDTTestMS",
					@"values.SDTInterstim1MS", @"values.SDTInterstim2MS", @"values.SDTOrientationChanges",
					@"values.SDTMinDirChangeDeg", @"values.SDTMaxDirChangeDeg", @"values.SDTStimRepsPerBlock",
					@"values.SDTChangeArray", @"values.SDTChangeScale", @"values.SDTFixateMS",
                    @"values.SDTInvalidChangeDeg", @"values.SDTTargetSpotAlpha", @"values.SDTValidReps",
                    @"values.SDTInvalidReps",
					nil};

LLDataDef gaborStructDef[] = kLLGaborEventDesc;
LLDataDef fixWindowStructDef[] = kLLEyeWindowEventDesc;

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
	
EventDefinition SDTEvents[] = {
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

long			attendLoc = 0;
BlockStatus		blockStatus = {};
BOOL			brokeDuringStim = NO;
SDTDigitalOut	*digitalOut = nil;
short           keyCode = -1;
LLTaskPlugIn	*task = nil;
LLScheduleController	*scheduler = nil;
SDTStimuli		*stimuli = nil;
long            trialCounter;

@implementation SignalDetection2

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
  
	signalController = [[SDTSignalController alloc] init];
    [dataDoc addObserver:signalController];
    
	spikeController = [[SDTSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[SDTEyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[SDTSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[SDTXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:SDTEvents count:(sizeof(SDTEvents) / sizeof(EventDefinition))];
	[SDTUtilities announceEvents];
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
    float eyeFilter = [[task defaults] floatForKey:@"SDTEyeFilter"];
	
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

//-(SDTDigitalOut *)digitalOut;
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
    
    if ([sender respondsToSelector:selector]) {
        juiceMS = (long)[sender performSelector:selector];
	}
	else {                                                                  // otherwise it's keyboard or mouse driven
		juiceMS = [[task defaults] integerForKey:SDTRewardValidHitMSKey];    // use valid hit size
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
    [SDTUtilities requestReset];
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
	return ![[task defaults] boolForKey:SDTFixateKey];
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
//			setValueTransformer:[[[SDTRoundToStimCycle alloc] init] autorelease]
//			forName:@"RoundToStimCycle"];


// Set up to respond to changes to the values
//
//	for (index = 0; keyPaths[index] != nil; index++) {
//		[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:keyPaths[index]
//				options:NSKeyValueObservingOptionNew context:nil];
//	}
		
// Set up the task mode object.  We need to do this before loading the nib,
// because some items in the nib are bound to the task mode. We also need
// to set the mode, because the value in defaults will be the last entry made
// which is typically kTaskEnding.

	taskStatus = [[LLTaskStatus alloc] init];
	stimuli = [[SDTStimuli alloc] init];
	digitalOut = [[SDTDigitalOut alloc] init];

// Load the items in the nib

	result = [[NSBundle bundleForClass:[self class]] loadNibNamed:@"SignalDetection2" owner:self
                                                  topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
    
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[SDTStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"SDTControlPanel"];
	[[controlPanel window] setFrameUsingName:@"SDTControlPanel"];
	[[controlPanel window] setTitle:@"SignalDetection2"];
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
	return @"SignalDetection2";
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
	if ([key isEqualTo:SDTRespTimeMSKey]) {
		longValue = [defaults integerForKey:SDTRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:SDTSampleMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
//        [SDTUtilities requestReset];
	}
    else if ([key isEqualTo:SDTTestMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
//        [SDTUtilities requestReset];
	}
	else if ([key isEqualTo:SDTInterstim1MSKey]) {
		longValue = [defaults integerForKey:SDTInterstim1MSKey];
		[dataDoc putEvent:@"interstim1MS" withData:&longValue];
	}
    else if ([key isEqualTo:SDTInterstim2MSKey]) {
		longValue = [defaults integerForKey:SDTInterstim2MSKey];
		[dataDoc putEvent:@"interstim2MS" withData:&longValue];
	}
	else if ([key isEqualTo:SDTOrientationChangesKey] || [key isEqualTo:SDTMaxDirChangeDegKey] ||
				[key isEqualTo:SDTMinDirChangeDegKey] || [key isEqualTo:SDTChangeScaleKey] ||
                [key isEqualTo:SDTInvalidChangeDegKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:SDTChangeArrayKey]) {
		[SDTUtilities updateBlockStatus];
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	}
	else if ([key isEqualTo:SDTFixateMSKey]) {
		longValue = [defaults integerForKey:SDTFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:SDTStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:SDTOrientationChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
    else if ([key isEqualTo:SDTTargetSpotAlphaKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
	}
    else if ([key isEqualTo:SDTOLDValidRepsKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
        [SDTUtilities requestReset];
    }
    else if ([key isEqualTo:SDTOLDInvalidRepsKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[SDTUtilities getStimSetting]];
        [SDTUtilities requestReset];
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
	[defaults setInteger:[taskStatus status] forKey:SDTTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:SDTTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[SDTUtilities announceEvents];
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

- (SDTStimuli *)stimuli;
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

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.SDTChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:SDTChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:SDTOrientationChangesKey];

    if (oldChanges > changes) {                         // fewer changes, truncate the table
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
    else if (changes > oldChanges) {                    // more changes, padd the table
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                       [NSNumber numberWithFloat:10.0], SDTChangeKey,
                       [NSNumber numberWithLong:1], SDTValidRepsKey,
                       [NSNumber numberWithLong:0], SDTInvalidRepsKey,
				nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:SDTChangeScaleKey];
	minChange = [defaults floatForKey:SDTMinDirChangeDegKey];
	maxChange = [defaults floatForKey:SDTMaxDirChangeDegKey];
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
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:SDTChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}

	[defaults setObject:changeArray forKey:SDTChangeArrayKey];
	[SDTUtilities updateBlockStatus];
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[SDTUtilities requestReset];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.SDTChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

@end
