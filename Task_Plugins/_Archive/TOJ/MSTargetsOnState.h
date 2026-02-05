//
//  MSTargetsOnState.h
//  Experiment
//
//  Created by John Maunsell on Fri Feb 13 2004.
//  Copyright (c) 2004. All rights reserved.
//

#import "MSStateSystem.h"

@interface MSTargetsOnState : LLState {

	NSTimeInterval expireTime; /// NSTimeInterval is like int, thus expireTime does not need a *
}

@end

