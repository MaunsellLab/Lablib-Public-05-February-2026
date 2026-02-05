/*
SDSStimuli.h
*/

#import "SDS.h"

@interface SDSStimuli : NSObject <LLVisualStimOwner> {

    BOOL                    abortStimuli;
    DisplayParam            display;
    long                    durationMS;
    float                   fixSizePix;
    BOOL                    fixSpotOn;
    long                    punishMS;
    BOOL                    punishStimOn;
    short                   selectTable[kMaxOriChanges];
    StimDesc                stimDescs[kStimTypes];
    NSMutableArray          *stimList;
    TrialDesc               trial;
}

@property BOOL cueOn;
@property (strong) LLFixTarget *cueSpot;
@property BOOL fixOn;
@property (strong) LLFixTarget *fixTarget;
@property BOOL gaborOn;
@property (strong) LLGabor *gabor0;
@property (strong) LLGabor *gabor1;
@property (strong) LLIntervalMonitor *monitor;
@property (strong) LLFixTarget *nonTargetSpot;
@property (strong) LLNullStimulus *nullStimulus;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property long stimType;
@property (strong) LLFixTarget *targetSpot;
@property BOOL targetsOn;

- (void)doFixSettings;
- (void)doGabor0Settings;
- (void)doGabor1Settings;
- (void)doCueSettings;
- (void)dumpStimList;
- (LLGabor *)gaborWithIndex:(long)index;
- (LLGabor *)gaborInit:(long)idNumber;
- (void)makeStimuli:(TrialDesc *)pTrial;
- (void)setFixSpot:(BOOL)state;
- (void)setGabors:(BOOL)state stimType:(long)type cueForeColor:(NSColor *)foreColor;
- (void)setTargetSpots:(BOOL)state;
- (void)stopAllStimuli;
- (void)unbindStimuli;
@end
