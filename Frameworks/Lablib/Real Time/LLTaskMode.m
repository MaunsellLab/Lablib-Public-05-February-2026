//
// TaskMode.m
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLTaskMode.h>

NSString *LLTaskModeChange = @"LLTaskModeChange";

@implementation LLTaskMode

- (BOOL)dataFileOpen;
{
    return dataFileOpen;
}

- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        mode = kTaskIdle;
        dataFileOpen = NO;
    }
    return self;
}

- (BOOL)isEnding;
{
    
    return (mode >= kTaskEnding);
}

- (BOOL)isIdle;
{
    return (mode == kTaskIdle);
}

- (BOOL)isStopping;
{
    return (mode == kTaskStopping);
}

- (long)mode;
{
    return mode;
}

- (void)setDataFileOpen:(BOOL)state;
{
    dataFileOpen = state;
    [self setDefaults];
}

- (void)setDefaults;
{
    long value;
    
    if (key != nil) {
        value = ((mode & kLLTaskModeMask) | ((dataFileOpen) ? kLLFileOpenMask : 0));
        [[NSUserDefaults standardUserDefaults] setInteger:value forKey:key];
    }
}

- (void)setMode:(long)newMode;
{
    mode = newMode;
    [[NSNotificationCenter defaultCenter] postNotificationName:LLTaskModeChange object:@(mode)];
    [self setDefaults];
}

@end
