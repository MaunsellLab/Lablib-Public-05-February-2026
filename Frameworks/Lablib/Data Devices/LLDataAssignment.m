//
// LLDataAssignment.m
// Lablib
//
// Copyright 2005-2026. All rights reserved.

#import <Lablib/LLDataAssignment.h>

@implementation LLDataAssignment

- (NSString *)description;
{
    return [NSString stringWithFormat:@"%@: name %@; device %ld; channel %ld; type %ld; groupIndex %ld", 
        [self class], self.name, self.device, self.channel, self.type, self.groupIndex];
}

- (instancetype)initWithName:(NSString *)theName channel:(long)theChannel device:(long)theDevice
            type:(long)theType groupIndex:(long)index;
{
    if (self = [super init]) {
        _name = theName;
        _device = theDevice;
        _channel = theChannel;
        _type = theType;
        _groupIndex = index;
    }
    return self;
}

@end
