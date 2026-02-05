//
//  FTStateSystem.h
//  Fixate Task
//
//  Created by John Maunsell on Thu May 29 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import "FT.h"
#import "Fixate.h"
#import <Lablib/LLEyeWindow.h>
#import <Lablib/LLStateSystem.h>

typedef struct {
	long	stimulusType;
	long	stimulusIndex;
	float   stimulusValue;
	long	stimulusInterval;
	float   respAziDeg;
	float   respEleDeg;
} TrialDesc;

extern long 			eotCode;			// End Of Trial code
extern LLEyeWindow		*fixWindow;

@interface FTStateSystem : LLStateSystem {

}

@end

