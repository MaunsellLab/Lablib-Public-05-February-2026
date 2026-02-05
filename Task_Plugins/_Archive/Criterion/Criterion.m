//
//  Criterion.m
//  Criterion
//
//  Copyright 2006. All rights reserved.
//

#import "CR.h"
#import "Criterion.h"
#import "CRSummaryController.h"
#import "CRBehaviorController.h"
#import "CRSignalController.h"
#import "CRSpikeController.h"
#import "CRXTController.h"
#import "CRUtilities.h"

#define		kRewardBit				0x0001

// Behavioral parameters

NSString *CRAcquireMSKey = @"CRAcquireMS";
NSString *CRBlockLimitKey = @"CRBlockLimit";
NSString *CRBreakPunishMSKey = @"CRBreakPunishMS";
NSString *CRChangeScaleKey = @"CRChangeScale";
NSString *CRCatchRewardMSKey = @"CRCatchRewardMS";
NSString *CRCatchTrialPCKey = @"CRCatchTrialPC";
NSString *CRCueMSKey = @"CRCueMS";
NSString *CRDoSoundsKey = @"CRDoSounds";
NSString *CREyeToUseKey = @"CREyeToUse";
NSString *CRFixateKey = @"CRFixate";
NSString *CRFixateMSKey = @"CRFixateMS";
NSString *CRFixGraceMSKey = @"CRFixGraceMS";
NSString *CRFixJitterPCKey = @"CRFixJitterPC";
NSString *CRFixWindowWidthDegKey = @"CRFixWindowWidthDeg";
NSString *CRInstructionTrialsKey = @"CRInstructionTrials";
NSString *CRIntertrialMSKey = @"CRIntertrialMS";
NSString *CRInvalidFAStimPunishMSKey = @"CRInvalidFAStimPunishMS";
NSString *CRInvalidFATimePunishMSKey = @"CRInvalidFATimePunishMS";
NSString *CRInvalidMissTimePunishMSKey = @"CRInvalidMissTimePunishMS";
NSString *CRInvalidPrimingTrialsKey = @"CRInvalidPrimingTrials";
NSString *CRMinTargetMSKey = @"CRMinTargetMS";
NSString *CRMaxTargetMSKey = @"CRMaxTargetMS";
NSString *CRMeanTargetMSKey = @"CRMeanTargetMS";
NSString *CRNontargetContrastPCKey = @"CRNontargetContrastPC";
NSString *CRRespSpotSizeDegKey = @"CRRespSpotSizeDeg";
NSString *CRRespTimeMSKey = @"CRRespTimeMS";
NSString *CRRespWindowWidthDegKey = @"CRRespWindowWidthDeg";
NSString *CRSaccadeTimeMSKey = @"CRSaccadeTimeMS";
NSString *CRSpeakRewardKey = @"CRSpeakReward";
NSString *CRStimRepsPerBlockKey = @"CRStimRepsPerBlock";
NSString *CRStimDistributionKey = @"CRStimDistribution";
NSString *CRStimPunishHzKey = @"CRStimPunishHz";
NSString *CRTaskStatusKey = @"CRTaskStatus";
NSString *CRTooFastMSKey = @"CRTooFastMS";
NSString *CRValidFAStimPunishMSKey = @"CRValidFAStimPunishMS";
NSString *CRValidFATimePunishMSKey = @"CRValidFATimePunishMS";
NSString *CRValidMissTimePunishMSKey = @"CRValidMissTimePunishMS";
NSString *CRValidPrimingTrialsKey = @"CRValidPrimingTrials";

// Stimulus Parameters

NSString *CRInterstimJitterPCKey = @"CRInterstimJitterPC";
NSString *CRInterstimMSKey = @"CRInterstimMS";
NSString *CRStimDurationMSKey = @"CRStimDurationMS";
NSString *CRStimJitterPCKey = @"CRStimJitterPC";
NSString *CROrientationChangesKey = @"CROrientationChanges";
NSString *CRMaxDirChangeDegKey = @"CRMaxDirChangeDeg";
NSString *CRMinDirChangeDegKey = @"CRMinDirChangeDeg";
NSString *CRChangeRemainKey = @"CRChangeRemain";
NSString *CRChangeArrayKey = @"CRChangeArray";

// Visual Stimulus Parameters 

NSString *CRSpatialPhaseDegKey = @"CRSpatialPhaseDeg";
NSString *CRTemporalFreqHzKey = @"CRTemporalFreqHz";

// Keys for change array

NSString *CRChangeKey = @"change";
NSString *CRValidRepsKey = @"validReps";
NSString *CRValidRewardKey = @"validReward";
NSString *CRInvalidRepsKey = @"invalidReps";
NSString *CRInvalidRewardKey = @"invalidReward";

NSString *keyPaths[] = {@"values.CRBlockLimit", @"values.CRRespTimeMS", 
					@"values.CRStimDurationMS", @"values.CRInterstimMS", @"values.CROrientationChanges", 
					@"values.CRMinDirChangeDeg", @"values.CRMaxDirChangeDeg", @"values.CRStimRepsPerBlock",
					@"values.CRMinTargetMS", @"values.CRMaxTargetMS", @"values.CRChangeArray",
					@"values.CRChangeScale", @"values.CRMeanTargetMS", @"values.CRFixateMS",
					nil};

LLDataDef eyeWindowStructDef[] = kLLEyeWindowEventDesc;
LLDataDef gaborStructDef[] = kLLGaborEventDesc;

LLDataDef blockStatusDef[] = {
	{@"long",	@"changes", 1, offsetof(BlockStatus, changes)},
	{@"float",	@"orientationChangeDeg", kMaxOriChanges, offsetof(BlockStatus, orientationChangeDeg)},
	{@"long",	@"validReps", kMaxOriChanges, offsetof(BlockStatus, validReps)},
	{@"long",	@"validRepsDone", kMaxOriChanges, offsetof(BlockStatus, validRepsDone)},
	{@"long",	@"validReward", kMaxOriChanges, offsetof(BlockStatus, validReward)},
	{@"long",	@"invalidReps", kMaxOriChanges, offsetof(BlockStatus, invalidReps)},
	{@"long",	@"invalidRepsDone", kMaxOriChanges, offsetof(BlockStatus, invalidRepsDone)},
	{@"long",	@"invalidReward", kMaxOriChanges, offsetof(BlockStatus, invalidReward)},
	{@"long",	@"instructDone", 1, offsetof(BlockStatus, instructDone)},
    {@"long",	@"instructTrials", 1, offsetof(BlockStatus, instructTrials)},
    {@"long",	@"validPrimingDone", 1, offsetof(BlockStatus, validPrimingDone)},
	{@"long",	@"validPrimingTrials", 1, offsetof(BlockStatus, validPrimingTrials)},
    {@"long",	@"invalidPrimingDone", 1, offsetof(BlockStatus, invalidPrimingDone)},
    {@"long",	@"invalidPrimingTrials", 1, offsetof(BlockStatus, invalidPrimingTrials)},
	{@"long",	@"sidesDone", 1, offsetof(BlockStatus, sidesDone)},
	{@"long",	@"blockLimit", 1, offsetof(BlockStatus, blockLimit)},
	{@"long",	@"blocksDone", 1, offsetof(BlockStatus, blocksDone)},
	{nil}};

LLDataDef stimDescDef[] = {
	{@"long",	@"index", 1, offsetof(StimDesc, index)},
	{@"long",	@"stimOnFrame", 1, offsetof(StimDesc, stimOnFrame)},
	{@"long",	@"stimOffFrame", 1, offsetof(StimDesc, stimOffFrame)},
	{@"short",	@"stim0Type", 1, offsetof(StimDesc, stim0Type)},
	{@"short",	@"stim1Type", 1, offsetof(StimDesc, stim1Type)},
	{@"float",	@"contrast0PC", 1, offsetof(StimDesc, contrast0PC)},
	{@"float",	@"contrast1PC", 1, offsetof(StimDesc, contrast1PC)},
	{@"float",	@"direction0Deg", 1, offsetof(StimDesc, direction0Deg)},
	{@"float",	@"direction1Deg", 1, offsetof(StimDesc, direction1Deg)},
	{@"float",	@"orientationChangeDeg", 1, offsetof(StimDesc, orientationChangeDeg)},
	{nil}};

LLDataDef trialDescDef[] = {
	{@"boolean",@"instructTrial", 1, offsetof(TrialDesc, instructTrial)},
    {@"boolean",@"primingTrial", 1, offsetof(TrialDesc, primingTrial)},
	{@"boolean",@"validTrial", 1, offsetof(TrialDesc, validTrial)},
	{@"boolean",@"catchTrial", 1, offsetof(TrialDesc, catchTrial)},
	{@"long",	@"rewardMS", 1, offsetof(TrialDesc, rewardMS)},
	{@"long",	@"attendLoc", 1, offsetof(TrialDesc, attendLoc)},
	{@"long",	@"correctLoc", 1, offsetof(TrialDesc, correctLoc)},
	{@"long",	@"numStim", 1, offsetof(TrialDesc, numStim)},
	{@"long",	@"targetIndex", 1, offsetof(TrialDesc, targetIndex)},
	{@"long",	@"targetOnTimeMS", 1, offsetof(TrialDesc, targetOnTimeMS)},
	{@"long",	@"orientationChangeIndex", 1, offsetof(TrialDesc, orientationChangeIndex)},
	{@"float",	@"orientationChangeDeg", 1, offsetof(TrialDesc, orientationChangeDeg)},
	{nil}};

LLDataDef behaviorSettingDef[] = {
	{@"long",	@"blocks", 1, offsetof(BehaviorSetting, blocks)},
	{@"long",	@"intertrialMS", 1, offsetof(BehaviorSetting, intertrialMS)},
	{@"long",	@"acquireMS", 1, offsetof(BehaviorSetting, acquireMS)},
	{@"long",	@"fixGraceMS", 1, offsetof(BehaviorSetting, fixGraceMS)},
	{@"long",	@"fixateMS", 1, offsetof(BehaviorSetting, fixateMS)},
	{@"long",	@"fixateJitterPC", 1, offsetof(BehaviorSetting, fixateJitterPC)},
	{@"long",	@"responseTimeMS", 1, offsetof(BehaviorSetting, responseTimeMS)},
	{@"long",	@"tooFastMS", 1, offsetof(BehaviorSetting, tooFastMS)},
	{@"long",	@"minSaccadeDurMS", 1, offsetof(BehaviorSetting, minSaccadeDurMS)},
	{@"long",	@"breakPunishMS", 1, offsetof(BehaviorSetting, breakPunishMS)},
	{@"long",	@"rewardMS", 1, offsetof(BehaviorSetting, rewardMS)},
	{@"float",	@"fixWinWidthDeg", 1, offsetof(BehaviorSetting, fixWinWidthDeg)},
	{@"float",	@"respWinWidthDeg", 1, offsetof(BehaviorSetting, respWinWidthDeg)},
	{nil}};

LLDataDef stimSettingDef[] = {
	{@"long",	@"stimDurationMS", 1, offsetof(StimSetting, stimDurationMS)},
	{@"long",	@"stimDurJitterPC", 1, offsetof(StimSetting, stimDurJitterPC)},
	{@"long",	@"interStimMS", 1, offsetof(StimSetting, interStimMS)},
	{@"long",	@"interStimJitterPC", 1, offsetof(StimSetting, interStimJitterPC)},
	{@"long",	@"stimLeadMS", 1, offsetof(StimSetting, stimLeadMS)},
	{@"float",	@"stimSpeedHz", 1, offsetof(StimSetting, stimSpeedHz)},
	{@"long",	@"stimDistribution", 1, offsetof(StimSetting, stimDistribution)},
	{@"long",	@"minTargetOnTimeMS", 1, offsetof(StimSetting, minTargetOnTimeMS)},
	{@"long",	@"meanTargetOnTimeMS", 1, offsetof(StimSetting, meanTargetOnTimeMS)},
	{@"long",	@"maxTargetOnTimeMS", 1, offsetof(StimSetting, maxTargetOnTimeMS)},
	{@"float",	@"eccentricityDeg", 1, offsetof(StimSetting, eccentricityDeg)},
	{@"float",	@"polarAngleDeg", 1, offsetof(StimSetting, polarAngleDeg)},
	{@"float",	@"driftDirectionDeg", 1, offsetof(StimSetting, driftDirectionDeg)},
	{@"float",	@"contrastPC", 1, offsetof(StimSetting, contrastPC)},
	{@"short",	@"numberOfSurrounds", 1, offsetof(StimSetting, numberOfSurrounds)},
	{@"long",	@"changeScale", 1, offsetof(StimSetting, changeScale)},
	{@"long",	@"orientationChanges", 1, offsetof(StimSetting, orientationChanges)},
	{@"float",	@"maxChangeDeg", 1, offsetof(StimSetting, maxChangeDeg)},
	{@"float",	@"minChangeDeg", 1, offsetof(StimSetting, minChangeDeg)},
	{@"long",	@"changeRemains", 1, offsetof(StimSetting, changeRemains)},
	{nil}};

DataAssignment eyeRXDataAssignment = {@"eyeRXData",     @"Synthetic", 2, 5.0};
DataAssignment eyeRYDataAssignment = {@"eyeRYData",     @"Synthetic", 3, 5.0};
DataAssignment eyeRPDataAssignment = {@"eyeRPData",     @"Synthetic", 4, 5.0};
DataAssignment eyeLXDataAssignment = {@"eyeLXData",     @"Synthetic", 5, 5.0};
DataAssignment eyeLYDataAssignment = {@"eyeLYData",     @"Synthetic", 6, 5.0};
DataAssignment eyeLPDataAssignment = {@"eyeLPData",     @"Synthetic", 7, 5.0};
DataAssignment spikeDataAssignment = {@"spikeData", @"Synthetic", 2, 1};
DataAssignment VBLDataAssignment =   {@"VBLData",	@"Synthetic", 1, 1};	
	
EventDefinition CREvents[] = {
// recorded at start of file, these need to be announced using announceEvents() in UtilityFunctions.m
	{@"gabor0",				sizeof(Gabor),			{@"struct", @"gabor0", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"gabor1",				sizeof(Gabor),			{@"struct", @"gabor1", 1, 0, sizeof(Gabor), gaborStructDef}},
	{@"behaviorSetting",	sizeof(BehaviorSetting),{@"struct", @"behaviorSetting", 1, 0, sizeof(BehaviorSetting), behaviorSettingDef}},
	{@"stimSetting",		sizeof(StimSetting),	{@"struct", @"stimSetting", 1, 0, sizeof(StimSetting), stimSettingDef}},
	{@"eccentricityDeg",	sizeof(float),			{@"float"}},
	{@"polarAngleDeg",		sizeof(float),			{@"float"}},
// timing parameters
	{@"stimDurationMS",		sizeof(long),			{@"long"}},
	{@"interstimMS",		sizeof(long),			{@"long"}},
	{@"stimLeadMS",			sizeof(long),			{@"long"}},
	{@"responseTimeMS",		sizeof(long),			{@"long"}},
	{@"fixateMS",			sizeof(long),			{@"long"}},
	{@"tooFastTimeMS",		sizeof(long),			{@"long"}},
	{@"blockStatus",		sizeof(BlockStatus),	{@"struct", @"blockStatus", 1, 0, sizeof(BlockStatus), blockStatusDef}},
	{@"meanTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"minTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"maxTargetTimeMS",	sizeof(long),			{@"long"}},
	{@"maxTargetIndex",     sizeof(long),			{@"long"}},

// declared at start of each trial	
	{@"trial",				sizeof(TrialDesc),		{@"struct", @"trial", 1, 0, sizeof(TrialDesc), trialDescDef}},
	{@"responseWindow",		sizeof(FixWindowData),	{@"struct", @"responseWindowData", 1, 0, sizeof(FixWindowData), eyeWindowStructDef}},
	{@"wrongWindow",		sizeof(FixWindowData),	{@"struct", @"wrongWindow", 1, 0, sizeof(FixWindowData), eyeWindowStructDef}},

// marking the course of each trial
	{@"preStimuli",			0,						{@"no data"}},
	{@"stimulus",			sizeof(StimDesc),		{@"struct", @"stimDesc", 1, 0, sizeof(StimDesc), stimDescDef}},
	{@"stimulusOffTime",	0,						{@"no data"}},
	{@"stimulusOnTime",		0,						{@"no data"}},
	{@"postStimuli",		0,						{@"no data"}},
	{@"saccade",			0,						{@"no data"}},
	{@"tooFast",			0,						{@"no data"}},
	{@"react",				0,						{@"no data"}},
	{@"fixGrace",			0,						{@"no data"}},
	{@"myTrialEnd",			sizeof(long),			{@"long"}},

	{@"taskMode", 			sizeof(long),			{@"long"}},
	{@"reset", 				sizeof(long),			{@"long"}}, 
};

long			attendLoc = 0;
BlockStatus		blockStatus = {};
BOOL			brokeDuringStim = NO;
CRDigitalOut	*digitalOut = nil;
short           keyCode = -1;
LLTaskPlugIn	*task = nil;
LLScheduleController	*scheduler = nil;
CRStimuli		*stimuli = nil;

@implementation Criterion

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
  
	behaviorController = [[CRBehaviorController alloc] init];
    [dataDoc addObserver:behaviorController];
    
	signalController = [[CRSignalController alloc] init];
    [dataDoc addObserver:signalController];
    
	spikeController = [[CRSpikeController alloc] init];
    [dataDoc addObserver:spikeController];

    eyeXYController = [[CREyeXYController alloc] init];
    [dataDoc addObserver:eyeXYController];

    summaryController = [[CRSummaryController alloc] init];
    [dataDoc addObserver:summaryController];
 
	xtController = [[CRXTController alloc] init];
    [dataDoc addObserver:xtController];

// Set up data events (after setting up windows to receive them)

	[dataDoc defineEvents:[LLStandardDataEvents eventsWithDataDefs] count:[LLStandardDataEvents countOfEventsWithDataDefs]];
	[dataDoc defineEvents:CREvents count:(sizeof(CREvents) / sizeof(EventDefinition))];
	[CRUtilities announceEvents];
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
    float eyeFilter = [[task defaults] floatForKey:@"CREyeFilter"];
	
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
    [dataDoc removeObserver:behaviorController];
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

    [behaviorController close];
    [behaviorController release];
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
    [topLevelObjects release];
	[taskStatus release];
	[super dealloc];
}

//-(CRDigitalOut *)digitalOut;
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
	
	NSSound *juiceSound;
	
	if ([sender respondsToSelector:@selector(juiceMS)]) {
		juiceMS = (long)[sender performSelector:@selector(juiceMS)];
	}
	else {
		juiceMS = [defaults integerForKey:CRCatchRewardMSKey];
	}
	[[task dataController] digitalOutputBitsOff:kRewardBit];
	[scheduler schedule:@selector(doJuiceOff) toTarget:self withObject:nil delayMS:juiceMS];
	if ([[task defaults] boolForKey:CRDoSoundsKey]) {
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
    [CRUtilities requestReset];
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
        //        if ([theEvent modifierFlags] & NSCommandKeyMask) {
        keyHit = [theEvent keyCode];
        if (keyHit == kLeftArrowKey || keyHit == kRightArrowKey || keyHit == kUpArrowKey) {
            keyCode = keyHit;
            return YES;
        }
        //        }
	}
	return NO;
}

- (BOOL)handlesEvents;
{
	return ![[task defaults] boolForKey:CRFixateKey];
}


// After our -init is called, the host will provide essential pointers such as
// defaults, stimWindow, eyeCalibrator, etc.  Only aMSer those are initialized, the
// following method will be called.  We therefore defer most of our initialization here

- (void)initializationDidFinish;
{
	long index;
	NSString *userDefaultsValuesPath;
    NSDictionary *userDefaultsValuesDict;
	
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

	[NSValueTransformer 
			setValueTransformer:[[[CRRoundToStimCycle alloc] init] autorelease]
			forName:@"RoundToStimCycle"];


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
	stimuli = [[CRStimuli alloc] init];
	digitalOut = [[CRDigitalOut alloc] init];

// Load the items in the nib

	[[NSBundle bundleForClass:[self class]] loadNibNamed:@"Criterion" owner:self topLevelObjects:&topLevelObjects];
	[topLevelObjects retain];
	
// Initialize other task objects

	scheduler = [[LLScheduleController alloc] init];
	stateSystem = [[CRStateSystem alloc] init];

// Set up control panel and observer for control panel

	controlPanel = [[LLControlPanel alloc] init];
	[controlPanel setWindowFrameAutosaveName:@"CRControlPanel"];
	[[controlPanel window] setFrameUsingName:@"CRControlPanel"];
	[[controlPanel window] setTitle:@"Criterion"];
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
	return @"Criterion";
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
	if ([key isEqualTo:CRRespTimeMSKey]) {
		longValue = [defaults integerForKey:CRRespTimeMSKey];
		[dataDoc putEvent:@"responseTimeMS" withData:&longValue];
	}
	else if ([key isEqualTo:CRStimDurationMSKey]) {
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[CRUtilities getStimSetting]];
        // [CRUtilities requestReset]; Thomas 2013-11-20
	}
	else if ([key isEqualTo:CRMeanTargetMSKey]) {
		longValue = [defaults integerForKey:CRMeanTargetMSKey];
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[CRUtilities getStimSetting]];
	}
	else if ([key isEqualTo:CRMaxTargetMSKey]) {
		if ([[task defaults] integerForKey:CRStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:CRMinTargetMSKey] +
						([defaults integerForKey:CRMaxTargetMSKey] - [defaults integerForKey:CRMinTargetMSKey]) / 2.0;
            [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:@"values.CRMeanTargetMS"];
			[[task defaults] setInteger: longValue forKey:CRMeanTargetMSKey];
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                     forKeyPath:@"values.CRMeanTargetMS" options:NSKeyValueObservingOptionNew context:nil];
		}
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[CRUtilities getStimSetting]];
        [CRUtilities requestReset];
	}
	else if ([key isEqualTo:CRMinTargetMSKey]) {
		if ([[task defaults] integerForKey:CRStimDistributionKey] == kUniform) {
			longValue = [defaults integerForKey:CRMinTargetMSKey] +
						([defaults integerForKey:CRMaxTargetMSKey] - [defaults integerForKey:CRMinTargetMSKey]) / 2.0;
            [[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self
                    forKeyPath:@"values.CRMeanTargetMS"];
			[[task defaults] setInteger: longValue forKey:CRMeanTargetMSKey];
            [[NSUserDefaultsController sharedUserDefaultsController] addObserver:self
                    forKeyPath:@"values.CRMeanTargetMS" options:NSKeyValueObservingOptionNew context:nil];
		}
        [dataDoc putEvent:@"stimSetting" withData:(Ptr)[CRUtilities getStimSetting]];
        [CRUtilities requestReset];
	}
	else if ([key isEqualTo:CRInterstimMSKey]) {
		longValue = [defaults integerForKey:CRInterstimMSKey];
		[dataDoc putEvent:@"interstimMS" withData:&longValue];
        // [CRUtilities requestReset]; Thomas 2013-11-20
	}
	else if ([key isEqualTo:CROrientationChangesKey] || [key isEqualTo:CRMaxDirChangeDegKey] ||
				[key isEqualTo:CRMinDirChangeDegKey] || [key isEqualTo:CRChangeScaleKey]) {
		[self updateChangeTable];
	}
	else if ([key isEqualTo:CRChangeArrayKey]) {
		[CRUtilities updateBlockStatus];;
		[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	}
	else if ([key isEqualTo:CRFixateMSKey]) {
		longValue = [defaults integerForKey:CRFixateMSKey];
		[[task dataDoc] putEvent:@"fixateMS" withData:&longValue];
	}
	else if ([key isEqualTo:CRStimRepsPerBlockKey]) {
		longValue = [defaults integerForKey:CROrientationChangesKey];
		[dataDoc putEvent:@"stimRepsPerBlock" withData:&longValue];
	}
}

- (DisplayModeParam)requestedDisplayMode;
{
	displayMode.widthPix = 1024;
	displayMode.heightPix = 768;
	displayMode.pixelBits = 32;
	displayMode.frameRateHz = 75;
	return displayMode;
}

- (void)setMode:(long)newMode;
{
	[taskStatus setMode:newMode];
	[defaults setInteger:[taskStatus status] forKey:CRTaskStatusKey];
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
		[defaults setInteger:[taskStatus status] forKey:CRTaskStatusKey];
		if ([taskStatus dataFileOpen]) {
			[CRUtilities announceEvents];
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

- (CRStimuli *)stimuli;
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

	[[NSUserDefaultsController sharedUserDefaultsController] removeObserver:self forKeyPath:@"values.CRChangeArray"];
	changeArray = [NSMutableArray arrayWithArray:[defaults arrayForKey:CRChangeArrayKey]];
	oldChanges = [changeArray count];
	changes = [defaults integerForKey:CROrientationChangesKey];

	if (oldChanges > changes) {
		[changeArray removeObjectsInRange:NSMakeRange(changes, oldChanges - changes)];
	}
	else if (changes > oldChanges) {
		changeEntry = [NSMutableDictionary dictionaryWithObjectsAndKeys:
				[NSNumber numberWithFloat:10.0], CRChangeKey,
                [NSNumber numberWithLong:100], CRValidRepsKey,
                [NSNumber numberWithLong:1], CRValidRewardKey,
				[NSNumber numberWithLong:0], CRInvalidRepsKey,
                [NSNumber numberWithLong:50], CRInvalidRewardKey,
				nil];
		for (index = oldChanges; index < changes; index++) {
			[changeArray addObject:changeEntry];
		}
	}
	changeScale = [defaults integerForKey:CRChangeScaleKey];
	minChange = [defaults floatForKey:CRMinDirChangeDegKey];
	maxChange = [defaults floatForKey:CRMaxDirChangeDegKey];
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
		[changeEntry setObject:[NSNumber numberWithFloat:newValue] forKey:CRChangeKey];
		[changeArray replaceObjectAtIndex:index withObject:changeEntry];
	}

	[defaults setObject:changeArray forKey:CRChangeArrayKey];
	[CRUtilities updateBlockStatus];;
	[[task dataDoc] putEvent:@"blockStatus" withData:&blockStatus];
	[CRUtilities requestReset];
	[[NSUserDefaultsController sharedUserDefaultsController] addObserver:self forKeyPath:@"values.CRChangeArray"
				options:NSKeyValueObservingOptionNew context:nil];

}

@end
