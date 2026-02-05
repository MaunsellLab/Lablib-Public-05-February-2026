//
// LLScheduleSettings.m
// Lablib
//
// Copyright 2018-2025 All rights reserved.
//

#import <Lablib/LLScheduleSettings.h>

@implementation LLScheduleSettings

- (instancetype)initWithTarget:(id)target andSelector:(SEL)selector;
{
    IMP method;

    if ((self = [super init]) != nil) {
        _target = target;
        _selector = selector;
        method = [_target methodForSelector:_selector];
        _function = (void (*)(id, SEL, ...))method;
    }
    return self;

}
@end
