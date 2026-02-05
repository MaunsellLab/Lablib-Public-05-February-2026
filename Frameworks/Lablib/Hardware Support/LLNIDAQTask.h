//
// LLNIDAQTask.h
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//
//

#import <Lablib/LLDataDevice.h>
#import <Lablib/LLSockets.h>

#define kFirstDOLine    7
#define kNumDOBits      16

typedef uint32_t *NIDAQTask;

@interface LLNIDAQTask : NSObject {

    NSMutableArray      *channelMaxV;
    NSMutableArray      *channelMinV;
    NSMutableArray      *channelNames;
    NSString            *taskName;
    long                taskID;
    TaskType            taskType;
}

@property (readonly) BOOL configureTriggerDisableStart;
@property (readonly) BOOL deleteTask;
@property long nextSISampleIndex;
@property (strong) LLSockets *socket;

- (BOOL)alterState:(NSString *)newState;
- (BOOL)configureTimingSampleClockWithRate:(double)outputRateHz mode:(NSString *)mode samplesPerChannel:(long)count;
- (BOOL)configureTriggerDigitalEdgeStart:(NSString *)triggerChannelName edge:(NSString *)edge;
- (BOOL)createChannelWithName:(NSString *)channelName;
- (BOOL)createTaskOfType:(TaskType)type;
- (BOOL)createVoltageChannelWithName:(NSString *)channelName maxVolts:(float)maxV minVolts:(float)minV;
- (BOOL)doTrain:(Float64 *)train numSamples:(long)trainSamples outputRateHz:(float)outputRateHz
        digitalTrigger:(BOOL)digitalTrigger triggerChannelName:(NSString *)channelName autoStart:(BOOL)autoStart
        waitTimeS:(float)waitTimeS;
- (instancetype)initWithSocket:(LLSockets *)theSocket;
- (instancetype)initWithSocket:(LLSockets *)theSocket type:(TaskType)type channelName:(NSString *)channelName;
- (BOOL)isDone;
- (short)readArray:(Float64)timeoutS;
- (NSArray *)readSamples:(long)numSamples timeoutS:(Float64)timeoutS;
- (NSArray *)readSISamples;
- (BOOL)sendDictionary:(NSMutableDictionary *)dict;
- (BOOL)setMaxVolts:(float)maxV minVolts:(float)minV forChannelName:(NSString *)channelName;
- (BOOL)startSampling;
- (BOOL)startTask;
- (BOOL)stopSampling;
- (BOOL)stopTask;
- (BOOL)waitUntilDone:(float)timeoutS;
- (BOOL)write:(Float64)data autostart:(BOOL)autoStart timeoutS:(float)timeoutS;
- (BOOL)writeSamples:(Float64 *)outArray numSamples:(long)numSamples autoStart:(BOOL)autoStart timeoutS:(Float64)timeoutS;

@end
