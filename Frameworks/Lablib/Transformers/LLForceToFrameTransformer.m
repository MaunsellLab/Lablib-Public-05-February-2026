//
// LLForceToFrameTransformer.m
// Lablib
//
// Copyright 2025-2026 All rights reserved.
//
// Force a time value to the nearest video frame time

#import <Lablib/LLForceToFrameTransformer.h>

@interface LLForceToFrameTransformer()

@property (nonatomic, assign) double frameRate;
@property (nonatomic, assign) double msPerFrame;

@end

@implementation LLForceToFrameTransformer

+ (Class)transformedValueClass {
    return [NSNumber class];
}

+ (BOOL)allowsReverseTransformation {
    return YES;
}

- (instancetype)initWithFrameRate:(float)frameRate {
    self = [super init];
    if (self) {
        _frameRate = frameRate;
        _msPerFrame = 1000.0 / frameRate;
    }
    return self;
}

- (id)transformedValue:(id)value {
    if (![value isKindOfClass:[NSNumber class]]) {
        return nil;
    }
    float ms = [value floatValue];
    float roundedFrames = round(ms / self.msPerFrame);
    float roundedMS = roundedFrames * self.msPerFrame;
    return @(roundedMS);
}

- (id)reverseTransformedValue:(id)value {
    // Same logic; ensure round-trip consistency
    return [self transformedValue:value];
}
@end
