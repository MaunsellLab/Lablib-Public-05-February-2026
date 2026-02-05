/*
MSPPStimuli.h
*/

@interface MSPPStimuli : NSObject {
	BOOL					abortFlag;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor 				*gabor0;
	LLGabor 				*gabor1;
	LLIntervalMonitor 		*monitor;
	LLPlaid					*plaid;
	long					stimulusInterval;
	BOOL					stimulusOn;
	LLFixTarget				*targetSpot0;
	LLFixTarget				*targetSpot1;
}

- (void)abort;
- (void)blackScreen;
- (DisplayParam *)displayParameters;
- (void)doStimulation;
//- (void)doStimulusPresentation;
- (void)erase;
- (LLGabor *)gabor0;
- (LLGabor *)gabor1;
- (void)loadGaborsForInterval:(long)interval;
- (void)loadPlaidValues; 
- (LLIntervalMonitor *)monitor;
//- (void)runContrast0:(double)stimContrast0 contrast1:(double)stimContrast1 duration:(long)stimDurationMS 
//						interval:(long)interval;
- (void)runStimuli;
- (void)setFixSpot:(BOOL)state;
- (void)setTargets:(BOOL)state contrast0:(long)contrast0 contrast1:(long)contrast1;
- (BOOL)stimulusOn;

@end
