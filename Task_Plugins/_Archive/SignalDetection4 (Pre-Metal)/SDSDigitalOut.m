//
//  SDSDigitalOut.m
//  SignalDetection4
//
//  Created by Marlene Cohen on 12/6/07.
//  Copyright 2007-2020 All rights reserved.
//

#import "SDSDigitalOut.h" 

@implementation SDSDigitalOut

//-(void)dealloc;
//{
//    [lock release];
//    [super dealloc];
//}

-(instancetype) init;
{
    if ((self = [super init])) {
        digitalOutDevice = (LLITC18DataDevice *)[task.dataController deviceWithName:@"ITC-18 1"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"SDSDigitalOut" informativeText:
                    @"Can't find data device named \"ITC-18 1\", trying \"ITC-18\" instead." ];
            digitalOutDevice = (LLITC18DataDevice *)[task.dataController deviceWithName:@"ITC-18"];
            if (digitalOutDevice == nil) {
                [LLSystemUtil runAlertPanelWithMessageText:@"CRDigitalOut" informativeText:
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
