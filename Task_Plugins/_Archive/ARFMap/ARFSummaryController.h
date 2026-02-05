//
// ARFSummaryController.h
// ARFMap
//
// Copyright 2003-2025. All rights reserved.
//

#import <Lablib/LLSummaryController.h>

@interface ARFSummaryController:LLSummaryController {
}

- (IBAction)changeZoom:(id)sender;
- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (int)numberOfRowsInTableView:(NSTableView *)tableView;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (void)positionZoomButton;
- (void)setScaleFactor:(double)factor;
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
