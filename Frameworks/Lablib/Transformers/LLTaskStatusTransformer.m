//
// LLTaskStatusTransformer.m
// Lablib
//
// Copyright 2005-2026 All rights reserved.
//

#import <Lablib/LLTaskStatusTransformer.h>
#import <Lablib/LLStandardDataEvents.h>

@implementation LLTaskStatusTransformer

+ (Class)transformedValueClass;
{
    return [NSNumber class];
}

- (void)setTransformerType:(long)type;
{
    _transformerType = type;
    switch (self.transformerType) {
        case kLLTaskStatusIdle:
            [NSValueTransformer setValueTransformer:self forName:@"TaskStatusIdleTransformer"];
            break;
        case kLLTaskStatusIdleAndNoFile:
            [NSValueTransformer setValueTransformer:self forName:@"TaskStatusIdleAndNoFileTransformer"];
            break;
        case kLLTaskStatusNoFile:
            [NSValueTransformer setValueTransformer:self forName:@"TaskStatusNoFileTransformer"];
           break;
    }
}

- (id)transformedValue:(id)value;
{
	NSNumber *number = nil;
	
    if ([[NSUserDefaults standardUserDefaults] boolForKey:@"LLOverrideDialogLocks"]) {
        return  [NSNumber numberWithBool:YES];
    }
    if (value == nil) {
		return nil;
	}

    // Attempt to get a reasonable value from the
    // value object.
    if (![value respondsToSelector: @selector(intValue)]) {
        [NSException raise: NSInternalInconsistencyException
				format: @"LLTaskStatusTransformer: Value (%@) does not respond to -intValue.",
			[value class]];
    }
	switch (self.transformerType) {
	case kLLTaskStatusIdle:
		number = [NSNumber numberWithBool:(([value intValue] & kLLTaskModeMask) == kTaskIdle)];
		break;
	case kLLTaskStatusIdleAndNoFile:
		number = [NSNumber numberWithBool:((([value intValue] & kLLTaskModeMask) == kTaskIdle) &&
				(!([value intValue] & kLLFileOpenMask)))];
		break;
	case kLLTaskStatusNoFile:
		number = [NSNumber numberWithBool:(!([value intValue] & kLLFileOpenMask))];
		break;
	}
	return number;
}

@end
