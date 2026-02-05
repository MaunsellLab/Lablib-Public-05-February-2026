//
// FTSummaryController.h
// Fixate
//
// Copyright 2003-2026. All rights reserved.
//

@import AppKit;
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLSummaryController.h>

@interface FTSummaryController:LLSummaryController {
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
