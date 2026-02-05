//
//  TPStateSystem.h
//  Experiment
//
//  Copyright (c) 2006-2020 All rights reserved.
//

#import "TP.h"

#define     kFAProb                 0.20

extern long                 currentStimType;
extern long					eotCode;			// End Of Trial code
extern double               leverDownTimeS;
extern LLScheduleController *scheduler;
extern TrialDesc			trial;

@interface TPStateSystem : LLStateSystem {

}

@end

