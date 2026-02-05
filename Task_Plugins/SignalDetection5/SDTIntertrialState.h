//
// SDTIntertrialState.h
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDTStateSystem.h"

@interface SDTIntertrialState : LLState {

 
}

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
@property (NS_NONATOMIC_IOSONLY, readonly) BOOL selectTrial;

@end
