//
//  LLDigitalOut.h
//  Lablib
//
//  Copyright 2007-2023. All rights reserved.
//

#import <Lablib/LLDataDeviceController.h>


@interface LLDigitalOut : NSObject {

    unsigned short numPairs;
    OutputPair pairBuffer[kMaxPairBuffer];
}

@property (strong) NSDictionary *codeDict;
@property (strong) LLDataDeviceController *dataController;
@property (strong) LLDataDevice *digitalOutDevice;
@property (strong) NSDictionary *multDict;
@property (strong) NSDictionary *taskDict;
@property (strong) NSString *taskName;
@property (strong) NSString *taskPrefix;

- (long)dataForTaskName:(NSString *)theTask;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithName:(NSString *)name prefix:(NSString *)prefix
                                controller:(LLDataDeviceController *)theController device:(LLDataDevice *)theDevice;
- (BOOL)outputEventName:(NSString *)eventName withData:(float)data;
- (BOOL)outputEventNames:(NSArray *)eventNames withData:(float *)data;
- (BOOL)outputTrialStartWithData:(float)startData;

@end
