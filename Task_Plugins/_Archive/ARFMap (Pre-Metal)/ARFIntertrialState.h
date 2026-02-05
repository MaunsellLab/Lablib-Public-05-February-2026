//
//  ARFIntertrialState.h
//  ARFMap Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003-2020 All rights reserved.
//

#import "ARFStateSystem.h"

@interface ARFIntertrialState : LLState {

	NSTimeInterval	expireTime;
}

- (BOOL)selectTrial;

@end
