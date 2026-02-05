/*
SDSStimuli.h
*/

#import "SDS.h"

@interface SDSStimuli : NSObject {

    BOOL                    abortStimuli;
    DisplayParam            display;
    long                    durationMS;
    float                   fixSizePix;
    BOOL                    fixSpotOn;
    long                    laserDurationMS;
    long                    punishMS;
    BOOL                    punishStimOn;
    short                   selectTable[kMaxOriChanges];
    StimDesc                stimDescs[kStimTypes];
    NSMutableArray          *stimList;
    long                    stimType;
    TrialDesc               trial;
}

@property (NS_NONATOMIC_IOSONLY, strong) LLFixTarget *cueSpot;@property (NS_NONATOMIC_IOSONLY, strong) LLFixTarget *fixSpot;
@property (NS_NONATOMIC_IOSONLY) BOOL gaborOn;
@property (NS_NONATOMIC_IOSONLY, strong) LLGabor *gabor0;
@property (NS_NONATOMIC_IOSONLY, strong) LLGabor *gabor1;
@property (NS_NONATOMIC_IOSONLY, strong) LLIntervalMonitor *monitor;
@property (NS_NONATOMIC_IOSONLY, strong) LLFixTarget *nonTargetSpot;
@property (NS_NONATOMIC_IOSONLY) BOOL stimulusOn;
@property (NS_NONATOMIC_IOSONLY, strong) LLFixTarget *targetSpot;

- (void)doFixSettings;
- (void)doFixSpots;
- (void)doGabor0Settings;
- (void)doGabor1Settings;
- (void)doOneStimType;
- (void)doCueSettings; //Temporary: SG
- (void)dumpStimList;
- (void)erase;
- (LLGabor *)gaborWithIndex:(long)index;
- (LLGabor *)initGabor:(long)idNumber;
- (void)loadGaborsWithStimDesc:(StimDesc *)pSD;
- (void)makeStimuli:(TrialDesc *)pTrial;
- (void)presentStimulus:(long)type;
- (void)setFixSpotState:(BOOL)state;
- (void)setTargetSpots:(BOOL)state;
- (void)stopAllStimuli;
//- (void)setCueSpot:(BOOL)state location:(long)loc foreClr:(NSColor*)foreColor;  //Temporary: SG
- (void)unbindStimuli;
@end
