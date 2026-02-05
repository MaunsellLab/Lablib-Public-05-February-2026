//
// ASTSummaryController.h
// AttendTuning
//
// Copyright 2006-2026. All rights reserved.
//

#import "AST.h"
#import <Lablib/LLSummaryController.h>

@interface ASTSummaryController : LLSummaryController {

	BlockStatus			blockStatus;
	long 				lastEOTCode;
	StimParams			stimParams;
	TrialDesc			trial;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
