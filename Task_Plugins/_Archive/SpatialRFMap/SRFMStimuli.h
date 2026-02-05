/*
SRFMStimuli.h
*/

#import "SRFMDigitalOut.h"

@interface SRFMStimuli : NSObject {

	float					fixSizePix;
	LLFixTarget				*fixSpot;
	LLGabor					*gabor;
	BOOL					fixSpotOn;
	DisplayParam			display;
	long					displayIndex;
	long					displayMode;
	LLRandomDots			*dots;
	LLDisplays				*displays;
	LLIntervalMonitor		*monitor;
	BOOL					stimulusOn;
	BOOL					stimVisible;
	BOOL					stopStimulus;
	long					taskType;	
}

- (LLRandomDots *)dots;
- (void)drawFixSpot;
- (void)erase;
- (LLFixTarget *)fixSpot;
- (LLGabor *)gabor;
- (void)initializeStimuli;
- (LLIntervalMonitor *)monitor;
- (void)startStimulus:(NSData *)stimDesc;
- (void)stimulate:(NSData *)stimDesc;
- (BOOL)stimulusOn;
- (void)stopStimulus;

@end
