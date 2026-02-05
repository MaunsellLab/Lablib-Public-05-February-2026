//
// RFSummaryController.h
//
// Copyright 2004-2026 All rights reserved.
//

#import "RF.h"
//#import "LLSummaryController.h"
#import <Lablib/LLSummaryController.h>
#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLEOTView.h>

@interface RFSummaryController : LLSummaryController {

}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (void)reset:(NSData *)eventData eventTime:(NSNumber *)eventTime;

@end
