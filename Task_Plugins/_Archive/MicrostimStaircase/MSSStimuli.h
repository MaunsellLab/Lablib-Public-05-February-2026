/*
MSSStimuli.h
*/

@interface MSSStimuli : NSObject {

@public
	LLGabor 				*gabor;
@protected
	LLNoise 				*backgroundTexture;
	double					contrast;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	BOOL					makingBackground;
	LLIntervalMonitor 		*monitor;
	BOOL					stimulusOn;
	LLFixTarget				*targetSpot0;
	LLFixTarget				*targetSpot1;
}

- (BOOL)backgroundReady;
- (void)blackScreen;
- (DisplayParam *)displayParameters;
- (void)doMakeBackground;
- (void)doStimulusPresentation;
- (void)erase;
- (void)makeNewBackground;
- (LLIntervalMonitor *)monitor;
- (void)runContrast:(double)stimContrast duration:(long)stimDurationMS;
- (void)setFixSpot:(BOOL)state;
- (void)setTargets:(BOOL)state contrast0:(long)contrast0 contrast1:(long)contrast1;
- (BOOL)stimulusOn;

@end
