//
// GRFSummaryController.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "GRF.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface GRFSummaryController : LLSummaryController {

	BlockStatus			blockStatus;
	MappingBlockStatus	mappingBlockStatus;
	StimParams			stimParams;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
