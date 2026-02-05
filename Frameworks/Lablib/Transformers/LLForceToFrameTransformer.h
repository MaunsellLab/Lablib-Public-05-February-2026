//
// LLForceToFrameTransformer.h
// Lablib
//
// Copyright 2025-2026 All rights reserved.
//

#import <AppKit/AppKit.h>

@interface LLForceToFrameTransformer:NSValueTransformer {

}

- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithFrameRate:(float)rateHz;

@end
