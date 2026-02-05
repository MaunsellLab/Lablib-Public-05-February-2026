//
//  MTNCANDiagnosticsController.h
//  MTNan
//
//  Copyright 2012-2022. All rights reserved.
//

#import "MTN.h"

@interface MTNDiagnosticsController : NSWindowController <NSWindowDelegate> {
    
    NSDictionary		*fontAttrCenter;
    long                stimCounts[kNumContrasts][kNumContrasts][kNumDirections][kNumDirections];
}

- (void)addStimList0:(NSArray *)list0 stimList1:(NSArray *)list1;
- (void)reset;

@end
