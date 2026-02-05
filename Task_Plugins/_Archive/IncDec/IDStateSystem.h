//
//  IDStateSystem.h
//  Experiment
//
//  Copyright (c) 2006-2021 All rights reserved.
//

#import "ID.h"

extern StimType             currentStimType;
extern long					eotCode;			// End Of Trial code
extern double               leverDownTimeS;
extern LLScheduleController *scheduler;
extern TrialDesc			trial;

@interface IDStateSystem : LLStateSystem {

}

@end

