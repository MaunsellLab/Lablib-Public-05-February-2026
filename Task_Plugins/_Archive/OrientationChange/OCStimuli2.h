/*
OCStimuli2.h
*/

#import "OC.h"

@interface OCStimuli2 : NSWindowController {

	BOOL					abortStimuli;
	LLFixTarget				*cueSpot;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor 				*gabor1;
	LLGabor 				*gabor0;
	LLIntervalMonitor 		*monitor;
	short					selectTable[kMaxChanges];
	NSMutableArray			*stimList;
	BOOL					stimulusOn;
    double                  targetOnTime;
    long                    reactTimeSum;
    long                    reactTimeN;
	BOOL					targetPresented;
	
	IBOutlet NSTextField	*stimulusDurationMessage;
	IBOutlet NSTextField	*temporalFreqMessage;
	IBOutlet NSTextField	*temporalFreqTextField;
	IBOutlet NSTextField	*maxTargetMSTextField;
	IBOutlet NSTextField	*minTargetMSTextField;
	IBOutlet NSWindow		*stimSettingsWindow;
}

- (IBAction)doGabor0Settings:(id)sender;
- (IBAction)doGabor1Settings:(id)sender;
- (IBAction)doRoundStimCycles:(id)sender;
- (IBAction)doTemporalFreq:(id)sender;

- (void)doCueSettings;
- (void)doFixSettings;
- (void)doStimSettings;
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gabor0;
- (LLGabor *)gabor1;
- (LLGabor *)gaborWithIndex:(long)index;
- (LLGabor *)initGabor;
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimList:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
- (void)presentStimSequence;
- (void)reportReactionTime;
- (void)setCueSpot:(BOOL)state location:(long)loc;
- (void)setFixSpot:(BOOL)state;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)startStimSequence;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;
- (BOOL)targetPresented;

@end
