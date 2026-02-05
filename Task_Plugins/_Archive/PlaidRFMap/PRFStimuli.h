/*
PRFStimuli.h
*/

#import "PRF.h"

typedef struct StimDesc {
    long    contrast0Index;
    long    contrast1Index;
    float   contrast0Value;
    float   contrast1Value;
    float   contrastSum;
} StimDesc;

@interface PRFStimuli : NSObject <LLVisualStimOwner> {
    BOOL                abortStimuli;
    DisplayParam        display;
    long                durationMS;
    float               fixSizePix;
    StimDesc            frozenStimList[kMaxContrasts * kMaxContrasts];
    NSArray             *gabors;
    float               lastContrastFraction;
    float               lastMaxContrast;
    long                lastNumContrasts;
    NSMutableArray      *mapStimList0;
    NSMutableArray      *mapStimList1;
    short               selectTable[kMaxContrasts];
    NSMutableArray      *taskStimList;
    TrialDesc           trial;
}

@property (readonly, strong) LLIntervalMonitor *monitor;
@property (strong) LLPlaid *plaid;
@property BOOL frameSequenceUnderway;
@property long stimFrame;
@property BOOL stimulusOn;

- (void)doPlaidSettings;
- (void)erase;
- (void)releaseStimuli;
- (void)startStimulus:(TrialDesc)theTrial;
- (StimDesc)stimDescForIndex:(long)stimIndex;
- (void)stopAllStimuli;
- (void)updateStimList;

@end
