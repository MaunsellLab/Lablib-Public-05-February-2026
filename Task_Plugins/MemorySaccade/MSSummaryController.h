//
// MSSummaryController.h
//
// Copyright 2006-2024. All rights reserved.
//

#import "MS.h"

@interface MSSummaryController : LLSummaryController {

	BlockStatus			blockStatus;
    long                dayMisdirected;
    long                recentMisdirected;
    long                incompleteCode;
	StimParams			stimParams;
	TrialDesc			trial;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
