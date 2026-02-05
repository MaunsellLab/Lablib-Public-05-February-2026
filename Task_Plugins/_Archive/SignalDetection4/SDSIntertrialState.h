//
//  SDSIntertrialState.h
//
//  Copyright 2006-2024. All rights reserved.
//

#import "SDSStateSystem.h"

@interface SDSIntertrialState : LLState {

 
}

- (long)activeOriIndex:(BlockStatus *)pBS validSide:(BOOL)validSide;
@property (NS_NONATOMIC_IOSONLY, readonly) BOOL selectTrial;

@end
