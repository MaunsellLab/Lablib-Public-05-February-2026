//
// IDMLocBias.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDM.h"

@interface IDMLocBias : NSObject {

}

- (DotsSide)biasCorrectedRandomSide;
- (void)processEOT:(long)eotCode sideIndex:(long)sIndex;
- (float)RFBias;
- (void)reset;

@end

