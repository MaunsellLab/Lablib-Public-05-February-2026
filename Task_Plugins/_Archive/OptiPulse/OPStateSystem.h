//
//  OPStateSystem.h
//  OptiPulse
//
//  Copyright (c) 2019-2020. All rights reserved.
//

#import "OP.h"
#import "OptiPulse.h"

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern double               leverDownTimeS;
extern LLScheduleController *scheduler;
extern TrialDesc			trial;

@interface OPStateSystem : LLStateSystem {

}

@end

