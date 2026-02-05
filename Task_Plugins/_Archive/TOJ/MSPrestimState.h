//
//  MSPrestimState.h
//  Experiment
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright (c) 2003. All rights reserved.
//

#import "MSStateSystem.h"

@interface MSPrestimState : LLState {

	NSTimeInterval	expireTime;
}

- (void)updateCalibration;
@end
