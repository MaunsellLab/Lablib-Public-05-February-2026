//
// IDRLocBias.h
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDR.h"

@interface IDRLocBias : NSObject {

}

- (DotsSide)biasCorrectedRandomSide;
- (void)processEOT:(long)eotCode sideIndex:(long)sIndex;
- (float)RFBias;
- (void)reset;

@end

