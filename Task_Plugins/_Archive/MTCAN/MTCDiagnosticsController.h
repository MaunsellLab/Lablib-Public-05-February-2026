//
//  MTCCANDiagnosticsController.h
//  MTCan
//
//  Copyright 2012-2023. All rights reserved.
//

#import "MTC.h"
//#import "StateSystem.h"

@interface MTCDiagnosticsController : NSWindowController <NSWindowDelegate> {
    
    NSDictionary		*fontAttrCenter;
    NSDictionary		*fontAttrRight;
    long                stimCounts[kNumLocations][kStimPerLocation];
    NSMutableArray      *stimListArray;
    NSLock              *stimListLock;
    NSMutableArray      *trialDescArray;
    NSLock              *trialDescLock;
@private
    NSColor *stateColors[kNumLocations + 2];
}

- (void)countTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)countTableObject:(NSTableColumn *)tableColumn row:(int)row;
- (void)addStimList:(NSArray *)stimList trialDesc:(TrialDesc)trial;
- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (void)reset;
- (id)stimListTableObject:(NSTableColumn *)tableColumn row:(int)row;
- (void)stimListTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row;

@end
