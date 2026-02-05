//
// IDRSummaryController.h
//
// Copyright 2025-2026 All rights reserved.
//

#import "IDR.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface IDRSummaryController : LLSummaryController {
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
