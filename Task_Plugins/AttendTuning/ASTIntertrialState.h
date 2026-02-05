//
// ASTIntertrialState.h
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "ASTStateSystem.h"

@interface ASTIntertrialState : LLState {

 
}

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
@property (NS_NONATOMIC_IOSONLY, readonly) BOOL selectTrial;

@end
