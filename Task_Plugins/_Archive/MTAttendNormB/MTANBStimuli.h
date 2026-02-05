/*
MTANBStimuli.h
*/

#import "MTANB.h"
#import "MTANBDigitalOut.h"

@interface MTANBStimuli : NSObject {

	BOOL					abortStimuli;
	BOOL					activeTargets[kNumStim];
	LLFixTarget				*cueSpot;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor					*gabors[kNumStim];
	LLIntervalMonitor 		*monitor;
	short					selectTable[kMaxContrasts][kMaxContrasts];
	NSMutableArray			*stimList;
	BOOL					stimulusOn;
	BOOL					targetPresented;
}

- (void)doCueSettings;
- (void)doFixSettings;
- (void)doGaborSettings;
- (void)presentStimList;
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gabor;
- (void)initGabors;
- (void)insertStimSettingsAtIndex:(long)index trial:(TrialDesc *)pTrial types:(short *)types contrastIndices:(short *)cIndices;
- (BOOL)isTargetActiveAtIndex:(long)index;
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimList:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
- (short *)randomHighContrastIndices:(short)contrasts;
- (short *)randomVisibleContrastIndices:(short)contrasts;
- (void)setCueSpot:(BOOL)state location:(long)loc;
- (void)setFixSpot:(BOOL)state;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)startStimList;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;
- (void)tallyStimuli;
- (BOOL)targetPresented;

@end
