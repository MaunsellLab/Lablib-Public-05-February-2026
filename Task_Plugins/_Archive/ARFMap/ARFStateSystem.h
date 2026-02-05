//
// ARFStateSystem.h
// ARFMap Task
//
// Copyright 2003-2025. All rights reserved.
//

#import "ARF.h"

//#define		kFixOnSound				@"6C"
#define		kARFMapSound			@"7G"
#define		kStimOnSound			@"5C"
#define		kStimOffSound			@"5C"
#define 	kCorrectSound			@"Correct"
#define 	kNotCorrectSound		@"NotCorrect"
#define		k100msSound			    @"200Hz100msSq"
#define		k200msSound			    @"200Hz200msSq"
#define		k300msSound			    @"200Hz300msSq"
#define		k400msSound			    @"200Hz400msSq"

typedef struct {
	long	toneDuration;
	long	toneIntensity;
	long	rewardMS;
    BOOL        laser;
    BOOL        stimTrial;
    BOOL        toneTrial;
    float       laserPowerMW;
    long        toneDelayMS;
} TrialDesc;

extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;
extern TrialDesc			trial;

@interface ARFStateSystem : LLStateSystem {

}

@end

