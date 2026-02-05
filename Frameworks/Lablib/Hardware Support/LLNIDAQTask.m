//
// LLNIDAQTask.m
// Lablib
//
// Copyright 2017-2026 All rights reserved.
//
// The NIDAQ supports only one each of AO, AI, DO, and DI tasks (each) simultaneously:
// https://knowledge.ni.com/KnowledgeArticleDetails?id=kA00Z0000019KWYSA2

#import "LLNIDAQTask.h"

static long nextTaskID = 0;         // class variable to persist across all instances

@interface LLNIDAQTask()

@end

@implementation LLNIDAQTask

- (BOOL)alterState:(NSString *)newState;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"alterState", @"command", taskName, @"taskName",
            newState, @"state", nil];
    return [self sendDictionary:dict];
}

// When sendDictionary receives a return dictionary, we check whether it contains an error message. If it contains
// a "no task named XXX" message, we try to create the requested task.  Because creating that task also uses
// sendDictionary, we limit the nesting levels on such attempts

-(void) checkDictForError:(NSMutableDictionary *)returnDict;
{
    static long retries = 0;

    if (retries == 0) {                         // task recreation is recursive, so we want to prevent endless loops
        retries++;
        NSString *message = returnDict[@"errorMessage"];
        NSLog(@"LLNIDAQTask sendDictionary: error message: %@", message);
        if ([message hasPrefix:[NSString stringWithFormat:@"no task named \"%@\"", taskName]]) {
            switch (taskType) {
                case (kAnalogOutputType):
                    [self createTaskOfType:kAnalogOutputType];            // try to recreate a new task
                    for (long channel = 0; channel < channelNames.count; channel++) {
                        [self createVoltageChannelWithName:channelNames[channel]
                                                  maxVolts:[channelMaxV[channel] floatValue]
                                                  minVolts:[channelMinV[channel] floatValue]];
                    }
                    break;
                case (kDigitalOutputType):
                case (kDigitalInputType):
                case (kSampledInputType):
                    [self createTaskOfType:taskType];            // try to recreate a new task
                    for (long channel = 0; channel < channelNames.count; channel++) {
                        [self createChannelWithName:channelNames[channel]];
                    }
                    break;
                case (kAnalogInputType):
                default:
                    break;
            }
        }
        retries--;
    }
}

- (BOOL)configureTimingSampleClockWithRate:(double)rateHz mode:(NSString *)mode samplesPerChannel:(long)count;
{
    NSMutableDictionary *dict;
    
    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"configureTimingSampleClock", @"command",
            taskName, @"taskName", @(rateHz), @"outputRateHz", mode, @"mode",
            @(count), @"samplesPerChannel", nil];
    return [self sendDictionary:dict];
}

- (BOOL)configureTriggerDigitalEdgeStart:(NSString *)triggerChannelName edge:(NSString *)edge;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"configureTriggerDigitalEdgeStart", @"command",
            taskName, @"taskName", triggerChannelName, @"channelName", edge, @"edge", nil];
    return [self sendDictionary:dict];
}

- (BOOL)configureTriggerDisableStart;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"configureTriggerDisableStart", @"command",
                taskName, @"taskName", nil];
    return [self sendDictionary:dict];
}

- (BOOL)createTaskOfType:(TaskType)type withChannel:(NSString *)channelName;
{
    BOOL result;
    
    if ((result = [self createTaskOfType:type])) {
        result = [self createChannelWithName:channelName];
    }
    return result;
}

- (BOOL)createTaskOfType:(TaskType)type;
{
    NSMutableDictionary *dict;
    NSString *typeLabels[kKnownTypes] = {@"??", @"AO", @"AI", @"DO", @"DI", @"CO", @"CI", @"SI"};
    NSString *commands[kKnownTypes] = {@"??", @"createAOTask", @"createAITask", @"createDOTask", @"createDITask",
        @"createCOTask", @"createCITask", @"createSITask"};

    if ((taskType != kNoType) && (taskType != type)) {
        NSLog(@"Attempt to change the type of a LLNIDAQTask, ignored");
        return NO;
    }
    taskType = type;
    taskName = [NSString stringWithFormat:@"%@ %@-%ld", [self.socket rigID].capitalizedString, typeLabels[type],
                taskID++];
    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:commands[type], @"command",
            taskName, @"taskName", nil];
    return [self sendDictionary:dict];
}

- (BOOL)createChannelWithName:(NSString *)channelName;
{
    long channel;
    NSMutableDictionary *dict;

    if (taskType == kSampledInputType) {
        dict = [NSMutableDictionary dictionaryWithObjectsAndKeys: @"createSIChannel", @"command",
                taskName, @"taskName", channelName, @"channelName", nil];
        [channelNames removeAllObjects];
        [channelNames addObject:channelName];
    }
    else {
        dict = [NSMutableDictionary dictionaryWithObjectsAndKeys: @"createChannel", @"command",
                taskName, @"taskName", channelName, @"channelName", nil];
        for (channel = 0; channel < channelNames.count; channel++) {        // check whether channelName already exists
            if ([channelName isEqualToString:channelNames[channel]]) {
                break;
            }
        }
        if (channel >= channelNames.count) {
            [channelNames addObject:channelName];                           // new name, add it
        }
    }
    return [self sendDictionary:dict];
}

/*
 There is an extraordinary 1.5 s delay the first time a createVoltageChannelWithName is called after
 the PC python script is launched.  No telling where that is coming from.  It looks like it is buried
 deep within the NIDAQ library.  It's only the first call from any computer.  After that, all call seem
 to take a reasonable time.  In any case, to avoid that we extend the timeout for the LLSocket the first
 time we make this call from within any instance of LLNIDAQTask.
*/

- (BOOL)createVoltageChannelWithName:(NSString *)channelName maxVolts:(float)maxV minVolts:(float)minV;
{
    long channel;
    NSMutableDictionary *dict;
    double originalTimeoutS;
    BOOL result;
    static BOOL firstTime = YES;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"createVoltageChannel", @"command",
            taskName, @"taskName", channelName, @"channelName",
            @(maxV), @"maximumV", @(minV), @"minimumV",
            nil];
    for (channel = 0; channel < channelNames.count; channel++) {
        if ([channelName isEqualToString:channelNames[channel]]) {
            break;
        }
    }
    if (channel >= channelNames.count) {
        [channelNames addObject:channelName];
        [channelMaxV addObject:@(maxV)];
        [channelMinV addObject:@(minV)];
    }
    else {
        channelMaxV[channel] = @(maxV);
        channelMinV[channel] = @(minV);
    }
    if (firstTime) {
        originalTimeoutS = [self.socket timeoutS];
        [self.socket setTimeoutS:2.5];
    }
    result = [self sendDictionary:dict];
    if (firstTime) {
        [self.socket setTimeoutS:originalTimeoutS];
        firstTime = NO;
    }
    return result;
}

- (void)dealloc;
{
    if (taskName != nil) {
        [self stopTask];
        [self alterState:@"unreserve"];
        [self deleteTask];
    }
    self.socket = nil;
}

- (BOOL)deleteTask;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys: @"deleteTask", @"command",
                taskName, @"taskName", nil];
    taskName = nil;
    return [self sendDictionary:dict];
}

// A train is always assumed to incorporate two analog out channels.  Digital trigger edge is assumed to be rising.

- (BOOL)doTrain:(Float64 *)train numSamples:(long)trainSamples outputRateHz:(float)outputRateHz
        digitalTrigger:(BOOL)digitalTrigger triggerChannelName:(NSString *)channelName autoStart:(BOOL)autoStart
        waitTimeS:(float)waitTimeS;
{
    long index;
    NSMutableDictionary *dict;
    NSMutableArray *array;
    NSArray *sendArray;

    array = [[NSMutableArray alloc] init];
    for (index = 0; index < trainSamples; index++) {
        [array addObject:[NSNumber numberWithFloat:train[index]]];
    }
    sendArray = [NSArray arrayWithArray:array];
    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"doTrain", @"command", taskName, @"taskName",
            sendArray, @"outArray",
            [NSNumber numberWithDouble:outputRateHz], @"outputRateHz",
            @(autoStart), @"autoStart",
            @(digitalTrigger), @"digitalTrigger",
            channelName, @"channelName",
            @(waitTimeS), @"waitTimeS",
            nil];
    return [self sendDictionary:dict];
}

- (instancetype)initWithSocket:(LLSockets *)theSocket;
{
    if ((self = [super init]) != nil) {
        _socket = theSocket;
        channelNames = [[NSMutableArray alloc] init];
        channelMaxV = [[NSMutableArray alloc] init];
        channelMinV = [[NSMutableArray alloc] init];
        taskType = kNoType;
        taskID = nextTaskID++;
    }
    return self;
}

- (instancetype)initWithSocket:(LLSockets *)theSocket type:(TaskType)type channelName:(NSString *)channelName;
{
    if ((self = [self initWithSocket:theSocket]) != nil) {
        [self createTaskOfType:type];
        [self createChannelWithName:channelName];
    }
    return self;
}

- (BOOL)isDone;
{
    NSMutableDictionary *dict, *returnDict;

    if (self.socket == nil) {                                       // allow debugging when no socket is active
        return YES;
    }
    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"isDone", @"command", taskName, @"taskName", nil];
    returnDict = [self.socket writeDictionary:dict];
    if (returnDict == nil) {
        return NO;
    }
    if ([returnDict[@"success"] boolValue]) {
        return ([returnDict[@"isDone"] boolValue]);
    }
    return NO;
}

// Here we're assuming the read is set up for one sample of one line.  Array is 2D by samples and channels.

- (short)readArray:(Float64)timeoutS;
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"readArray", @"command",
                    taskName, @"taskName", [NSNumber numberWithFloat:timeoutS], @"timeoutS", nil];
    NSMutableDictionary *returnDict = [self sendDictionaryGetResponse:dict];
    NSArray *array = [returnDict objectForKey:@"data"];
    return [array[0][0] shortValue];
}

- (NSArray *)readSamples:(long)numSamples timeoutS:(Float64)timeoutS;
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"readSamples", @"command",
                    taskName, @"taskName", [NSNumber numberWithLong:numSamples], @"numSamples",
                    [NSNumber numberWithFloat:timeoutS], @"timeoutS", nil];
    NSMutableDictionary *returnDict = [self sendDictionaryGetResponse:dict];
    return [returnDict objectForKey:@"data"];
}

- (NSArray *)readSISamples;
{
    NSArray *timestamps;
    
    if (taskType != kSampledInputType) {
        return nil;
    }
    NSMutableDictionary *readDict = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                                     @"readSITimestamps", @"command", taskName, @"taskName",
                                     [NSNumber numberWithLong:self.nextSISampleIndex], @"nextIndex", nil];
    NSMutableDictionary *returnDict = [self sendDictionaryGetResponse:readDict];
    if (returnDict == nil || ![returnDict[@"success"] boolValue]) {
        NSLog(@"LLNIDAQTask readSISamples: readSITimestamps error fetching index %ld", self.nextSISampleIndex);
        timestamps = nil;
    }
    else {
        timestamps = [returnDict objectForKey:@"timestamps"];   // extract timestamp array
        self.nextSISampleIndex += timestamps.count;
    }
    return timestamps;
}

- (NSMutableDictionary *)sendDictionaryGetResponse:(NSMutableDictionary *)dict;
{
    NSMutableDictionary *returnDict = [self.socket writeDictionary:dict silent:YES];
    if (returnDict == nil) {                        // nothing returned
        return nil;
    }
    if ([returnDict[@"success"] boolValue]) {       // success returned
        return returnDict;
    }
    [self checkDictForError:returnDict];            // not success: check whether the task needs to be recreated
    return nil;                                     // regardless of recreating the task, the current command failed
}

- (BOOL)sendDictionary:(NSMutableDictionary *)dict;
{
    NSMutableDictionary *returnDict = [self.socket writeDictionary:dict];
    if (returnDict == nil) {                        // nothing returned
        return NO;
    }
    if ([returnDict[@"success"] boolValue]) {       // success
        return YES;
    }
    [self checkDictForError:returnDict];            // not success: check whether the task needs to be recreated
    return NO;                                      // regardless of recreating the task, the current command failed
}

// Query the server about whether our task exists.  This is needed if the server has been restarted

- (BOOL)setMaxVolts:(float)maxV minVolts:(float)minV forChannelName:(NSString *)channelName;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"setChannelMaxMin", @"command", taskName, @"taskName",
            channelName, @"channelName", @(maxV), @"maxVolts",
            @(minV), @"minVolts",
            nil];
    return [self sendDictionary:dict];
}

- (BOOL)startSampling;
{
    if (taskType == kSampledInputType) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"startSISampling", @"command",
                          taskName, @"taskName", @"start DI sampling", @"altLogMessage", nil];
        self.nextSISampleIndex = 0;
        return [self sendDictionary:dict];
    }
    else {
        return NO;
    }
}

- (BOOL)startTask;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"startTask", @"command", taskName, @"taskName", nil];
    return [self sendDictionary:dict];
}

// stopSampling sends a request to the NIDAQ that won't return until the NIDAQ has finished draining all the samples
// from the device into the PC buffer. Once stopSampling returns, the remainging samples must be called from the PC

- (BOOL)stopSampling;
{
    if (taskType == kSampledInputType) {
        NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"stopSISampling", @"command",
                              taskName, @"taskName", @"stop DI sampling", @"altLogMessage", nil];
        return [self sendDictionary:dict];
    }
    else {
        return NO;
    }
}

- (BOOL)stopTask;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"stopTask", @"command", taskName, @"taskName", nil];
    return [self sendDictionary:dict];
}

- (BOOL)waitUntilDone:(float)timeoutS;
{
    NSMutableDictionary *dict;

    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"waitUntilDone", @"command", taskName, @"taskName",
                @(timeoutS), @"timeoutS", nil];
    return [self sendDictionary:dict];
}

- (BOOL)write:(Float64)data autostart:(BOOL)autoStart timeoutS:(float)timeoutS;
{
    NSMutableDictionary *dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"write", @"command",
            taskName, @"taskName", @(autoStart), @"autoStart",
            [NSArray arrayWithObject:[NSNumber numberWithFloat:data]], @"data",
            [NSNumber numberWithFloat:timeoutS], @"timeoutS", nil];
    return [self sendDictionary:dict];
}

- (BOOL)writeSamples:(Float64 *)outArray numSamples:(long)numSamples autoStart:(BOOL)autoStart
            timeoutS:(Float64)timeoutS;
{
    long index;
    NSMutableDictionary *dict;
    NSMutableArray *array;
    NSArray *sendArray;

    array = [[NSMutableArray alloc] init];
    for (index = 0; index < numSamples; index++) {
        [array addObject:[NSNumber numberWithFloat:outArray[index]]];
    }
    sendArray = [NSArray arrayWithArray:array];
    dict = [NSMutableDictionary dictionaryWithObjectsAndKeys:@"writeArray", @"command", taskName, @"taskName",
            @(autoStart), @"autoStart", sendArray, @"outArray",
            [NSNumber numberWithFloat:timeoutS], @"timeoutS", nil];
    return [self sendDictionary:dict];
}

@end
