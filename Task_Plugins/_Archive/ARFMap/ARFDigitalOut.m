//
// ARFDigitalOut.m
// ARFMap
//
// Copyright 2018-2025 All rights reserved.
//
//

#import "ARFDigitalOut.h"

@implementation ARFDigitalOut

-(void)dealloc;
{
    [lock release];
    [super dealloc];
}

-(id) init;
{
    if ((self = [super init])) {
        digitalOutDevice = (LLDataDevice *)[[task dataController] deviceWithName:@"ITC-18 1"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"ARFDigitalOut" informativeText:
             @"Can't find data device named \"ITC-18 1\", trying \"ITC-18\" instead." ];
             digitalOutDevice = (LLDataDevice *)[[task dataController] deviceWithName:@"ITC-18"];
             if (digitalOutDevice == nil) {
                //[LLSystemUtil runAlertPanelWithMessageText:@"CRDigitalOut" informativeText:
                [LLSystemUtil runAlertPanelWithMessageText:@"ARFDigitalOut" informativeText:
                 @"Can't find data device named \"ITC-18\". (Quitting)" ];
                exit(0);
            }
        }
        lock = [[NSLock alloc] init];
    }
    return self;
}

- (BOOL)outputEvent:(long)event withData:(long)data;
{
    if (digitalOutDevice == nil) {
        return NO;
    }
    [lock lock];
    [digitalOutDevice digitalOutputBits:(event | 0x8000)];
    [digitalOutDevice digitalOutputBits:(data & 0x7fff)];
    [lock unlock];
    return YES;
}

@end
