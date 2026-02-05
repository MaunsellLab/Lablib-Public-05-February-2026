//
// LLProgressIndicator.m
// Lablib
//
// Copyright 2006-2026 All rights reserved.
//

#import <Lablib/LLProgressIndicator.h>
#import <Lablib/LLSystemUtil.h>

#define kUpdateIntervalMS    100

@interface LLProgressIndicator()

@property NSTimeInterval    nextTime;

@end

@implementation LLProgressIndicator

- (IBAction)cancel:(id)sender;
{
    _cancelled = YES;
}

- (void)close;
{
    [self.window close];
}

- (instancetype)init;
{
    if ((self = [super initWithWindowNibName:@"LLProgressIndicator"]) != nil) {
        self.windowFrameAutosaveName = @"LLProgressIndicator";
        [self window];
    }
    return self;
}

- (BOOL)needsUpdate;
{
    if (self.nextTime == 0 || [LLSystemUtil timeIsPast:self.nextTime]) {
        self.nextTime = [LLSystemUtil timeFromNow:kUpdateIntervalMS];
        return YES;
    }
    else {
        return NO;
    }
}

- (void)setDoubleValue:(double)doubleValue;
{
    self.indicator.doubleValue = doubleValue;
}

- (void)setIndeterminate:(BOOL)flag;
{
    self.indicator.indeterminate = flag;
}

- (void)setMaxValue:(double)newMaxValue;
{
    self.indicator.maxValue = newMaxValue;
}

- (void)setMinValue:(double)newMinValue;
{
    self.indicator.minValue = newMinValue;
}

- (void)setText:(NSString *)string;
{
    self.message.stringValue = string;
}

- (void)setTitle:(NSString *)string;
{
    self.window.title = string;
}

- (void)windowDidLoad;
{
    [super windowDidLoad];
    [self.indicator setIndeterminate:NO];
}

@end
