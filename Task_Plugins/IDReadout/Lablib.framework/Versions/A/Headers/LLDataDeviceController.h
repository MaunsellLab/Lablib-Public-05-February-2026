//
//  LLDataDeviceController.h
//  Lablib
//
//  Created by John Maunsell on 10/1/05.
//  Copyright 2005-2023 All rights reserved.
//

#ifndef _LLDataDeviceController_
#define _LLDataDeviceController_
#import <Lablib/LLDataDevice.h>
#import <Lablib/LLDataAssignment.h>
#import <Lablib/LLNE500Pump.h>
#import <Lablib/LLPowerCalibrator.h>
#import <Lablib/LLNoiseProfile.h>

#define kLLDataDeviceDigitalInKey   @"LLDataDeviceDigitalIn"
#define kLLDataDeviceDigitalOutKey  @"LLDataDeviceDigitalOut"
#define kMaxDevices                 16
#define kMaxPairBuffer              64

typedef struct {
    char *name;
    char *deviceName;
    long channel;
    float timing;
    long device;
    long type;
} DataAssignment;

// We use Str31 instead of char* because the actual characters must be in the struct if we are going to pass
// the struct around in a data event.  We can't use a pointer for this.

typedef struct {
    Str31 dataName;
    Str31 deviceName;
    long channel;
    float timing;
    long type;
} DataParam;

/*
Assignments are stored in assignmentDict, one entry per assignment.  The keys are the
names of the assignments.  The object for each key is a NSArray.  Most of these NSArrays
have a single object, which is an encoded DataAssignment.  Grouped assignments (for 
samples) have multiple objects in the array, one for each channel.
*/ 

@interface LLDataDeviceController : NSWindowController {

@private
    NSMutableArray              *AIAssignments;
    NSMutableArray              *AIData;                // array (by device) of arrays (by channels) of NSData *
    NSMutableArray              *AOAssignments;
    NSMutableArray              *AOData;               // array (by device) of arrays (by channels) of NSData *
    NSMutableArray              *AOCalibrators;
    NSMutableDictionary         *assignmentDict;
    NSMutableArray              *dataDevices;
    NSMutableDictionary         *deviceDict;
    NSLock                      *deviceLock;
    NSMutableArray              *DIAssignments;
    NSMutableArray              *DIData;             // array (by device) of arrays (by channels) of NSData *
    double                      lastCollectionTimeS;

    IBOutlet NSPopUpButtonCell  *AODeviceMenu;
    IBOutlet NSTableView        *AOTable;
    IBOutlet NSPopUpButtonCell  *AIDeviceMenu;
    IBOutlet NSTableView        *AITable;
    IBOutlet NSPopUpButton      *configureMenu;
    IBOutlet NSPopUpButtonCell  *DIDeviceMenu;
    IBOutlet NSTableView        *DITable;
    IBOutlet NSPopUpButton      *DIAsyncMenu;
    IBOutlet NSPopUpButton      *DOAsyncMenu;
}

@property double minCollectionIntS;

- (void)addDataDevice:(LLDataDevice *)newDevice;
- (NSArray *)allDataParam;
- (void)assignmentDialog;
- (void)assignAOData:(DataAssignment)assignment;
- (void)assignGroupedSampleData:(DataAssignment *)assignments groupCount:(long)count;
- (void)assignAIData:(DataAssignment)assignment;
- (void)assignDIData:(DataAssignment)assignment;
- (void)assignToNullDevice:(LLDataAssignment *)assign;
- (Class)classOfDeviceForDataOfType:(NSString *)typeName;
- (void)contingentReadDataFromDevices:(BOOL)onlyIfEnabled;
- (NSData *)dataOfType:(NSString *)typeName;
- (LLDataDevice *)deviceForDataOfType:(NSString *)typeName;
- (LLDataDevice *)deviceWithName:(NSString *)name;
- (unsigned long)digitalInputBits;
- (void)digitalOutputBits:(unsigned long)bits;
- (void)digitalOutputBitsOff:(unsigned long)bits;
- (void)digitalOutputBitsOn:(unsigned long)bits;
- (void)digitalOutputPairs:(OutputPair *)pairBuffer count:(unsigned short)numPairs;
- (void)enableDevicesAndChannels;
- (long)indexForDeviceName:(NSString *)name;
- (instancetype)init NS_UNAVAILABLE;
- (instancetype)initWithDataPlugins:(NSArray *)dataPlugins rewardPump:(LLNE500Pump *)pump;
- (BOOL)logEntry:(NSString *)entryString;
- (float)maxMWForChannel:(long)channel;
- (float)minMWForChannel:(long)channel;
- (float)maxVForChannel:(long)channel;
- (float)minVForChannel:(long)channel;
- (NSString *)nameOfDeviceForDataOfType:(NSString *)typeName;
- (void)readDataFromDevices;
- (void)removeTaskAssignments;
- (void)rewardMS:(float)rewardMS;
- (void)rewardUL:(float)rewardUL;
- (void)setAOPowerToMinimum;
- (void)setAOPowerToMinimumForChannel:(long)channel;
- (void)setDataEnabled:(NSNumber *)state;
- (void)setupAONoise:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW
                        pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
- (void)setupAOPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS
                        pulse1MW:(float)pulse1MW duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
- (void)setupAOTrain:(PulseTrainData *)pTrain;
- (void)shutter:(ShutterState)state;
- (void)startDevice;
- (BOOL)startScanOfType:(TaskType)type;
- (void)stopDevice;
- (BOOL)stopScanOfType:(TaskType)type;
- (BOOL)syntheticPhotodiode;
- (void)terminate;
- (BOOL)testPhotoDiode;
- (BOOL)usingSyntheticDevice;

- (IBAction)browseCalibrationFile:(id)sender;
- (IBAction)changeDigitalInput:(id)sender;
- (IBAction)changeDigitalOutput:(id)sender;
- (IBAction)configureDataDevice:(id)sender;
- (IBAction)ok:(id)sender;

@end

#endif  // _LLDataDeviceController_

