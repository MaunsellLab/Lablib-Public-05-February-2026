/*
SDTStimuli.h
*/

#import "SDT.h"

@interface SDTStimuli : NSObject {

	BOOL					abortStimuli;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor 				*gabor1;
	LLGabor 				*gabor0;
	LLIntervalMonitor 		*monitor;
    long                    punishMS;
    BOOL                    punishStimOn;
	short					selectTable[kMaxOriChanges];
    StimDesc                stimDescs[kStimTypes];
	NSMutableArray			*stimList;
    long                    stimType;
	BOOL					stimulusOn;
    LLFixTarget				*targetSpot;
}

- (void)doFixSettings;
- (void)doGabor0Settings;
- (void)doGabor1Settings;
- (void)doOneStimType;
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gabor0;
- (LLGabor *)gabor1;
- (LLGabor *)gaborWithIndex:(long)index;
- (LLGabor *)initGabor;
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimuli:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
- (void)presentStimulus:(long)type;
- (void)setFixSpot:(BOOL)state;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;

@end
