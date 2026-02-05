//
// LLSounds.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <AppKit/AppKit.h>
#import <Lablib/LLSounds.h>

@implementation LLSounds

+ (NSDictionary *)monkeySoundDict;
{
    return [[NSDictionary alloc] initWithObjectsAndKeys:@"200Hz100msSq", @"broke",
                       @"Correct", @"correct", @"Wrong", @"failed", @"6C", @"fixon", @"7G", @"fixate",
                       @"5C", @"stimon", @"5C", @"stimoff", @"Wrong", @"wrong", nil];
}

+ (NSDictionary *)mouseSoundDict;
{
    return [[NSDictionary alloc] initWithObjectsAndKeys:@"MouseWrong", @"broke",
                      @"MouseCorrect", @"correct", @"MouseFailed", @"failed", @"MouseWaitForLever", @"fixon",
                      @"MouseLeverDown", @"fixate", @"5C", @"stimon", @"5C", @"stimoff", @"MouseWrong",
                      @"wrong", nil];
}

// Create the sounds dictionary and fill it with default entries
- (instancetype)init;
{
    if ((self = [super init]) != nil) {
        sounds = [[NSMutableDictionary alloc] initWithObjectsAndKeys:@"6C", @"LLFixOnSound", nil];
    }
    return self;
}

- (void)playSound:(NSString *)soundKey;
{
    NSString *soundName = sounds[soundKey];
    if (soundName != nil) {
        theSound = [NSSound soundNamed:soundName];
        [[NSSound soundNamed:soundName] play];
    }
}

@end
