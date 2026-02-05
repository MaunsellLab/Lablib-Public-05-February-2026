//
// IDMSummaryController.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDM.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface IDMSummaryController : LLSummaryController {
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
