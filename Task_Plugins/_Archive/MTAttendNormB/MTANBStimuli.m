/*
MTANBStimuli.m
Stimulus generation for MTAttendNormB
December 6, 2009 JHRM
*/

#import "MTANB.h"
#import "MTANBStimuli.h"
#import "UtilityFunctions.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kMidGray				0.5
#define kPI						(atan(1) * 4)
#define kTargetRed				1.0
#define kDegPerRad				57.295779513

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"MTAttendNormB Stimulus";

@implementation MTANBStimuli

- (void) dealloc;
{
	long g;
	
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[cueSpot release];
	[fixSpot release];
	for (g = 0; g < kNumStim; g++) {
		[gabors[g] release];
		gabors[g] = nil;
	}
    [super dealloc];
}

// Run the cue settings dialog

- (void)doCueSettings;
{
	[cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGaborSettings;
{
	[gabors[kInGabor0] runSettingsDialog];
}

- (void)dumpStimList;
{
	StimDesc stimDesc;
	long index, validCount;
	BOOL valid;
	BOOL validOnly = NO;
	
	NSLog(@"Stim:   On  Off State Loc Typ0 Typ1 Typ2  CI0  CI1  CI2 Dir0 Dir1 Dir2");
	for (index = validCount = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		valid = (stimDesc.types[0] == kValidStim && stimDesc.types[1] == kValidStim && 
				 stimDesc.types[2] == kValidStim);
		if (valid) {
			validCount++;
		}
		else if (validOnly) {
			continue;
		}
		NSLog(@"%4ld: %4ld %4ld %4ld %4ld %4d %4d %4d %4d %4d %4d %4.0f %4.0f %4.0f",
			index, stimDesc.stimOnFrame, stimDesc.stimOffFrame, stimDesc.attendState, stimDesc.attendLoc,
			  stimDesc.types[kInGabor0], stimDesc.types[kInGabor1], stimDesc.types[kOutGabor], 
			  stimDesc.contrastIndices[kInGabor0], stimDesc.contrastIndices[kInGabor1], stimDesc.contrastIndices[kOutGabor], 
			  stimDesc.directionsDeg[kInGabor0], stimDesc.directionsDeg[kInGabor1], stimDesc.directionsDeg[kOutGabor]);
	}
	NSLog(@"%3ld valid stimuli\n", validCount);
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (LLGabor *)gabor;
{
	return gabors[kInGabor0];
}

- (id)init;
{
	float frameRateHz = [[task stimWindow] frameRateHz]; 
	
	if (!(self = [super init])) {
		return nil;
	}
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID 
					description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize a gabor stimulus

	[self initGabors];
	cueSpot = [[LLFixTarget alloc] init];
	[cueSpot bindValuesToKeysWithPrefix:@"MTANBCue"];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"MTANBFix"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (void)initGabors;
{
	long g;
	
	for (g = 0; g < kNumStim; g++) {
		gabors[g] = [[LLGabor alloc] init];				// Create a gabor stimulus
		[gabors[g] setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
		[gabors[g] removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborAzimuthDegKey, LLGaborElevationDegKey, 
								LLGaborDirectionDegKey, LLGaborContrastKey, LLGaborSpatialFreqCPDKey,
								LLGaborSigmaDegKey, LLGaborRadiusDegKey,
								LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
		[gabors[g] bindValuesToKeysWithPrefix:@"MTANB"];
	}
}

- (void)insertStimSettingsAtIndex:(long)index trial:(TrialDesc *)pTrial types:(short *)types 
																	contrastIndices:(short *)cIndices;
{
	long stim, s;
	StimDesc stimDesc;
	float relativeDistContrast = [[task defaults] floatForKey:MTANBRelDistContrastKey];
	BOOL prefNullReversed = (![[task defaults] boolForKey:MTANBTrainingModeKey]) * rand() % 2;
	BOOL trainingMode = [[task defaults] boolForKey:MTANBTrainingModeKey];
	
	stimDesc.attendState = pTrial->attendState;
	stimDesc.attendLoc = pTrial->attendLoc;
	for (stim = 0; stim < kNumStim; stim++) {
		stimDesc.types[stim] = types[stim];
		stimDesc.contrastIndices[stim] = cIndices[stim];
		stimDesc.contrastsPC[stim] = contrastFromIndex(cIndices[stim], pTrial->attendState);
		if (stim != stimDesc.attendLoc && relativeDistContrast < 1.0)	{	// distractor being dimmed
			stimDesc.contrastsPC[stim] *= relativeDistContrast;
		}
		if (trainingMode && stim == stimDesc.attendLoc) {
			stimDesc.contrastsPC[stim] = 100.0;
		}
		
// The direction of RF stimuli is swapped randomly from stim to stim
		
		s = (stim < kOutGabor && prefNullReversed) ? 1 - stim : stim;
		stimDesc.dirTypes[stim] = pTrial->dirTypes[s];
		stimDesc.directionsDeg[stim] = pTrial->directionsDeg[s];
		if (stimDesc.types[stim] == kTargetStim)  {					// make target by adding change for this loc
			if ([[task defaults] boolForKey:MTANBTrainingModeKey]) {
				stimDesc.directionsDeg[stim] += pTrial->targetDirectionChangesDeg[stim];
			}
			else {
				stimDesc.directionsDeg[stim] += ((rand() % 2) * 2 - 1) * pTrial->targetDirectionChangesDeg[stim];
			}
			stimDesc.directionsDeg[stim] += (stimDesc.directionsDeg[stim] > 0.0) ? 0.0 : 360.0;
			stimDesc.directionsDeg[stim] -= (stimDesc.directionsDeg[stim] < 360.0) ? 0.0 : 360.0;
		}
	}
	if (index < 0 || index > [stimList count]) {
		index = [stimList count];
	}
	[stimList insertObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]
		atIndex:index];
}

- (BOOL)isTargetActiveAtIndex:(long)index;
{
	return activeTargets[index];
}

- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
{
	long g;
	NSPoint aziEle;
	
	for (g = 0; g < kNumStim; g++) {
		aziEle = azimuthAndElevationForStimIndex(g);
		[gabors[g] setAzimuthDeg:aziEle.x elevationDeg:aziEle.y];
		if (![[task defaults] boolForKey:MTANBTrainingModeKey]) {
			[gabors[g] setTemporalPhaseDeg:(180.0 * (rand() % 2))];		// random odd phase
		}
		else {
			[gabors[g] setTemporalPhaseDeg:0.0];						// same odd phase
		}
		[gabors[g] setContrast:(pSD->types[g] == kNullStim) ? 0.0 : pSD->contrastsPC[g] / 100.0];
		[gabors[g] setDirectionDeg:pSD->directionsDeg[g]];
	}	
}

/*
makeStimList()

Make a stimulus list for one trial, with the target in the specified targetIndex position 
(0 based counting).  The list is constructed so that each RF stimulus contrast pairing
appears n times before any appears (n+1).  In the simplest case, we just draw n unused entries 
from the done table.  If there are fewer than n entries remaining, we take them all, clear 
the table, and then proceed.  We also make a provision for the case where several full table 
worths' will be needed to make the list.  Whenever we take all the entries remaining in the table, 
we simply draw them in order and then use shuffleStimList() to randomize their order.  Shuffling 
does not span the borders between successive doneTables, to ensure that each stimulus pairing will 
be presented n times before any appears n + 1 times, even if each appears several times within 
one trial.

Two types of padding stimuli are used.  Padding stimuli are inserted in the list after the target, so
that the stream of stimuli continues through the reaction time.  Padding stimuli are also optionally
put at the start of the trial.  This is so the first few stimulus presentations, which might have 
response transients, are not counted.  The number of padding stimuli at the end of the trial is 
determined by stimRateHz and reactTimeMS.  The number of padding stimuli at the start of the trial
is determined by rate of presentation and stimLeadMS.  Note that it is possible to set parameters 
so that there will never be anything except targets and padding stimuli (e.g., with a short 
maxTargetS and a long stimLeadMS).

*/

- (void)makeStimList:(TrialDesc *)pTrial;
{
	long targetIndex, instructTrial, numDistractor, attendLoc;
	long c0, c1, t, contrasts, in0Start, in1Start, stim, s, sectionStart, frontPadStim, nextStimOnFrame;
	long stimDurFrames, interDurFrames, stimJitterPC, interJitterPC, stimJitterFrames, interJitterFrames;
	long stimDurBase, interDurBase, remaining, stimListLength, minStimDone;
	long *targetIndices;
	short types[kNumStim], cIndices[kNumStim];
	float stimRateHz, frameRateHz;
	StimDesc stimDesc;
	
	attendLoc = pTrial->attendLoc;
	stimListLength = pTrial->numStim;
	instructTrial = pTrial->instructTrial;
	
	stimRateHz = 1000.0 / ([[task defaults] integerForKey:MTANBStimDurationMSKey] + 
					[[task defaults] integerForKey:MTANBInterstimMSKey]);

// To make our list, we will first build it up to targetIndex, and then add back padding
// characters.  However, targetIndex may be beyond stimListLength.  If that happens, 
// set targetIndex to stimListLength so we can use it as a limit in either case.

	targetIndices = pTrial->targetIndices;
	for (stim = numDistractor = targetIndex = 0; stim < kNumStim; stim++) {
		targetIndices[stim] = MIN(stimListLength, targetIndices[stim]);
		if (stim == attendLoc) {
			targetIndex =  targetIndices[stim];
		}
	}
	
// frontPadStim are stimuli at the beginning of the sequence that are not counted
// This serves to eliminate response transients at the start of the sequence.  
// There is always at least one pad stimulus, so that a non-zero contrast
// starting stimulus can be a reference if the target is to come in the second
// position

	frontPadStim = MAX(1, MIN(targetIndex, 
			ceil([[task defaults] integerForKey:MTANBStimLeadMSKey] / 1000.0 * stimRateHz)));

// If distractors are going to appear after the front padding stimuli and before the
// target stimulus, then they will appear among valid stimuli.  We have to make sure that the
// presentation of a distractor is not counted as a valid stimulus.  The easiest way to do
// that is to shorten the stimListLength by the number of distractors, and then inserting the 
// (extra) distractor stimuli after the list has been made.  In this way we make sure that we 
// don't invalidate one of the stimulus presentation that should be valid.

	for (stim = numDistractor = 0; stim < kNumStim; stim++) {		// for each stimulus location
		if (stim == attendLoc) {									//  that isn't the attended location
			continue;
		}
		if (targetIndices[stim] >= frontPadStim && targetIndices[stim] < targetIndex) {
			numDistractor++;
			stimListLength--;
			targetIndex--;
		}
	}

// Count the number of uncompleted conditions in the done table
	
	contrasts = getContrastsPerState(pTrial->attendState);
	for (c0 = 0, minStimDone = LONG_MAX; c0 < contrasts; c0++) {	// copy doneTable, get minimum
		for (c1 = 0; c1 < contrasts; c1++) {
			selectTable[c0][c1] = stimDone[pTrial->attendState][c0][c1];
			minStimDone = MIN(minStimDone, selectTable[c0][c1]);
		}
	}
	for (c0 = remaining = 0; c0 < contrasts; c0++) {				// count number remaining in table
		for (c1 = 0; c1 < contrasts; c1++) {
			selectTable[c0][c1] -= minStimDone;
			remaining += (selectTable[c0][c1] == 0) ? 1 : 0;
		}
	}
	[stimList removeAllObjects];									// clear the stimList in prep for loading
		
// The start of the list must begin with the number of requested padding stimuli.  These are 
// simply taken at random from all stimuli.  We don't scramble this section, because it is random.
// The very first stimulus in the sequence is always a padding stimulus, and we make this highly 
// visible.

	for (stim = 0; stim < frontPadStim; stim++) {
		for (t = 0; t < kNumStim; t++) {
			types[t] = kFrontPadding;
		}
		[self insertStimSettingsAtIndex:-1 trial:pTrial types:types 
						contrastIndices:((stim == 0) ? [self randomHighContrastIndices:contrasts] : 
												   [self randomVisibleContrastIndices:contrasts])];
	}
	
// The next entries into the stim list will be valid stimuli.
	
	for (t = 0; t < kNumStim; t++) {
		types[t] = kValidStim;
	}
	
// If there are fewer than the number of stim we need remaining in the current doneTable,
// pick up all that are there, clearing the table as we go.

	sectionStart = [stimList count];				// start of the current section (for scrambling)
	if (remaining < (targetIndex - sectionStart)) {	// need all remaining in block?
		for (cIndices[0] = 0; cIndices[0] < contrasts; cIndices[0]++) {
			for (cIndices[1] = 0; cIndices[1] < contrasts; cIndices[1]++) {
				if (selectTable[cIndices[0]][cIndices[1]] == 0) {
					cIndices[kOutGabor] = rand() % contrasts;
					[self insertStimSettingsAtIndex:-1 trial:pTrial types:types contrastIndices:cIndices];
				}
				else {
					selectTable[cIndices[0]][cIndices[1]] = 0;
				}
			}
		}
		[self shuffleStimListFrom:sectionStart count:remaining];
	}	
		
// For long trials, we might need more than a complete doneTable's worth of stimuli.
// If that is the case, keep grabbing full image set until we need less than a full table

	sectionStart = [stimList count];
	while ((targetIndex - sectionStart) > contrasts * contrasts) {
		cIndices[kOutGabor] = contrasts - 1;
		for (cIndices[0] = 0; cIndices[0] < contrasts; cIndices[0]++) {
			for (cIndices[1] = 0; cIndices[1] < contrasts; cIndices[1]++) {
				cIndices[kOutGabor] = rand() % contrasts;
				[self insertStimSettingsAtIndex:-1 trial:pTrial types:types contrastIndices:cIndices];
			}
		}
		[self shuffleStimListFrom:sectionStart count:contrasts];
		sectionStart = [stimList count];
	}

// At this point there are enough available entries in selectTable to fill the rest of the stimList.
	
	while ([stimList count] < targetIndex) {
		cIndices[0] = in0Start = (rand() % contrasts);
		cIndices[1] = in1Start = (rand() % contrasts);
		while (selectTable[cIndices[0]][cIndices[1]] != 0) {
			cIndices[0] = (cIndices[0] + 1) % contrasts;
			if (cIndices[0] == in0Start) {
				cIndices[1] = (cIndices[1] + 1) % contrasts;
				if (cIndices[1] == in1Start) {
					break;
				}
			}
		}
		if (selectTable[cIndices[0]][cIndices[1]] > 0) {
			NSLog(@"makeStimList: scanned table without finding empty entry");
		}
		selectTable[cIndices[0]][cIndices[1]]++;
		cIndices[kOutGabor] = rand() % contrasts;
		[self insertStimSettingsAtIndex:-1 trial:pTrial types:types contrastIndices:cIndices];
	}
	
// If this is not a catch trial, load the target stimulus, chosen at random from all non-zero contrasts

	if (targetIndex < stimListLength) {	
		for (stim = 0; stim < kNumStim; stim++) {
			types[stim] = (stim == attendLoc) ? kTargetStim : kValidStim;
		}
		[self insertStimSettingsAtIndex:-1 trial:pTrial types:types contrastIndices:[self randomVisibleContrastIndices:contrasts]];
	}
	
// Load the trailing stimuli.  These are just pulled at random and not tallied or shuffled.

		for (t = 0; t < kNumStim; t++) {
			if ([[task defaults] boolForKey:MTANBTrainingModeKey] && t == attendLoc) {
				types[t] = kTargetStim;
			}
			else {
				types[t] = kBackPadding;
			}
		}
		while ([stimList count] < stimListLength) {
			[self insertStimSettingsAtIndex:-1 trial:pTrial types:types 
							contrastIndices:[self randomVisibleContrastIndices:contrasts]];
	}

// If distractor stimuli are going to appear after the front padding stimuli and before the
// target stimulus, then they will appear among valid stimuli.  We have to make sure that the
// presentation of the distractor is not counted as a valid stimulus.  To do this, we shortened
// the stimListLength by the number of distrators (above).  Now that the list has been made, we need
// to insert any (extra) distractors.  In this way we make sure that we don't invalidate
// one of the stimulus presentation that should be valid.

// If a distractor is off the end of the list, we do nothing.  If it is among the front padding 
// stimuli, or at or beyond the target, we simply set the unattended location stimulus type to a 
// target.  Things are more complicated if a distractor appears after the front padding stimuli, 
// but before the target.  In that case, we will have artificially dropped one stimulus from 
// the list before it was created (above, at the start of the function).  We now insert a 
// distractor stimulus in the correct place, and shove all the remaining stimuli back one 
// position, restoring the list to its proper length.

// Do a distractor that is among valid stimuli
	
	for (stim = 0; stim < kNumStim; stim++) {	// for each stimulus location
		if (stim == attendLoc) {				// target is not a distractor
			continue;
		}
		if (targetIndices[stim] < frontPadStim || targetIndices[stim] >= targetIndex) {
			continue;							// distractor is early or late
		}
		for (t = 0; t < kNumStim; t++) {		// load stimulus types
			types[t] = (t == stim) ? kTargetStim : kValidStim;
		}
		[self insertStimSettingsAtIndex: targetIndices[stim] trial:pTrial types:types
				contrastIndices:[self randomVisibleContrastIndices:contrasts]];
	}

// Place distractor in front or back padding stimuli, or with target

	for (stim = 0; stim < kNumStim; stim++) {
		if (stim == attendLoc || targetIndices[stim] >= [stimList count] ||
						(targetIndices[stim] >= frontPadStim && targetIndices[stim] < targetIndex)) {
			continue;
		}
		[[stimList objectAtIndex:targetIndices[stim]] getValue:&stimDesc];
		stimDesc.types[stim] = kTargetStim;
		stimDesc.directionsDeg[stim] += ((rand() % 2) * 2 - 1) * pTrial->targetDirectionChangesDeg[stim];
		stimDesc.directionsDeg[stim] += (stimDesc.directionsDeg[stim] > 0.0) ? 0.0 : 360.0;
		stimDesc.directionsDeg[stim] -= (stimDesc.directionsDeg[stim] < 360.0) ? 0.0 : 360.0;
		[stimList replaceObjectAtIndex:targetIndices[stim] 
							withObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
	}
		
// Now the list is complete.  We make a pass through the list loading the stimulus presention
// frames.  At the same time, for instruction trials we set all the distractor stimulus types
// to kNull, so nothing will appear there

	frameRateHz = [[task stimWindow] frameRateHz];
	stimJitterPC = [[task defaults] integerForKey:MTANBStimJitterPCKey];
	interJitterPC = [[task defaults] integerForKey:MTANBInterstimJitterPCKey];
	stimDurFrames = [[task defaults] integerForKey:MTANBStimDurationMSKey] / 
					1000.0 * frameRateHz;
	interDurFrames = [[task defaults] integerForKey:MTANBInterstimMSKey] / 1000.0 * frameRateHz;
	stimJitterFrames = stimDurFrames / 100.0 * stimJitterPC;
	interJitterFrames = interDurFrames / 100.0 * interJitterPC;
	stimDurBase = stimDurFrames - stimJitterFrames;
	interDurBase = interDurFrames - interJitterFrames;
	
 	for (stim = nextStimOnFrame = 0; stim < [stimList count]; stim++) {
		[[stimList objectAtIndex:stim] getValue:&stimDesc];
		stimDesc.stimOnFrame = nextStimOnFrame;
		if (stimJitterFrames > 0) {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame + 
					MAX(1, stimDurBase + (rand() % (2 * stimJitterFrames + 1)));
		}
		else {
			stimDesc.stimOffFrame = stimDesc.stimOnFrame +  MAX(1, stimDurFrames);
		}
		if (interJitterFrames > 0) {
			nextStimOnFrame = stimDesc.stimOffFrame + 
				MAX(1, interDurBase + (rand() % (2 * interJitterFrames + 1)));
		}
		else {
			nextStimOnFrame = stimDesc.stimOffFrame + MAX(1, interDurFrames);
		}

// Fix instruction trials

		if (instructTrial) {
			for (s = 0; s < kNumStim; s++) {
				if (s != attendLoc) {
					stimDesc.types[s] = kNullStim;
					stimDesc.directionsDeg[s] = pTrial->directionsDeg[stim];
				}
			}
		}
		[stimList replaceObjectAtIndex:stim withObject:
				[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];
	}
//	[self dumpStimList];
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

- (void)presentStimList;
{
    long trialFrame, gaborFrame, stimIndex, g, loc;
	StimDesc stimDesc;
    NSAutoreleasePool *threadPool;

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset];
	for (loc = 0; loc < kNumStim; loc++) {
		activeTargets[loc] = NO;
	}
	
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the gabors

	for (g = 0; g < kNumStim; g++) {
		[gabors[g] setSpatialFreqCPD:[[task defaults] floatForKey:MTANBSpatialFreqCPDKey]];
		[gabors[g] setTemporalFreqHz:[[task defaults] floatForKey:MTANBSpeedDPSKey] / 
											[[task defaults] floatForKey:MTANBSpatialFreqCPDKey]];
		[gabors[g] setRadiusDeg:[[task defaults] floatForKey:MTANBRadiusDegKey]];
		[gabors[g] setSigmaDeg:[[task defaults] floatForKey:MTANBSigmaDegKey]];
	}
	stimIndex = 0;
	[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
	[self loadGaborsWithStimDesc:&stimDesc];

    for (trialFrame = gaborFrame = 0; !abortStimuli; trialFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if (trialFrame >= stimDesc.stimOnFrame && trialFrame <= stimDesc.stimOffFrame) {
			if (trialFrame < stimDesc.stimOffFrame || [[task defaults] boolForKey:MTANBTrainingModeKey]) {
				for (g = 0; g < kNumStim; g++) {
					[gabors[g] setFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
					[gabors[g] draw];
				}
				gaborFrame++;
			}
		}
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		[monitor recordEvent];

		if (trialFrame == stimDesc.stimOnFrame) {
			[[task dataDoc] putEvent:@"stimulus" withData:&stimDesc];
			[[task dataDoc] putEvent:@"stimulusOn" withData:&trialFrame];
			[digitalOut outputEvent:kPlexonStimulusOn withData:0xFFFF];

			if (stimDesc.types[stimDesc.attendLoc] == kTargetStim) {
				targetPresented = YES;
				[digitalOut outputEvent:kPlexonTargetOn withData:0xFFFF]; 
			}
			for (loc = 0; loc < kNumStim; loc++) {
				activeTargets[loc] = (stimDesc.types[loc] == kTargetStim);
			}
		}
		else if (trialFrame == stimDesc.stimOffFrame) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&trialFrame];
			[digitalOut outputEvent:kPlexonStimulusOff withData:0xFFFF]; 
			
			if (++stimIndex >= [stimList count]) {
				break;
			}
			[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
			[self loadGaborsWithStimDesc:&stimDesc];
			if (![[task defaults] boolForKey:MTANBTrainingModeKey]) {
				gaborFrame = 0;
			}
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];
	
// The temporal counterphase might have changed some settings.  We restore these here.

	stimulusOn = abortStimuli = NO;
	for (loc = 0; loc < kNumStim; loc++) {
		activeTargets[loc] = NO;
	}
    [threadPool release];
}

// Return a contrast that is in the upper half of the contrast range

- (short *)randomHighContrastIndices:(short)contrasts;
{
	long stim;
	static short indices[kNumStim];
	
	switch (contrasts) {
		case 1:
		case 2:
			for (stim = 0; stim < kNumStim; stim++) {
				indices[stim] = contrasts / 2;
			}
			break;
		default:
			for (stim = 0; stim < kNumStim; stim++) {
				indices[stim] = (contrasts + 1) / 2 + (rand() % (contrasts / 2));
			}
			break;
	}
	return indices;
}

// Return a random contrast index that will not correspond to 0% contrast

- (short *)randomVisibleContrastIndices:(short)contrasts;
{
	long stim;
	static short indices[kNumStim];
	
	if (contrasts <= 1) {
		for (stim = 0; stim < kNumStim; stim++) {
			indices[stim] = 0;
		}
	}
	else {
		for (stim = 0; stim < kNumStim; stim++) {
			indices[stim] = (rand() % (contrasts - 1)) + 1;
		}
	}
	return indices;
}

- (void)setCueSpot:(BOOL)state location:(long)loc;
{
	NSPoint aziEle;
	
	[cueSpot setState:state];
	aziEle = azimuthAndElevationForStimIndex(loc);
	[cueSpot setAzimuthDeg:aziEle.x];					// must use key-value compliant calls
	[cueSpot setElevationDeg:aziEle.y];					// must use key-value compliant calls	
	if (!stimulusOn) {
		[[task stimWindow] lock];
		[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
		[[task stimWindow] scaleDisplay];
		glClear(GL_COLOR_BUFFER_BIT);
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		[digitalOut outputEvent:((state) ? kPlexonCueOn : kPlexonCueOff) withData:loc]; 
		[[task stimWindow] unlock];
	}
}

- (void)setFixSpot:(BOOL)state;
{
	[fixSpot setState:state];
	if (state) {
		if (!stimulusOn) {
			[[task stimWindow] lock];
			[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
			[[task stimWindow] scaleDisplay];
			glClear(GL_COLOR_BUFFER_BIT);
			[fixSpot draw];
			[[NSOpenGLContext currentContext] flushBuffer];
			[[task stimWindow] unlock];
		}
	}
}

// Shuffle the stimulus sequence by repeated passed along the list and paired substitution

- (void)shuffleStimListFrom:(short)start count:(short)count;
{
	long rep, reps, stim, index, temp, indices[kMaxContrasts * kMaxContrasts];
	NSArray *block;
	
	reps = 5;	
	for (stim = 0; stim < count; stim++) {			// load the array of indices
		indices[stim] = stim;
	}
	for (rep = 0; rep < reps; rep++) {				// shuffle the array of indices
		for (stim = 0; stim < count; stim++) {
			index = rand() % count;
			temp = indices[index];
			indices[index] = indices[stim];
			indices[stim] = temp;
		}
	}
	block = [stimList subarrayWithRange:NSMakeRange(start, count)];
	for (index = 0; index < count; index++) {
		[stimList replaceObjectAtIndex:(start + index) withObject:[block objectAtIndex:indices[index]]];
	}
}

- (void)startStimList;
{
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	targetPresented = NO;
   [NSThread detachNewThreadSelector:@selector(presentStimList) toTarget:self
				withObject:nil];
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
	if (stimulusOn) {
		abortStimuli = YES;
		while (stimulusOn) {};
	}
	else {
		[stimuli setFixSpot:NO];
		[self erase];
	}
}

// Count the stimuli in the StimList as successfully completed

- (void)tallyStimuli;
{
	StimDesc stimDesc;
	long index, validCount;
	short *indices, t;
	BOOL valid;
	
	indices = stimDesc.contrastIndices;
	for (index = validCount = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		for (t = 0, valid = YES; t < kNumStim; t++) {
			valid = (stimDesc.types[t] == kValidStim) ? valid : NO;
		}
		if (valid) {
			stimDone[stimDesc.attendState][indices[kInGabor0]][indices[kInGabor1]]++;
			validCount++;
		}
	}
	NSLog(@"%3ld valid stimulus tallied", validCount);
}

- (BOOL)targetPresented;
{
	return targetPresented;
}

@end
