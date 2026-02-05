//
// KNSummaryController.h
// Knot
//
// Copyright 2003-2026. All rights reserved.
//

@import AppKit;
#import <Lablib/LLEOTView.h>
#import <Lablib/LLEOTHistoryView.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLSummaryController.h>

@interface KNSummaryController:NSWindowController <NSWindowDelegate> {
}

- (instancetype)init NS_UNAVAILABLE;
-(instancetype)initWithSettingsController:(LLSettingsController *)controller;
- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;

@end
