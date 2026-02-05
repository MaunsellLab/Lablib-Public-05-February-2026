/*
OCStimuli2.m
Stimulus generation for OrientationChange
This version differs form OCStimuli primarily in having continuous stimuli, rather than flashed stimuli
June 5, 2011 JHRM
*/

#import "OC.h"
#import "OCStimuli2.h"
#import "UtilityFunctions.h"
#import "OCDigitalOut.h"
#import <unistd.h>

#define kDefaultDisplayIndex	1	 	// Index of stim display when more than one display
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

NSString *stimulusMonitorID = @"OrientationChange Stimulus";

@implementation OCStimuli2

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[cueSpot release];
	[fixSpot release];
    [gabor1 release];
    [gabor0 release];
    [super dealloc];
}

- (void)doCueSettings;
{
	[cueSpot runSettingsDialog];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGabor0Settings:(id)sender;
{
	[gabor0 runSettingsDialog];
}

- (void)doGabor1Settings:(id)sender;
{
	[gabor1 runSettingsDialog];
}

- (IBAction)doRoundStimCycles:(id)sender;
{
    long requestedTimeMS, allowedTimeMS;
	float stimulusPeriodMS;
	float temporalFreqHz = [[task defaults] floatForKey:OCTemporalFreqHzKey];
    
    if (temporalFreqHz == 0) {
        return;
    }
	stimulusPeriodMS = 1000.0 / temporalFreqHz;
    requestedTimeMS = [sender intValue];
    allowedTimeMS = lroundf(MAX(1L, lroundf((float)requestedTimeMS / stimulusPeriodMS)) * stimulusPeriodMS);
    
    if (requestedTimeMS != allowedTimeMS) {
        [sender setIntegerValue:allowedTimeMS];
        if (sender == maxTargetMSTextField) {
            [[task defaults] setInteger:allowedTimeMS forKey:OCMaxTargetMSKey];
        }
        else if (sender == minTargetMSTextField) {
            [[task defaults] setInteger:allowedTimeMS forKey:OCMinTargetMSKey];
        }
        [stimulusDurationMessage setStringValue:
                [NSString stringWithFormat:@"Rounding to match stimulus cycle (%.0f ms)", stimulusPeriodMS]];
        requestReset();                                 // Displays need updates when min or max changes
    }
    else {
        [stimulusDurationMessage setStringValue:@" "];
    }
    if (sender == maxTargetMSTextField) {
        [[task dataDoc] putEvent:@"maxTargetTimeMS" withData:(void *)&allowedTimeMS];
    }
    else if (sender == minTargetMSTextField) {
        [[task dataDoc] putEvent:@"minTargetTimeMS" withData:(void *)&allowedTimeMS];
    }
}

- (void)doStimSettings;
{
    [stimulusDurationMessage setStringValue:@" "];
    [temporalFreqMessage setStringValue:@" "];
    [maxTargetMSTextField setIntValue:(int)[[task defaults] integerForKey:OCMaxTargetMSKey]];
    [minTargetMSTextField setIntValue:(int)[[task defaults] integerForKey:OCMinTargetMSKey]];
    [temporalFreqTextField setFloatValue:[[task defaults] floatForKey:OCTemporalFreqHzKey]];
	[stimSettingsWindow makeKeyAndOrderFront:self];
	[self doTemporalFreq:self];
}

- (void)doTemporalFreq:(id)sender;
{
	long halfPeriodFrames;
	float compliantTemporalFreqHz;
	
	float requestedTemporalFreqHz = [temporalFreqTextField floatValue];
	float frameRateHz = [[task stimWindow] frameRateHz]; 
	
    if (requestedTemporalFreqHz == 0.0) {
        [[task defaults] setFloat:requestedTemporalFreqHz forKey:OCTemporalFreqHzKey];
		[temporalFreqMessage setStringValue:@" "];
        return;
    }
	halfPeriodFrames = MAX(2, round(frameRateHz / (requestedTemporalFreqHz * 2)));	// force zero crossings
	compliantTemporalFreqHz = 1.0 / ((1.0 / frameRateHz) * 2 * halfPeriodFrames);
	[temporalFreqTextField setFloatValue:compliantTemporalFreqHz];
    [[task defaults] setFloat:compliantTemporalFreqHz forKey:OCTemporalFreqHzKey];
    if (halfPeriodFrames == 2) {
        [temporalFreqMessage setStringValue:[NSString stringWithFormat:@"Maximum is 4 %.1f Hz frames", frameRateHz]];
    }
    else {
        [temporalFreqMessage setStringValue:((fabs(compliantTemporalFreqHz - requestedTemporalFreqHz) > 0.01) ?
             [NSString stringWithFormat:@"Rounded to %ld %.1f Hz frames", 2 * halfPeriodFrames, frameRateHz] : @" ")];
    }
    [self doRoundStimCycles:maxTargetMSTextField];
    [self doRoundStimCycles:minTargetMSTextField];
}

- (void)dumpStimList;
{
	StimDesc stimDesc;
	long index;
	
	NSLog(@"cIndex stim0Type stim1Type stimOnFrame stimOffFrame");
	for (index = 0; index < [stimList count]; index++) {
		[[stimList objectAtIndex:index] getValue:&stimDesc];
		NSLog(@"%4ld:\t%4d \t%4d\t %ld %ld", index, stimDesc.stim0Type, stimDesc.stim1Type,
			stimDesc.stimOnFrame, stimDesc.stimOffFrame);
	}
	NSLog(@"\n");
}

- (void)erase;
{
	[[task stimWindow] lock];
    glClearColor(kMidGray, kMidGray, kMidGray, 0);
    glClear(GL_COLOR_BUFFER_BIT);
	[[NSOpenGLContext currentContext] flushBuffer];
	[[task stimWindow] unlock];
}

- (LLGabor *)gabor0;
{
	return gabor0;
}

- (LLGabor *)gabor1;
{
	return gabor1;
}

- (LLGabor *)gaborWithIndex:(long)index;
{
	switch (index) {
	case 0:
		return gabor0;
		break;
	case 1:
		return gabor1;
		break;
	default:
		return nil;
		break;
	}
	return nil;
}

- (id)init;
{
	float frameRateHz = [[task stimWindow] frameRateHz]; 
	
    if ((self = [super initWithWindowNibName:@"OCStimuli2"]) == nil) {
		return nil;
	}
	[self window];							// Force the window to load now
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID description:@"Stimulus frame intervals"] 
               autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize the visual stimuli

	gabor0 = [self initGabor];
	gabor1 = [self initGabor];
	cueSpot = [[LLFixTarget alloc] init];
	[cueSpot bindValuesToKeysWithPrefix:@"OCCue"];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"OCFix"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)initGabor;
{
	static long counter = 0;
	LLGabor *gabor;
	
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborTemporalPhaseDegKey, LLGaborContrastKey,
					LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
	[gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"OC%ld", counter++]];
	return gabor;
}

- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
{	
	[gabor0 directSetContrast:pSD->contrast0PC / 100.0];
	[gabor0 directSetDirectionDeg:pSD->direction0Deg];
    [gabor0 directSetSpatialFreqCPD:pSD->SF0CPD];
	[gabor0 directSetTemporalPhaseDeg:0.0];				// fix the phase when gabor is continuous
    [gabor0 directSetSpatialPhaseDeg:0.0];

	[gabor1 directSetContrast:pSD->contrast1PC / 100.0];
	[gabor1 directSetDirectionDeg:pSD->direction1Deg];
    [gabor1 directSetSpatialFreqCPD:pSD->SF1CPD];
	[gabor1 directSetTemporalPhaseDeg:0.0];				// fix the phase when gabor is continuous
    [gabor1 directSetSpatialPhaseDeg:0.0];
}

/*
makeStimList()

Make a stimulus list for one trial, with the target in the specified targetIndex position 
(0 based counting).  The list is constructed so that each stimulus contrast
appears n times before any appears (n+1).  In the simplest case, we just draw n unused entries 
from the done table.  If there are fewer than n entries remaining, we take them all, clear 
the table, and then proceed.  We also make a provision for the case where several full table 
worth's will be needed to make the list.  Whenever we take all the entries remaining in the table, 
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
	long stim, nextStimOnFrame;
	float frameRateHz;
	StimDesc stimDesc;
	
	[gabor0 setTemporalFreqHz:pTrial->temporalFreqHz];          // set both gabors to the TF
	[gabor1 setTemporalFreqHz:pTrial->temporalFreqHz];
	frameRateHz = [[task stimWindow] frameRateHz];              // get the frame rate
	[stimList removeAllObjects];                                // flush the stimulus list

// Make a description for each cycle of the stimulus
    
 	for (stim = nextStimOnFrame = 0; stim < pTrial->numCycles; stim++) {

// Set the default values
	
		stimDesc.index = stim;                                  // cycle counter
		stimDesc.stim0Type = kValidStim;                        // default to valid stimulus
		stimDesc.direction0Deg = [gabor0 directionDeg];         // direction of the gabor
		stimDesc.SF0CPD = [gabor0 spatialFreqCPD];              // SF of the gabor
		stimDesc.contrast0PC = 100.0;                           // always 100% contrasts
		stimDesc.stim1Type = kValidStim;
		stimDesc.direction1Deg = [gabor1 directionDeg];
		stimDesc.SF1CPD = [gabor1 spatialFreqCPD];
		stimDesc.contrast1PC = 100.0;
        if (pTrial->taskType == kOri) {
            stimDesc.oriChangeDeg = pTrial->change;
            stimDesc.SFChangeCPD = 0;
        }
        else {
            stimDesc.oriChangeDeg = 0;
            stimDesc.SFChangeCPD = pTrial->change;
        }

// Blank the invalid side for instruction trials

//		if (pTrial->instructTrial) {
//			if (pTrial->correctLoc == kAttend0) {
//				stimDesc.stim1Type = kNullStim;
//				stimDesc.contrast1PC = 0.0;
//			}
//			else {
//				stimDesc.stim0Type = kNullStim;
//				stimDesc.contrast0PC = 0.0;
//			}
//		}

// Otherwise set the invalid gabor to the distractor contrast
		
//		else {
			if (pTrial->attendLoc == kAttend0) {
				stimDesc.contrast1PC = [[task defaults] integerForKey:OCDistContrastPCKey];
			}
			else {
				stimDesc.contrast0PC = [[task defaults] integerForKey:OCDistContrastPCKey];
			}
//		}

// A gabor won't stay at zero contrast if it's temporally modulated
        
        if (stimDesc.contrast0PC == 0) {
            [gabor0 setTemporalFreqHz:0.0];
        }
        if (stimDesc.contrast1PC == 0) {
            [gabor1 setTemporalFreqHz:0.0];
        }
        
// If it's not a catch trial and we're in a target cycle, set the target 

		if (!pTrial->catchTrial) {
			if ((stimDesc.index == pTrial->targetIndex) ||
                        (stimDesc.index > pTrial->targetIndex &&  [[task defaults] boolForKey:OCChangeRemainKey])) {
				if (pTrial->correctLoc == kAttend0) {
					stimDesc.stim0Type = kTargetStim;
                    if (pTrial->taskType == kOri) {
                        stimDesc.direction0Deg += pTrial->change;
                    }
                    else {
                        stimDesc.SF0CPD += pTrial->change;
                    }
				}
				else {
					stimDesc.stim1Type = kTargetStim;
                    if (pTrial->taskType == kOri) {
                        stimDesc.direction1Deg += pTrial->change;
                    }
                    else {
                        stimDesc.SF1CPD += pTrial->change;
                    }
				}
			}
		}

// Load the information about the on and off frames
	
        stimDesc.stimOnFrame = nextStimOnFrame;
		if (pTrial->targetOnTimeMS != 0) {  // special case for temporal freq = 0
            if (stim == 0) {                // stim 0 is the pre-change period
                stimDesc.stimOffFrame = stimDesc.stimOnFrame + pTrial->targetOnTimeMS / 1000.0 * frameRateHz;
            } 
            else {                          // stim 1 is the post-change period, which is as long as the react period
                stimDesc.stimOffFrame = stimDesc.stimOnFrame + 
                                        [[task defaults] integerForKey:OCRespTimeMSKey] / 1000.0 * frameRateHz;
            }
        }
        else {                              // temporally modulated stimuli, each one stim period long
            stimDesc.stimOffFrame = stimDesc.stimOnFrame + pTrial->framesPerCycle - 1;
        }
        nextStimOnFrame = stimDesc.stimOffFrame + 1;
           
// Put the stimulus descriptor into the list

		[stimList addObject:[NSValue valueWithBytes:&stimDesc objCType:@encode(StimDesc)]];

// If this is the target stimulus and we don't have an estimate of target time, save the time

		if ((stimDesc.stim0Type == kTargetStim || stimDesc.stim1Type == kTargetStim) && pTrial->targetOnTimeMS == 0) {
			pTrial->targetOnTimeMS = stimDesc.stimOnFrame / frameRateHz * 1000.0;	// this is a theoretical value
		}
	}
//    [self dumpStimList];
}

- (LLIntervalMonitor *)monitor;
{
	return monitor;
}

- (void)presentStimSequence;
{
    long trialFrame, gaborFrame, stimIndex, interDurFrames;
	double lastFinish = -1;
    float gabor0StartDirectionDeg, gabor1StartDirectionDeg, gabor0StartSFCPD, gabor1StartSFCPD;
	
	StimDesc stimDesc;
    NSAutoreleasePool *threadPool;
	 
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the gabors.  We need to save the original direction in local variables, because we need to use -store
// and -restore before each counterphasing stimulus (include the ones with changed orietations).

	stimIndex = 0;
	gabor0StartDirectionDeg = [[task defaults] floatForKey:@"OC0GaborDirectionDeg"];
	gabor1StartDirectionDeg = [[task defaults] floatForKey:@"OC1GaborDirectionDeg"];
	gabor0StartSFCPD = [[task defaults] floatForKey:@"OC0GaborSpatialFreqCPD"];
	gabor1StartSFCPD = [[task defaults] floatForKey:@"OC1GaborSpatialFreqCPD"];
	[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
	[self loadGaborsWithStimDesc:&stimDesc];
	[gabor0 store];										// initialize for counterphase
	[gabor1 store];
	gaborFrame = 0;
    interDurFrames = 0;

    for (trialFrame = 0; !abortStimuli; trialFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
		if (trialFrame >= stimDesc.stimOnFrame && trialFrame <= stimDesc.stimOffFrame) {
			[gabor0 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
			[gabor0 draw];
			[gabor1 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
			[gabor1 draw];
			gaborFrame++;
		}
		[cueSpot draw];
		[fixSpot draw];
		if (lastFinish > 0) {
			if ([LLSystemUtil getTimeS] - lastFinish < 0.002) {
				usleep(2000);
			}
		}
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		lastFinish = [LLSystemUtil getTimeS];
		if (trialFrame == 0) {
			[monitor reset];
		}
		else {
			[monitor recordEvent];
		}
		if (trialFrame == stimDesc.stimOnFrame) {
            [[task dataController] digitalOutputBitsOn:kStimCycleBit];
			[[task dataDoc] putEvent:@"stimulus" withData:&stimDesc];
			[digitalOut outputEvent:kStimulusOnCode withData:stimIndex];
			if (stimDesc.stim0Type == kTargetStim || stimDesc.stim1Type == kTargetStim) {
                [[task dataDoc] putEvent:@"target" withData:&stimDesc];
                [[task dataController] digitalOutputBitsOn:kTargetBit];
                targetOnTime = [LLSystemUtil getTimeS];
				targetPresented = YES;
			}
            [[task dataController] digitalOutputBitsOff:kStimCycleBit | kTargetBit];
		}
		else if ((trialFrame == stimDesc.stimOffFrame) && (interDurFrames == 0)) {
			[digitalOut outputEvent:kStimulusOffCode withData:stimIndex];
			if (++stimIndex >= [stimList count]) {                          // no stimuli left to present
				break;
			}
            [[task dataController] digitalOutputBitsOn:kStimCycleBit];
			[[stimList objectAtIndex:stimIndex] getValue:&stimDesc];
			[self loadGaborsWithStimDesc:&stimDesc];
            [gabor0 store];										// initialize for counterphase
            [gabor1 store];
			gaborFrame = 0; 
            [[task dataController] digitalOutputBitsOff:kStimCycleBit];
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();

	[[task stimWindow] unlock];
	[gabor0 restore];                       // Counterphase changes settings. Restore before loading next cycle
	[gabor1 restore];
	[gabor0 setDirectionDeg:gabor0StartDirectionDeg];
    [gabor1 setDirectionDeg:gabor1StartDirectionDeg];
	[gabor0 setSpatialFreqCPD:gabor0StartSFCPD];
    [gabor1 setSpatialFreqCPD:gabor1StartSFCPD];
    stimulusOn = abortStimuli = NO;

    [threadPool release];
}

- (void)reportReactionTime;
{
    long reactTimeMS = ([LLSystemUtil getTimeS] - targetOnTime) * 1000.0;
    long halfcycleDurMS = 1000.0 / [[task defaults] floatForKey:OCTemporalFreqHzKey] * 0.5;
    long reactTimeModHalfCycle = reactTimeMS % halfcycleDurMS;
    BOOL middleHalf = (reactTimeModHalfCycle > (0.25 * halfcycleDurMS)) && 
                                        (reactTimeModHalfCycle <= (0.75 * halfcycleDurMS));
    
    if (!targetPresented) {
        return;
    }
    reactTimeSum += (middleHalf) ? 1 : 0;
    reactTimeN++;
    
//    NSLog(@"React time %ld ms; %ld ms mod 1/2 cycle; %2.0f%% mid-half cycle", reactTimeMS, reactTimeModHalfCycle,
//          reactTimeSum * 100.0 / reactTimeN);
    
}

- (void)setCueSpot:(BOOL)state location:(long)loc;
{
    LLGabor *pGabor = (loc == 0) ? gabor0 : gabor1;
	
	[cueSpot setState:state];
	[cueSpot setAzimuthDeg:[pGabor azimuthDeg]];
	[cueSpot setElevationDeg:[pGabor elevationDeg]];	
	if (!stimulusOn) {
		[[task stimWindow] lock];
		[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
		[[task stimWindow] scaleDisplay];
		glClear(GL_COLOR_BUFFER_BIT);
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		[digitalOut outputEvent:((state) ? kCueOnCode : kCueOffCode) withData:loc];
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
	long rep, reps, stim, index, temp, indices[kMaxChanges];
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
		[stimList replaceObjectAtIndex:(start + index) withObject:[block objectAtIndex:index]];
	}
}

- (void)startStimSequence;
{
	if (stimulusOn) {
		return;
	}
	stimulusOn = YES;
	targetPresented = NO;
	[NSThread detachNewThreadSelector:@selector(presentStimSequence) toTarget:self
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

- (BOOL)targetPresented;
{
	return targetPresented;
}

@end
