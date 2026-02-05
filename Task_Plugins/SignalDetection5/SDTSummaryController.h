//
// SDTSummaryController.h
// Signal Detection 5
//
// Copyright 2006-2026. All rights reserved.
//

#import "SDT.h"

@interface SDTSummaryController : LLSummaryController {

	BlockStatus			IDBlockStatus;
	long 				lastEOTCode;
	StimParams			stimParams;
	TrialDesc			trial;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
