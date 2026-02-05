//
// IDKLocBias.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDK.h"

@interface IDKLocBias : NSObject {

}

- (DotsSide)biasCorrectedRandomSide;
- (void)processEOT:(long)eotCode sideIndex:(long)sIndex;
- (float)RFBias;
- (void)reset;

@end

