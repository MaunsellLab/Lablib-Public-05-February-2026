//
//  OPAStateSystem.h
//  Experiment
//
//  Copyright (c) 2018-2020 All rights reserved.
//

#import "OPA.h"

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern double               leverDownTimeS;
extern LLScheduleController *scheduler;
extern TrialDesc			trial;

@interface OPAStateSystem : LLStateSystem {

}

@end

