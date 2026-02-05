/*
 *  MSPPStimulate.h
 *  MicrostimPairPlaid
 *
 *  Created by maunsell on 7/9/10.
 *  Copyright 2010 Harvard Medical School. All rights reserved.
 *
 */

#import "MSPPStateSystem.h"

@interface MSPPStimulate : LLState {
	
	NSTimeInterval expireTime;
}

- (void)updateCalibration;

@end
