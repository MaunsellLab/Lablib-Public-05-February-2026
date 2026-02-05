//
//  OKPIntertrialState.h
//
//  Copyright 2006-2024 All rights reserved.
//

#import "OKPStateSystem.h"

@interface OKPIntertrialState : LLState {

 
    NSString          *optoKeys[kNumOptoMW];
}

@property (readonly) BOOL selectTrial;

@end
