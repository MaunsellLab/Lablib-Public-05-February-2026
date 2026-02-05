//
// MTODiagnosticsController.h
// MTCN
//
// Copyright 2012-2026. All rights reserved.
//

#import "MTO.h"

@interface MTODiagnosticsController : NSWindowController <NSWindowDelegate> {
    
    NSDictionary		*fontAttrCenter;
    long                stimCounts[kNumContrasts][kNumContrasts][kNumDirections][kNumDirections];
}

- (void)addStimList0:(NSArray *)list0 stimList1:(NSArray *)list1;
- (void)reset;

@end
