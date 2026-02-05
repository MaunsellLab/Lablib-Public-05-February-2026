//
// LLTaskStatus.m
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLTaskStatus.h>

@implementation LLTaskStatus

- (instancetype)init {
	
	if ((self = [super init]) != nil) {
		_mode = kTaskIdle;
		_dataFileOpen = NO;
	}
	return self;
}

- (BOOL)isEnding;
{
	return (_mode >= kTaskEnding);
}

- (BOOL)isIdle;
{
	return (_mode == kTaskIdle);
}

- (BOOL)isStopping;
{	
	return (_mode == kTaskStopping);
}

- (long)status;
{
	return ((_mode & kLLTaskModeMask) | ((_dataFileOpen) ? kLLFileOpenMask : 0));
}

@end
