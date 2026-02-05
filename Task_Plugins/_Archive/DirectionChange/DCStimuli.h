/*
DCStimuli.h
*/

#import "DC.h"

@interface DCStimuli : NSObject {

	LLGabor 				*nGabor;
	LLGabor 				*pGabor;
	BOOL					abortStimuli;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLIntervalMonitor 		*monitor;
	short					selectTable[kMaxDirChanges];
	NSMutableArray			*stimList;
	BOOL					stimulusOn;
	BOOL					targetPresented;
}

- (void)addStimToList:(TrialDesc *)pTrial center:(short)center surround:(short)surround directionDeg:(float)directionDeg;
- (void)doFixSettings;
- (void)doGaborSettings;
- (void)presentStimList;
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gabor;
- (LLGabor *)initGabor;
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimList:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
//- (short)randomHighContrastIndex:(short)contrasts;
- (short)randomVisibleContrastIndex:(short)contrasts;
- (void)setFixSpot:(BOOL)state;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)startStimList;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;
- (BOOL)targetPresented;

@end
