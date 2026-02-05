/*
PDStimuli.h
*/

#import "PD.h"

@interface PDStimuli : NSObject {

	BOOL					abortStimuli;
    long                    correctLoc;
	DisplayParam			display;
	long					durationMS;
	float					fixSizePix;
	LLFixTarget				*fixSpot;
	BOOL					fixSpotOn;
	NSArray					*fixTargets;
	LLGabor 				*gabor1;
	LLGabor 				*gabor0;
    long                    goalLoc;
    LLFixTarget				*goalSpot;
	LLIntervalMonitor 		*monitor;
    long                    punishMS;
    BOOL                    punishStimOn;
	short					selectTable[kMaxOriChanges];
    StimDesc                stimDescs[kStimTypes];
	NSMutableArray			*stimList;
    long                    stimType;
	BOOL					stimulusOn;
}

- (void)doFixSettings;
- (void)doGoalSettings;
- (void)doGabor0Settings;
- (void)doGabor1Settings;
- (void)doOneStimType;
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gabor0;
- (LLGabor *)gabor1;
- (LLGabor *)gaborWithIndex:(long)index;
- (LLGabor *)initGabor;
- (void)loadGaborsWithStimDesc:(StimDesc *)pPD;
- (void)makeStimuli:(TrialDesc *)pTrial;
- (LLIntervalMonitor *)monitor;
- (void)presentStimulus:(long)type;
- (void)setFixSpot:(BOOL)state;
- (void)setGoalSpot:(BOOL)state;
- (BOOL)stimulusOn;
- (void)stopAllStimuli;

@end
