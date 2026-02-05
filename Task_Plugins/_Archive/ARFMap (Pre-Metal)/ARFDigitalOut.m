//
//  ARFDigitalOut.m
//  ARFMap
//
//  Created by Poseidon on 1/3/18.
//
//

#import "ARFDigitalOut.h"

@implementation ARFDigitalOut

//-(void)dealloc;
//{
//    [lock release];
//    [super dealloc];
//}

-(id) init;
{
    if ((self = [super init])) {
        digitalOutDevice = (LLITC18DataDevice *)[[task dataController] deviceWithName:@"ITC-18 1"];
        if (digitalOutDevice == nil) {
            [LLSystemUtil runAlertPanelWithMessageText:@"ARFDigitalOut" informativeText:
             @"Can't find data device named \"ITC-18 1\", trying \"ITC-18\" instead." ];
             digitalOutDevice = (LLITC18DataDevice *)[[task dataController] deviceWithName:@"ITC-18"];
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
