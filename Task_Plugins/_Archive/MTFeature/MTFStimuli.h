/*
MTFStimuli.h
*/

#import "MTF.h"
#import "MTFDigitalOut.h"

@interface MTFStimuli : NSObject {

	BOOL					abortStimuli;
	LLRandomDots			*attendDots;
	LLFixTarget				*cueSpot;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLIntervalMonitor 		*monitor;
	LLRandomDots 			*nullDots;
	LLRandomDots			*preferredDots;
	short					selectTable[kMaxContrasts][kMaxContrasts];
	NSMutableArray			*stimList;
	BOOL					stimulusOn;
	BOOL					targetPresented;
	long					experimentType;
	float					multiplier;
}

- (DisplayParam *)displayParameters;
- (void)doCueSettings;
- (void)doDotsSettings;
- (void)doFixSettings;
- (LLRandomDots *)dots;
- (void)dumpStimList;
- (void)erase;
- (LLRandomDots *)initDots:(BOOL)bindDensityAndCoherence;
- (void)insertStimSettingsAtIndex:(long)index trial:(TrialDesc *)pTrial 
	typePreferred:(short)typePreferred typeNull:(short)typeNull typeAttended:(short)typeAttended
	contrastPreferredIndex:(short)cPIndex contrastNullIndex:(short)cNIndex;
- (void)loadDotsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimList:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
- (void)presentStimList;
- (short)randomHighContrastIndex:(short)contrasts;
- (short)randomVisibleContrastIndex:(short)contrasts;
- (void)setCueSpot:(BOOL)state location:(long)loc;
- (void)setFixSpot:(BOOL)state;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)startStimList;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;
- (void)tallyStimuli;
- (BOOL)targetPresented;

@end
