
/*
PDStimuli.m
Stimulus generation for PrefrontalDetection
March 29, 2003 JHRM
*/

#import "PD.h"
#import "PDStimuli.h"
#import "PDDigitalOut.h"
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

NSString *stimulusMonitorID = @"PrefrontalDetection Stimulus";

@implementation PDStimuli

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[fixSpot release];
    [gabor1 release];
    [gabor0 release];
    [goalSpot release];
    [super dealloc];
}

- (void)doFixSettings;
{
	[fixSpot runSettingsDialog];
}

- (void)doGoalSettings;
{
	[goalSpot  runSettingsDialog];
}

- (void)doGabor0Settings;
{
	[gabor0 runSettingsDialog];
}

- (void)doGabor1Settings;
{
	[gabor1 runSettingsDialog];
}

- (void)doOneStimType;
{
    long gaborFrame, frameRateHz;
	float originalDirDeg0, originalDirDeg1;
	double lastFinish = -1;
    NSAutoreleasePool *threadPool;
	
    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	
    // Set up the stimulus calibration, including the offset then present the stimulus sequence
	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];
    
    // Set up the gabors
	originalDirDeg0 = [gabor0 directionDeg];
	originalDirDeg1 = [gabor1 directionDeg];
    
//    originalDirDeg0 = rand() % 180; // Thomas wanted to randomize base orientations every trial (2013-11-21)
//    originalDirDeg1 = rand() % 180;
    
	[self loadGaborsWithStimDesc:&stimDescs[stimType]];
	frameRateHz = [[task stimWindow] frameRateHz];
//    [goalSpot setState:YES];
//    [goalSpot setForeColor:[[goalSpot foreColor] colorWithAlphaComponent:[[task defaults] floatForKey:PDGoalAlphaKey]]];
    for (gaborFrame = 0; !abortStimuli; gaborFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
        [gabor0 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor0 draw];
        [gabor1 directSetFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor1 draw];
        [fixSpot draw];
        [goalSpot draw];
        
//        if (stimType != kSampleStim) {
//            if ([[task defaults] boolForKey:PDTrackCorrectLocKey] || [[task defaults] floatForKey:PDGoalAlphaKey] == 0) {
//                switch (correctLoc) {
//                    case kAttend0:
//                        [goalSpot setAzimuthDeg:[gabor0 azimuthDeg] elevationDeg:[gabor0 elevationDeg]];
//                        break;
//                    case kAttend1:
//                    default:
//                       [goalSpot setAzimuthDeg:[gabor1 azimuthDeg] elevationDeg:[gabor1 elevationDeg]];
//                        break;
//                }
//            }
//            else {
//                switch (goalLoc) {
//                    case 0:
//                        [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal0AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal0EleDegKey]];
//                        break;
//                    case 1:
//                    default:
//                        [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal1AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal1EleDegKey]];
//                        break;
//                }
//            }
//
//            [goalSpot draw];
//        }
		if (lastFinish > 0) {
			if ([LLSystemUtil getTimeS] - lastFinish < 0.002) {
				usleep(2000);
			}
		}
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		lastFinish = [LLSystemUtil getTimeS];
		if (gaborFrame == 0) {
			[monitor reset];
		}
		else {
			[monitor recordEvent];
		}
		if (gaborFrame == 0) {
			[[task dataDoc] putEvent:@"stimulusOn" withData:&stimType];
            [[task dataDoc] putEvent:@"stimulusOnTime"];
            [[task dataDoc] putEvent:@"stimulus" withData:&stimDescs[stimType]];
			[digitalOut outputEvent:kStimulusOnDigitOutCode withData:stimType];
		}
		else if (gaborFrame == stimDescs[stimType].stimFrames) {
			[[task dataDoc] putEvent:@"stimulusOff" withData:&stimType];
            [[task dataDoc] putEvent:@"stimulusOffTime"];
            [digitalOut outputEvent:kStimulusOffDigitOutCode withData:stimType];
            break;
		}
    }
    
    // Clear the display and leave the back buffer cleared
    
    glClear(GL_COLOR_BUFFER_BIT);
//    if (stimType != kSampleStim) {
        [goalSpot draw];
//    }
    [fixSpot draw];                                             // fix spot remains between samples and tests
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
    
	[[task stimWindow] unlock];
	
    // The temporal counterphase might have changed some settings.  We restore these here.
    
	[gabor0 setDirectionDeg:originalDirDeg0];					// Restore gabor directions
	[gabor1 setDirectionDeg:originalDirDeg1];
	stimulusOn = abortStimuli = NO;
    
    [threadPool release];
}

- (void)dumpStimList;
{
	long stim;
	
	NSLog(@"\nIndex Dir0 Dir1");
    for (stim = kSampleStim; stim < kStimTypes; stim++) {
		NSLog(@"%4ld:\t%3.0f \t%3.0f\n", stimDescs[stim].stimType, stimDescs[stim].directionDeg[0],
                                stimDescs[stim].directionDeg[1]);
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
	
	if (!(self = [super init])) {
		return nil;
	}
	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID
                                         description:@"Stimulus frame intervals"] autorelease];
	[[task monitorController] addMonitor:monitor];
	[monitor setTargetIntervalMS:1000.0 / frameRateHz];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize the visual stimuli

	gabor0 = [self initGabor];
	gabor1 = [self initGabor];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"PDFix"];
    goalSpot = [[LLFixTarget alloc] init];
	[goalSpot bindValuesToKeysWithPrefix:@"PDTargetSpot"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)initGabor;
{
	static long counter = 0;
	LLGabor *gabor;
	
	gabor = [[LLGabor alloc] init];				// Create a gabor stimulus
	[gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
//	[gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborDirectionDegKey, 
//					LLGaborTemporalPhaseDegKey, LLGaborContrastKey,
//					LLGaborSpatialPhaseDegKey, LLGaborTemporalFreqHzKey, nil]];
	[gabor bindValuesToKeysWithPrefix:[NSString stringWithFormat:@"PD%ld", counter++]];
	return gabor;
}


- (void)makeStimuli:(TrialDesc *)pTrial; // assigning properties, but not actually drawing until 'doOneStimType'
{
	long stim, loc;
	long sampleFrames, testFrames, sampleJitterPC, sampleJitterFrames;
	float frameRateHz;
    
    frameRateHz = [[task stimWindow] frameRateHz];
	sampleFrames = ceil([[task defaults] integerForKey:PDSampleMSKey] / 1000.0 * frameRateHz);
    testFrames = ceil([[task defaults] integerForKey:PDTestMSKey] / 1000.0 * frameRateHz);
	sampleJitterPC = [[task defaults] integerForKey:PDStimJitterPCKey];
	sampleJitterFrames = round(sampleFrames / 100.0 * sampleJitterPC);
    
    correctLoc = pTrial->correctLoc;                            // save for placing saccade goal
    goalLoc = pTrial->goalLoc;
    
    for (loc = 0; loc < kLocations; loc++) {
        // only sample stimuli jitter
        if (sampleJitterFrames > 0) {
            stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames + (rand() % (sampleJitterFrames + 1)));
        }
        else {
            stimDescs[kSampleStim].stimFrames = MAX(1, sampleFrames);
        }
        
        // test stimuli never jitter
        stimDescs[kTest1Stim].stimFrames = MAX(1, testFrames);
        stimDescs[kTest2Stim].stimFrames = MAX(1, testFrames);
        
        //isTarget
        stimDescs[kSampleStim].isTarget[loc] = NO;
        if (loc == pTrial->correctLoc) {
            if (!pTrial->matchTrial) {
                stimDescs[kTest1Stim].isTarget[loc] = YES;
                stimDescs[kTest2Stim].isTarget[loc] = NO;
            }
            else {
                stimDescs[kTest1Stim].isTarget[loc] = NO;
                stimDescs[kTest2Stim].isTarget[loc] = YES;
            }
        }
        else {
            stimDescs[kTest1Stim].isTarget[loc] = NO;
            stimDescs[kTest2Stim].isTarget[loc] = NO;
        }
        
        // directionDeg (orientation)
        for (stim = kSampleStim; stim < kStimTypes; stim++) {
            stimDescs[stim].stimType = stim;
            stimDescs[stim].directionDeg[loc] = pTrial->trialSide[loc].oriDegs[stim] + ((loc == 0) ? [gabor0 directionDeg] : [gabor1 directionDeg]);
        }
        // contrast
        if (loc == pTrial->correctLoc) {
            stimDescs[kSampleStim].contrastPC[loc] = 100;
            stimDescs[kTest1Stim].contrastPC[loc] = 100;
            stimDescs[kTest2Stim].contrastPC[loc] = 100;
        }
        else {
            stimDescs[kSampleStim].contrastPC[loc] = (pTrial->instructTrial) ? 0.0 : 100;
            stimDescs[kTest1Stim].contrastPC[loc] = 0.0;
            stimDescs[kTest2Stim].contrastPC[loc] = 0.0;
        }
    }
    
//    if ([[task defaults] boolForKey:PDTrackCorrectLocKey] || [[task defaults] floatForKey:PDGoalAlphaKey] == 0) {
//        switch (correctLoc) {
//            case kAttend0:
//                [goalSpot setAzimuthDeg:[gabor0 azimuthDeg] elevationDeg:[gabor0 elevationDeg]];
//                break;
//            case kAttend1:
//            default:
//                [goalSpot setAzimuthDeg:[gabor1 azimuthDeg] elevationDeg:[gabor1 elevationDeg]];
//                break;
//        }
//    }
//    else {
//        switch (goalLoc) {
//            case 0:
//                [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal0AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal0EleDegKey]];
//                break;
//            case 1:
//            default:
//                [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal1AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal1EleDegKey]];
//                break;
//        }
//    }
    
    switch (goalLoc) {
        case -1:
        default:
            switch (correctLoc) {
                case kAttend0:
                    [goalSpot setAzimuthDeg:[gabor0 azimuthDeg] elevationDeg:[gabor0 elevationDeg]];
                    break;
                case kAttend1:
                default:
                    [goalSpot setAzimuthDeg:[gabor1 azimuthDeg] elevationDeg:[gabor1 elevationDeg]];
                    break;
            }
            break;
        case 0:
            [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal0AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal0EleDegKey]];
            break;
        case 1:
            [goalSpot setAzimuthDeg:[[task defaults] floatForKey:PDGoal1AziDegKey] elevationDeg:[[task defaults] floatForKey:PDGoal1EleDegKey]];
            break;
    }
    
//    [self dumpStimList];
    return;
}

- (void)loadGaborsWithStimDesc:(StimDesc *)pPD;
{
	[gabor0 directSetDirectionDeg:pPD->directionDeg[0]];
    [gabor0 directSetContrast:pPD->contrastPC[0] / 100.0];
	[gabor1 directSetDirectionDeg:pPD->directionDeg[1]];
    [gabor1 directSetContrast:pPD->contrastPC[1] / 100.0];
}

- (LLIntervalMonitor *)monitor;
{
	return monitor;
}

- (void)presentStimulus:(long)type;
{
	if (stimulusOn) {
		return;
	}
    stimType = type;
	stimulusOn = YES;
	[NSThread detachNewThreadSelector:@selector(doOneStimType) toTarget:self withObject:nil];
}

- (BOOL)stimulusOn;
{
	return stimulusOn;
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
    else {
        [goalSpot setState:state];
    }
}

- (void)setGoalSpot:(BOOL)state;
{
    [goalSpot setState:state];
    [goalSpot setForeColor:[[goalSpot foreColor] colorWithAlphaComponent:[[task defaults] floatForKey:PDGoalAlphaKey]]];
    if (state) {
        if (!stimulusOn) {
            [[task stimWindow] lock];
            [[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
            [[task stimWindow] scaleDisplay];
            glClear(GL_COLOR_BUFFER_BIT);
            [fixSpot draw];
            [goalSpot draw];
            [[NSOpenGLContext currentContext] flushBuffer];
            [[task stimWindow] unlock];
        }
    }
}

// Stop on-going stimulation and clear the display

- (void)stopAllStimuli;
{
    [stimuli setFixSpot:NO];
	if (stimulusOn) {
		abortStimuli = YES;
		while (stimulusOn) {};
	}
	else {
		[self erase];
	}
}

@end
