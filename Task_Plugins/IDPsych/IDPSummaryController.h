//
// IDPSummaryController.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "IDP.h"
#import <Lablib/LLSummaryController.h>

@interface IDPSummaryController : LLSummaryController {

}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
- (id)percentTableColumn:(NSTableColumn *)tableColumn row:(long)row;
- (id)trialTableColumn:(NSTableColumn *)tableColumn row:(long)row;

@end
