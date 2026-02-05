//
// ABSummaryController.h
//
// Copyright 2006-2026 All rights reserved.
//

#import "AB.h"
#import <Lablib/LLSummaryController.h>

@interface ABSummaryController : LLSummaryController {
    
}

- (instancetype)initWithTask:(LLTaskPlugIn *)theTask targetType:(TargetType)type;

@end
