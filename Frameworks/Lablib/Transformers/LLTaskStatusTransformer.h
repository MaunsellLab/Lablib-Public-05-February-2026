//
// LLTaskStatusTransformer.h
// Lablib
//
// Copyright 2004-2026 All rights reserved.
//

// An LLTaskStatusTransformer can be set to perform several different
// transformations  on the value stored by LLTaskStatus.

#import <AppKit/AppKit.h>

typedef NS_ENUM(unsigned int, LLTaskStatusFlag)
        {kLLTaskStatusIdle,             // Return BOOL for task mode is idle
        kLLTaskStatusIdleAndNoFile,     // Return BOOL for idle and no data file open
        kLLTaskStatusNoFile};

@interface LLTaskStatusTransformer:NSValueTransformer {
}

@property (nonatomic) long transformerType;

@end
