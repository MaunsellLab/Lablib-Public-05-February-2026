/*
MSStimuli.h
*/

@interface MSStimuli : NSObject {

@public
	LLGabor 				*gabor;
@protected
	double					contrast;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLIntervalMonitor       *monitor;
	LLFixTarget				*stimuli[2][2][2];
	long					stimulusInterval;
	BOOL					stimulusOn;
	LLFixTarget				*targetSpot0;
	LLFixTarget				*targetSpot1;
}

- (void)blackScreen;
- (DisplayParam *)displayParameters;
//- (void)doStimulusPresentation;
- (void)frameDrawStimuli;
- (void)drawStimuli;
- (void)drawZeroSOA;
- (void)erase;
- (LLIntervalMonitor *)monitor;
- (void)runContrast:(double)stimContrast duration:(long)stimDurationMS interval:(long)interval;
- (void)setFixSpot:(BOOL)state;
- (void)setStimuli:(long)pairIndex whichTilt:(long)tiltIndex toState:(BOOL)state;
- (void)setStimuli:(long)pairIndex whichTilt:(long)tiltIndex toColor:(NSColor *)newColor;
- (void)setTargets:(BOOL)state contrast0:(long)contrast0 contrast1:(long)contrast1;
- (BOOL)stimulusOn;
-(void)configureStimuli;



@end
