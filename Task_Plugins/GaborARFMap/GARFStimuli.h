/*
GARFStimuli.h
*/

#import "GARF.h"
#import "GARFMapStimTable.h"
#import <Lablib/LLVisualStimOwner.h>
#import <Lablib/LLFixTarget.h>
#import <Lablib/LLGabor.h>
#import <Lablib/LLPlaid.h>
#import <Lablib/LLIntervalMonitor.h>

@interface GARFStimuli : NSObject  <LLVisualStimOwner> {
    long                currentStimIndex[kGabors];
    DisplayParam        display;
    long                durationMS;
    float               fixSizePix;
    LLFixTarget         *fixSpot;
    NSArray             *gabors;
    NSArray             *gaborStimLists;
    BOOL                hideLeftCodes;
    BOOL                hideRightCodes;
    NSMutableArray      *mapStimList0;
    NSMutableArray      *mapStimList1;
    short               selectTable[kMaxOriChanges];
    NSMutableArray      *taskStimList;
}

@property BOOL abortStimuli;
@property long firstFrame;
@property long numMap0Completed;
@property long numMap1Completed;
@property (readonly, strong) LLIntervalMonitor *monitor;
@property long stimFrame;
@property BOOL stimSequenceUnderway;
@property BOOL stimulusOn;
@property long targetOnFrame;
@property double trialStartTimeS;

- (void)clearStimLists:(TrialDesc *)pTrial;
- (void)doFixSettings;
- (void)doGabor0Settings;
- (void)dumpStimList:(NSArray *)stimList;
- (void)fixSpotOn;
- (LLGabor *)initializeGabor:(BOOL)bindTemporalFreq layer:(long)renderLayer;
- (void)makeStimLists;
- (LLGabor *)mappingGabor0;
- (LLGabor *)mappingGabor1;
- (void)releaseStimuli;
- (void)shuffleStimListFrom:(short)start count:(short)count;
- (void)startStimSequence;
- (void)stopAllStimuli;
- (LLGabor *)taskGabor;

@end
