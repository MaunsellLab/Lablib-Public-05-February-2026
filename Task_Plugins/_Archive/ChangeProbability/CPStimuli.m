/*
CPStimuli.m
Stimulus generation for ChangeProbability
December 6, 2009 JHRM
*/

#import "CP.h"
#import "CPStimuli.h"
#import "CPUtilities.h"

#define kDefaultDisplayIndex	1		// Index of stim display when more than one display
#define kMainDisplayIndex		0		// Index of main stimulus display
#define kPixelDepthBits			32		// Depth of pixels in stimulus window
#define	stimWindowSizePix		250		// Height and width of stim window on main display

#define kTargetBlue				0.0
#define kTargetGreen			1.0
#define kMidGray				0.5

#define kAdjusted(color, contrast)  (kMidGray + (color - kMidGray) / 100.0 * contrast)

NSString *stimulusMonitorID = @"ChangeProbability Stimulus";

@implementation CPStimuli

- (void)assignMonitorInterval;
{
    [monitor setTargetIntervalMS:1000.0 / [[task stimWindow] frameRateHz]];
}

- (void) dealloc;
{
	[[task monitorController] removeMonitorWithID:stimulusMonitorID];
	[stimList release];
	[cueSpot release];
	[fixSpot release];
    [targetSpot release];
    [gabor0 release];
    [gabor1 release];
    gabor0 = gabor1 = nil;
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

- (IBAction)doGabor0Settings:(id)sender;
{
	[gabor0 runSettingsDialog];
}

- (IBAction)doGabor1Settings:(id)sender;
{
	[gabor1 runSettingsDialog];
}

- (void)doStimSettings;
{
    [self updateRelevanceTextField];
	[stimSettingsWindow makeKeyAndOrderFront:self];
}

- (void)doTargetSettings;
{
	[targetSpot runSettingsDialog];
}


- (void)dumpStimList;
{	
	NSLog(@"Stim:   On  Off Att Loc List         Type        Dir0    1    2    3  CC0  1    2    3");
//	for (index = validCount = 0; index < (NSInteger)[stimList count]; index++) {
//		[[stimList objectAtIndex:index] getValue:&stimDesc];
//		valid = (stimDesc.listTypes[0] == kValidStim && stimDesc.listTypes[1] == kValidStim && 
//				 stimDesc.listTypes[2] == kValidStim);
//		if (valid) {
//			validCount++;
//		}
//		else if (validOnly) {
//			continue;
//		}
//		NSLog(@"%4ld: %4ld %4ld %2ld %2ld  %2d %2d %2d %2d  %2ld %2ld %2ld %2ld  %4.0f %4.0f %4.0f %4.0f  %4.2f %4.2f %4.2f %4.2f",
//			index, stimDesc.stimOnFrame, stimDesc.stimOffFrame, stimDesc.attendState, stimDesc.attendLoc,
//			  stimDesc.listTypes[kGabor0], stimDesc.listTypes[kGabor1], 
//              stimDesc.listTypes[kGaborFar0], stimDesc.listTypes[kGaborFar1],
//			  stimDesc.stimTypes[kGabor0], stimDesc.stimTypes[kGabor1], 
//              stimDesc.stimTypes[kGaborFar0], stimDesc.stimTypes[kGaborFar1], 
//			  stimDesc.directionsDeg[kGabor0], stimDesc.directionsDeg[kGabor1], 
//              stimDesc.directionsDeg[kGaborFar0], stimDesc.directionsDeg[kGaborFar1], 
//			  stimDesc.centerContrast[kGabor0], stimDesc.centerContrast[kGabor1],
//              stimDesc.centerContrast[kGaborFar0], stimDesc.centerContrast[kGaborFar1]);
//	}
//	NSLog(@"%3ld valid stimuli\n", validCount);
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
	return gabor0;
}

- (id)init;
{
    if ((self = [super initWithWindowNibName:@"CPStimuli"]) == nil) {
		return nil;
	}
	[self window];							// Force the window to load now

	monitor = [[[LLIntervalMonitor alloc] initWithID:stimulusMonitorID
                                         description:@"Stimulus frame intervals"] autorelease];
	[self assignMonitorInterval];
	[[task monitorController] addMonitor:monitor];
	stimList = [[NSMutableArray alloc] init];
	
// Create and initialize a gabor stimulus

	gabor0 = [[LLGabor alloc] init];
    [self initGabor:gabor0 prefix:@"CPGabor0"];
	gabor1 = [[LLGabor alloc] init];
    [self initGabor:gabor1 prefix:@"CPGabor1"];
	cueSpot = [[LLFixTarget alloc] init];
	[cueSpot bindValuesToKeysWithPrefix:@"CPCue"];
	fixSpot = [[LLFixTarget alloc] init];
	[fixSpot bindValuesToKeysWithPrefix:@"CPFix"];
	targetSpot = [[LLFixTarget alloc] init];
	[targetSpot bindValuesToKeysWithPrefix:@"CPTarget"];

// Register for notifications about changes to the gabor settings

	return self;
}

- (LLGabor *)leftGabor;
{
    return gabor0;
}

- (void)initGabor:(LLGabor *)gabor prefix:(NSString *)prefixString;
{
    [gabor setDisplays:[[task stimWindow] displays] displayIndex:[[task stimWindow] displayIndex]];
//    [gabor removeKeysFromBinding:[NSArray arrayWithObjects:LLGaborDirectionDegKey, nil]];
    [gabor bindValuesToKeysWithPrefix:prefixString];
}

- (LLIntervalMonitor *)monitor {

	return monitor;
}

- (void)presentStimuli;
{
    long gaborFrame, stimDurFrames;
    float gabor0DirectionDeg, gabor1DirectionDeg;
    NSAutoreleasePool *threadPool;
    BOOL sampleStimulus = (stimulusCode == kSampleOnCode);

    threadPool = [[NSAutoreleasePool alloc] init];		// create a threadPool for this thread
	[LLSystemUtil setThreadPriorityPeriodMS:1.0 computationFraction:0.250 constraintFraction:1.0];
	[monitor reset];
	
// Set up the stimulus calibration, including the offset then present the stimulus sequence

	[[task stimWindow] lock];
	[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
	[[task stimWindow] scaleDisplay];

// Set up the gabors

    gabor0DirectionDeg = [gabor0 directionDeg];             // save for restore
    gabor1DirectionDeg = [gabor1 directionDeg];
    [gabor0 setSpatialPhaseDeg:0.0];
    [gabor0 setTemporalFreqHz:0.0];
    [gabor0 setTemporalPhaseDeg:0.0];						// same odd phase
    [gabor1 setSpatialPhaseDeg:0.0];
    [gabor1 setTemporalFreqHz:0.0];
    [gabor1 setTemporalPhaseDeg:0.0];						// same odd phase
    if (sampleStimulus) {
        stimDurFrames = [[task defaults] integerForKey:CPSampleTimeMSKey] / 1000.0 * [[task stimWindow] frameRateHz];
    }
    else {                    // test stimulus -- might be different direction
        stimDurFrames = [[task defaults] integerForKey:CPTestTimeMSKey] / 1000.0 * [[task stimWindow] frameRateHz];
        [gabor0 setDirectionDeg:gabor0DirectionDeg + trial.sideChangeDeg[kLeftLoc]];
        [gabor1 setDirectionDeg:gabor1DirectionDeg + trial.sideChangeDeg[kRightLoc]];
        NSLog(@"Left Change %.0f, Right Change %.0f", trial.sideChangeDeg[kLeftLoc], trial.sideChangeDeg[kRightLoc]);
    }
    for (gaborFrame = 0; !abortStimuli && (gaborFrame < stimDurFrames); gaborFrame++) {
		glClear(GL_COLOR_BUFFER_BIT);
        [gabor0 setFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor0 draw];
        [gabor1 setFrame:[NSNumber numberWithLong:gaborFrame]];	// advance for temporal modulation
        [gabor1 draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		glFinish();
		[monitor recordEvent];
		if (gaborFrame == 0) {                      // put events to mark start of stimuli
            if (stimulusCode == kSampleOnCode) {
                [[task dataDoc] putEvent:@"sampleStimulusOn"];
                [digitalOut outputEvent:stimulusCode withData:kSampleOnCode];
           }
            else {
                [[task dataDoc] putEvent:@"testStimulusOn"];
                [digitalOut outputEvent:stimulusCode withData:kTestOnCode];
           }
			[[task dataDoc] putEvent:@"stimulusOn" withData:&trial.trialCount];
		}
    }

// Clear the display and leave the back buffer cleared

    glClear(GL_COLOR_BUFFER_BIT);
    [fixSpot draw];
    [[NSOpenGLContext currentContext] flushBuffer];
	glFinish();
    if (stimulusCode == kSampleOnCode) {
        [[task dataDoc] putEvent:@"sampleStimulusOff"];
        [digitalOut outputEvent:stimulusCode withData:kSampleOffCode];
    }
    else {
        [[task dataDoc] putEvent:@"testStimulusOff"];
        [digitalOut outputEvent:stimulusCode withData:kTestOffCode];
    }
    [[task dataDoc] putEvent:@"stimulusOff" withData:&gaborFrame];
	[[task stimWindow] unlock];
	stimulusOn = abortStimuli = NO;
    [gabor0 setDirectionDeg:gabor0DirectionDeg];            // restore gabor directions
    [gabor1 setDirectionDeg:gabor1DirectionDeg];
    [threadPool release];
}

- (LLGabor *)rightGabor;
{
    return gabor1;
}

- (void)setCueSpot:(BOOL)state location:(long)loc;
{
	LLGabor *cuedGabor = (loc == kLeftLoc) ? gabor0 : gabor1;
	
    [cueSpot setState:state];
	[cueSpot setAzimuthDeg:[cuedGabor azimuthDeg]];					// must use key-value compliant calls
	[cueSpot setElevationDeg:[cuedGabor elevationDeg]];				// must use key-value compliant calls
	if (state) {
		if (trial.currentState == kLeftHigh || trial.currentState == kRightHigh) {
            [cueSpot setForeColor:[NSColor whiteColor]];
        }
        else {
            [cueSpot setForeColor:[NSColor blackColor]];
        }
        [[task stimWindow] lock];
		[[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
		[[task stimWindow] scaleDisplay];
		glClear(GL_COLOR_BUFFER_BIT);
		[cueSpot draw];
		[fixSpot draw];
		[[NSOpenGLContext currentContext] flushBuffer];
		[digitalOut outputEvent:((state) ? kCueOnCode : kCueOffCode) withData:loc]; 
		[[task stimWindow] unlock];
		[[task dataDoc] putEvent:@"cueOn"];
	}
    else {
		[[task dataDoc] putEvent:@"cueOff"];
    }
}

- (void)setFixSpot:(BOOL)state;
{
	[fixSpot setState:state];
	if (state) {
        [[task stimWindow] lock];
        [[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
        [[task stimWindow] scaleDisplay];
        glClear(GL_COLOR_BUFFER_BIT);
        [fixSpot draw];
        [[NSOpenGLContext currentContext] flushBuffer];
        [[task stimWindow] unlock];
		[[task dataDoc] putEvent:@"fixOn"];
	}
    else {
 		[[task dataDoc] putEvent:@"fixOff"];       
    }
}

- (void)setTargetSpots:(BOOL)state location:(long)loc;
{
    LLGabor *probeGabor = (trial.probeSide == kLeftLoc) ? gabor0 : gabor1;
//    NSPoint aziEle;
    
//    NSLog(@"setTargetSpots: probeSide: %ld", trial.probeSide);
	[targetSpot setState:state];
	if (state) {
//        aziEle = [CPUtilities azimuthAndElevationForCorrectResp:trial];
        [targetSpot setForeColor:[NSColor whiteColor]];
        [[task stimWindow] lock];
        [[task stimWindow] setScaleOffsetDeg:[[task eyeCalibrator] offsetDeg]];
        [[task stimWindow] scaleDisplay];
        glClear(GL_COLOR_BUFFER_BIT);
        [targetSpot setAzimuthDeg:[probeGabor azimuthDeg] elevationDeg:[probeGabor elevationDeg]];
        [targetSpot draw];
//        [targetSpot setAzimuthDeg:-aziEle.x elevationDeg:-aziEle.y];
//        [targetSpot draw];
        [fixSpot draw];
        [[NSOpenGLContext currentContext] flushBuffer];
        [[task stimWindow] unlock];
        [[task dataDoc] putEvent:@"targetsOn"];
	}
    else {
        [[task dataDoc] putEvent:@"targetsOff"];
    }
}

- (void)startStimulus:(long)stimCode trialDesc:(TrialDesc)trialDesc;
{
	if (!stimulusOn) {
        trial = trialDesc;
        stimulusOn = YES;
        stimulusCode = stimCode;
        [NSThread detachNewThreadSelector:@selector(presentStimuli) toTarget:self withObject:nil];
	}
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
		while (stimulusOn) {
            [NSThread sleepForTimeInterval:(NSTimeInterval)0.005];
        };
	}
	else {
		[stimuli setFixSpot:NO];
		[self erase];
	}
}

- (void)updateRelevanceTextField;
{
    RepStatus *pR;
    
    [CPUtilities updateBlockStatus:&blockStatus];
    pR = [CPUtilities repStatus:&blockStatus];
    [relevanceText setStringValue:[NSString stringWithFormat:@"Relevance Probability %.2f",
                            (float)pR->validRepsNeeded / (pR->validRepsNeeded + pR->invalidRepsNeeded)]];
}

@end
