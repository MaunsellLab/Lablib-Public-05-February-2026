/*
ASTStimuli.h
*/

#import "AST.h"

@interface ASTStimuli : NSObject {

    DisplayParam            display;
    long                    durationMS;
    float                   fixSizePix;
    BOOL                    fixSpotOn;
    long                    punishMS;
    BOOL                    punishStimOn;
    short                   selectTable[kMaxOriChanges];
    StimDesc                stimDescs[kStimTypes];
    NSMutableArray          *stimList;
}

@property (strong) LLFixTarget *cueSpot;
@property (strong) LLFixTarget *fixSpot;
@property (strong) NSMutableArray<LLGabor *> *gabors;
@property (strong) LLIntervalMonitor *monitor;
@property (strong) LLFixTarget *nonTargetSpot;
@property (strong) LLFixTarget *targetSpot;

- (void)doFixSettings;
- (void)doGabor0Settings;
- (void)doGabor1Settings;
- (void)doCueSettings;
- (void)dumpStimList;
- (void)fixSpotOn;
- (LLGabor *)gaborAtLocation:(Location)loc;
- (void)makeStimuli:(TrialDesc *)pTrial;
- (void)startStimSequence;
- (void)stopAllStimuli;
- (void)unbindStimuli;
@end
