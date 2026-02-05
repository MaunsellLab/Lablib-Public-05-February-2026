//
// STCSummaryController.h
//
// Copyright 2018-2026 All rights reserved.
//

#import "STC.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLSymbolView.h>
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>

@interface STCSummaryController : LLSummaryController {

}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
