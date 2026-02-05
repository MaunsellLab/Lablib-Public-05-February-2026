/*
CPStimuli.h
*/

#import "CP.h"
#import "CPDigitalOut.h"

@interface CPStimuli : NSWindowController {

	BOOL					abortStimuli;
	LLFixTarget				*cueSpot;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor					*gabor0;
	LLGabor					*gabor1;
	LLIntervalMonitor 		*monitor;
	NSMutableArray			*stimList;
    long                    stimulusCode;
	BOOL					stimulusOn;
	LLFixTarget				*targetSpot;
    TrialDesc               trial;

	IBOutlet NSTextField	*relevanceText;
	IBOutlet NSWindow		*stimSettingsWindow;
}

- (void)assignMonitorInterval;
- (void)doCueSettings;
- (void)doFixSettings;
- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (void)doStimSettings;
- (void)doTargetSettings;
- (void)presentStimuli;
- (void)dumpStimList;
- (void)erase;
//- (short *)expandStimType:(long)stimType;
- (LLGabor *)gabor;
//- (long)indexForStimTypes:(StimDesc)stimDesc;
- (void)initGabor:(LLGabor *)gabor prefix:(NSString *)prefixString;
- (LLGabor *)leftGabor;
- (LLIntervalMonitor *)monitor;
- (LLGabor *)rightGabor;
- (void)setCueSpot:(BOOL)state location:(long)loc;
- (void)setFixSpot:(BOOL)state;
- (void)setTargetSpots:(BOOL)state location:(long)loc;
- (void)startStimulus:(long)stimCode trialDesc:(TrialDesc)trialDesc;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;
- (void)updateRelevanceTextField;

@end
