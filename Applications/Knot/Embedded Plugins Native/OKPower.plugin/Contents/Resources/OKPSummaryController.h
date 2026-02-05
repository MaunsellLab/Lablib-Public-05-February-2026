//
//  OKPSummaryController.h
//
//  Copyright 2018-2024 All rights reserved.
//

#import "OKP.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface OKPSummaryController : LLSummaryController {

	BlockStatus			blockStatus;
	long 				lastEOTCode;
	TrialDesc			trial;
}

@end
