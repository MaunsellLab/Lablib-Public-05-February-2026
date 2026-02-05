//
// LLDataDeviceController.m
// Lablib
//
// Copyright 2005-2026. All rights reserved.
//

#import <Lablib/LLDataDeviceController.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLNullDataDevice.h>
#import <Lablib/LLNE500Pump.h>
#import <Lablib/LLSystemUtil.h>

typedef enum {kLLDeviceName, kLLChannelIndex, kLLRateIndex} LLDeviceIndex;
typedef NS_ENUM(unsigned int, LLDataAssignmentType) {kLLAIData, kLLDIData, kLLAOData, kLLAssignmentTypes};

NSString *kLLDataAssignmentKey = @"LLDataAssignment";

// Analog samples
DataAssignment eyeRXDataAssignment = {"eyeRXData",  "Synthetic", 0, 5.0};
DataAssignment eyeRYDataAssignment = {"eyeRYData",  "Synthetic", 1, 5.0};
DataAssignment eyeRPDataAssignment = {"eyeRPData",  "Synthetic", 2, 5.0};
DataAssignment eyeLXDataAssignment = {"eyeLXData",  "Synthetic", 3, 5.0};
DataAssignment eyeLYDataAssignment = {"eyeLYData",  "Synthetic", 4, 5.0};
DataAssignment eyeLPDataAssignment = {"eyeLPData",  "Synthetic", 5, 5.0};

// Timestamps
DataAssignment leverDownDataAssignment =    {"leverDown",  "Synthetic", 0, 1};
DataAssignment leverUpDataAssignment =      {"leverUp",     "Synthetic", 8, 1};
DataAssignment lickStartDataAssignment =    {"lickStart",   "Synthetic", 1, 1};
DataAssignment lickEndDataAssignment =      {"lickEnd",     "Synthetic", 9, 1};
DataAssignment photodiodeDataAssignment =   {"photodiode",  "Synthetic", 2, 1};
DataAssignment spike0Assignment =           {"spike0",      "Synthetic", 3, 1};
DataAssignment spike1Assignment =           {"spike1",      "Synthetic", 4, 1};

// Analog output
DataAssignment opto0DataAssignment =        {"opto0",       "Synthetic", 0, 1};
DataAssignment opto1DataAssignment =        {"opto1",       "Synthetic", 1, 1};

@interface LLDataDeviceController()
{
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

@property long numStandardAO;
@property long numStandardAI;
@property long numStandardDI;
@property (retain, readonly) LLNE500Pump *rewardPump;
@property (assign, nonatomic) BOOL warned;

@end

@implementation LLDataDeviceController

- (void)addDataDevice:(LLDataDevice *)newDevice;
{
    long c;
    NSMutableArray *theArray;

    newDevice.controller = self;
	[newDevice setDeviceIndex:[dataDevices count]];
	[dataDevices addObject:newDevice];
	[deviceDict setObject:newDevice forKey:newDevice.name];
    
    // Create AO channel data arrays
    theArray = [[NSMutableArray alloc] init];
    if (newDevice.numDeviceAOChannels > 0) {
        for (c = 0; c < newDevice.numDeviceAOChannels; c++) {
            [theArray addObject:[[NSMutableData alloc] init]];
        }
        newDevice.AOCalibrators = AOCalibrators;
    }
    [AOData addObject:theArray];                               // must have an entry even if it's empty
    
    // Create AI channel data arrays
    theArray = [[NSMutableArray alloc] init];
    for (c = 0; c < newDevice.numDeviceAIChannels; c++) {
        [theArray addObject:[[NSMutableData alloc] init]];
    }
    [AIData addObject:theArray];

    // Create DI channel data arrays
    theArray = [[NSMutableArray alloc] init];                  // Create channel data arrays
    for (c = 0; c < newDevice.numDeviceDIChannels; c++) {
        [theArray addObject:[[NSMutableData alloc] init]];
    }
    [DIData addObject:theArray];
    
    // Update the menus
    [AIDeviceMenu addItemWithTitle:newDevice.name];
    [[AIDeviceMenu itemWithTitle:newDevice.name] setEnabled:newDevice.numDeviceAIChannels > 0];
    [AODeviceMenu addItemWithTitle:newDevice.name];
    [[AODeviceMenu itemWithTitle:newDevice.name] setEnabled:newDevice.numDeviceAOChannels > 0];
	[DIDeviceMenu addItemWithTitle:newDevice.name];
    [[DIDeviceMenu itemWithTitle:newDevice.name] setEnabled:newDevice.numDeviceDIChannels > 0];
	[DIAsyncMenu addItemWithTitle:newDevice.name];
    [[DIAsyncMenu itemWithTitle:newDevice.name] setEnabled:newDevice.services & kDIAsync];
	[DOAsyncMenu addItemWithTitle:newDevice.name];
    [[DOAsyncMenu itemWithTitle:newDevice.name] setEnabled:newDevice.services & kDOAsync];
    [configureMenu addItemWithTitle:newDevice.name];
    [configureMenu itemWithTitle:newDevice.name].enabled = newDevice.services & kConfigure;
}

// Return an array of DataParms that describe the current data assignments
- (NSArray *)allDataParam;
{
	NSMutableArray *paramArray = [NSMutableArray arrayWithCapacity:0];
    for (NSString *key in [assignmentDict allKeys]) {                           // for each active data assignment
        for (LLDataAssignment *assign in [assignmentDict objectForKey:key]) {   // for each entry in the assignment
            DataParam param;
            LLDataDevice *theDevice = [dataDevices objectAtIndex:[assign device]];
			[key getCString:(char *)&param.dataName maxLength:(sizeof(Str31) - 1) encoding:NSUTF8StringEncoding];
			[[theDevice name] getCString:(char *)&param.deviceName 
						maxLength:(sizeof(Str31) - 1) encoding:NSUTF8StringEncoding];
			param.channel = [assign channel];
			param.type = [assign type];
            if (param.type == kLLAIData) {
                param.timing = [theDevice AIPeriodMSForChannel:param.channel];
            }
            else if (param.type == kLLAOData) {
                param.timing = [theDevice AOPeriodMSForChannel:param.channel];
			}
            else if (param.type == kLLDIData) {
				param.timing = [theDevice DIPeriodMSForChannel:param.channel];
			}
			[paramArray addObject:[NSValue valueWithBytes:&param objCType:@encode(DataParam)]];
		}
	}
	return ([paramArray count] == 0) ? nil : paramArray;
}

- (void)assignAOData:(DataAssignment)assignment;
{
    [self assignGroupedData:&assignment groupCount:1 type:kLLAOData];
}

// Display the assignment dialog and allow the user to make changes.  The dialog is modal until the user hits
// the OK button, which evokes our ok method.
- (void)assignmentDialog;
{
    [dataDevices makeObjectsPerformSelector:@selector(disableDevice)];
	[DIAsyncMenu selectItemAtIndex:[self indexForDeviceName:[[NSUserDefaults standardUserDefaults]
                                                                stringForKey:kLLDataDeviceDigitalInKey]]];
	[DOAsyncMenu selectItemAtIndex:[self indexForDeviceName:[[NSUserDefaults standardUserDefaults]
                                                                stringForKey:kLLDataDeviceDigitalOutKey]]];
	[AITable noteNumberOfRowsChanged];
    [DITable noteNumberOfRowsChanged];
    [AOTable noteNumberOfRowsChanged];
	[NSApp runModalForWindow:[self window]];
	[[self window] orderOut:self];
    [self writeDefaults];
    [self enableDevicesAndChannels];
}

- (void)assignGroupedData:(DataAssignment *)assignments groupCount:(long)count type:(long)dataType;
{
	long index;
	NSMutableArray *groupArray;
	LLDataDevice *device;
	LLDataAssignment *assign, *existing;
	DataAssignment *pAssignStruct;
    NSString *assignName, *deviceName;

    [dataDevices makeObjectsPerformSelector:@selector(disableDevice)];

    // Check that there is a valid assignment name, and that it is consistent within the
    // entire group. The first entry in the group must have a unique name, and other
    // members must have the same name (or nil).
    [deviceLock lock];
	for (index = 0, pAssignStruct = assignments; index < count; index++, pAssignStruct++) {
		pAssignStruct->type = dataType;							// load the data type
        if (strlen(pAssignStruct->name) == 0) {				    // must have a name
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController"
                                informativeText:@"Attempt to define data type with no name" terminateAfter:YES];
        }
        assignName = [NSString stringWithCString:pAssignStruct->name encoding:NSUTF8StringEncoding];
        if (index == 0) {                                   // First member in group must give a unique name
            if ([assignmentDict objectForKey:assignName] != nil) {	// unique name
                [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController"
                            informativeText:[NSString stringWithFormat:
                            @"Attempt to define two types of sample data as \"%@\".", assignName] terminateAfter:YES];
			}
		}
		else {												// later members in group must use same name
			if (strcmp(pAssignStruct->name, assignments[0].name) != 0) {
                [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController"
                            informativeText:[NSString stringWithFormat:
                            @"Member of grouped data given different name (\"%s\" instead of \"%s\")",
                            pAssignStruct->name, assignments[0].name] terminateAfter:YES];
			}
			if (dataType != kLLAIData) {				// only sample data can be grouped
                [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController"
                                           informativeText:@"Attempt to group ungroupable data" terminateAfter:YES];
			}
		}

        // Before we can create the LLDataAssignment(s), we need to set the device index, based on
        // the device name in the DataAssignment.  If the name does not map to an known device,
        // the index reverts to the Null device. Check that we have enough memory allocated to
        // support all the known devices.
        deviceName = [NSString stringWithCString:pAssignStruct->deviceName encoding:NSUTF8StringEncoding];
		pAssignStruct->device = [self indexForDeviceName:deviceName];
		if (pAssignStruct->device >= kMaxDevices) {							// beyond device limit?
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController" informativeText:
                    [NSString stringWithFormat:@"Too many data devices in use. Only %d are supported.", kMaxDevices]
                    terminateAfter:YES];
		}
	}
	
    // We now have validated DataAssignment structs and can create the LLDataAssignments objects
    // and update their settings with values stored in defaults, if any.  All members in
    // a group get the same type name.  If we end up with a device or channel that
    // does not exist, revert the assignment to the Null device
	groupArray = [NSMutableArray arrayWithCapacity:0];			// array for group
	for (index = 0, pAssignStruct = assignments; index < count; index++, pAssignStruct++) {
        assignName = [NSString stringWithCString:assignments[0].name encoding:NSUTF8StringEncoding];
		assign = [[LLDataAssignment alloc] initWithName:assignName
					channel:pAssignStruct->channel device:pAssignStruct->device
					type:dataType groupIndex:index];
        [self writeDefault:assign registerOnly:YES];
        [self readDefault:assign pTiming:&pAssignStruct->timing];
		[groupArray addObject:assign];							// add to group array
        assign.device = MIN(assign.device, dataDevices.count - 1);
        
        // At this point the LLDataAssigments have a valid device index, but the channel has
        // not be checked.  If the channel is not valid, revert this assignment to the Null
        // device.
		device = dataDevices[[assign device]];
		if ([assign channel] < 0) {
			[self assignToNullDevice:assign];
		}
		else if ([assign type] == kLLAIData && [assign channel] >= device.numDeviceAIChannels) {
			[self assignToNullDevice:assign];
		}
        else if ([assign type] == kLLDIData && [assign channel] >= device.numDeviceDIChannels) {
            [self assignToNullDevice:assign];
        }
        else if ([assign type] == kLLAOData && [assign channel] >= device.numDeviceAOChannels) {
            [self assignToNullDevice:assign];
        }

        // We now have an assignment with a unique name, and a valid device and channel. Next we check for conflicts
        // with existing assignments (device && channel) and switch to the Null device if we find a conflict. We
        // also make sure that we have have an entry in AIData and DIData for each channel (which are
        // accessed by index in those arrays.
        NSMutableArray *typeAssignments[kLLAssignmentTypes] = {AIAssignments, DIAssignments, AOAssignments};
        NSMutableArray *typeData[kLLAssignmentTypes] = {AIData, DIData, AOData};
        if (assign.device != 0) {               // check for conflicts if we're not on the null device
            for (long a = 0; a < typeAssignments[assign.type].count; a++) {
                existing = typeAssignments[assign.type][a];
                if (existing.device == assign.device && existing.channel == assign.channel) {
                    [self assignToNullDevice:assign];
                    break;
                }
            }
        }
        [typeAssignments[assign.type] addObject:assign];
        NSMutableArray *deviceArray = typeData[assign.type][assign.device];
        while (deviceArray.count < assign.channel + 1) {
            [deviceArray addObject:[[NSMutableData alloc] init]];
        }
        device = [dataDevices objectAtIndex:assign.device];    // reload device (which might now be null)
        if (assign.type == kLLDIData) {
            [device setDITicksPerMS:assignments[index].timing channel:[assign channel]];
        }
        else {
            [device setAIPeriodMS:assignments[0].timing channel:assign.channel];
        }
	}

    // Add the new assignments to the assignment dictionary using the name of the data
    // type as a key
    assignName = [NSString stringWithCString:assignments[0].name encoding:NSUTF8StringEncoding];
	[assignmentDict setObject:groupArray forKey:assignName];
	[self enableDevicesAndChannels];
	[deviceLock unlock];
}

- (void)assignGroupedSampleData:(DataAssignment *)assignments groupCount:(long)count;
{
	[self assignGroupedData:assignments groupCount:count type:kLLAIData];
}

- (void)assignAIData:(DataAssignment)assignment;
{
	[self assignGroupedData:&assignment groupCount:1 type:kLLAIData];
}

- (void)assignDIData:(DataAssignment)assignment;
{
	[self assignGroupedData:&assignment groupCount:1 type:kLLDIData];
}

- (void)assignToNullDevice:(LLDataAssignment *)assign;
{
	[assign setDevice:0];
    [assign setChannel:0];                      // set to channel 0 on null device
}

- (IBAction)browseCalibrationFile:(id)sender;
{
    long channel = ((NSButton *)sender).tag;
    NSString *key = [NSString stringWithFormat:@"LLAO%ldCalPath", channel];
    NSOpenPanel *panel = [NSOpenPanel openPanel];
    panel.message = [NSString stringWithFormat:@"Select calibration file for Channel %ld", channel];
    panel.directoryURL = [NSURL URLWithString:@"file:///Library/Application%20Support/Knot/Calibrations/"];
    panel.allowsMultipleSelection = NO;
    [panel beginSheetModalForWindow:self.window completionHandler:^(NSInteger result) {
        if (result == NSModalResponseOK) {
            NSArray *urls = panel.URLs;
            NSURL *url = urls[0];
            [[NSUserDefaults standardUserDefaults] setObject:[url path] forKey:key];
            [self loadAOCalibrations];
        }
    }];
}

// Respond when the user changes the menus selecting digital input or output.

- (IBAction)changeDigitalInput:(id)sender;
{
    LLDataDevice *theDevice = [dataDevices objectAtIndex:[DIAsyncMenu indexOfSelectedItem]];
	[[NSUserDefaults standardUserDefaults] setObject:[theDevice name] forKey:kLLDataDeviceDigitalInKey];
}

- (IBAction)changeDigitalOutput:(id)sender;
{
    LLDataDevice *theDevice = [dataDevices objectAtIndex:[DOAsyncMenu indexOfSelectedItem]];
	[[NSUserDefaults standardUserDefaults] setObject:[theDevice name] forKey:kLLDataDeviceDigitalOutKey];
}

// Return the class of the device currently assigned to data of a given type

- (Class)classOfDeviceForDataOfType:(NSString *)typeName;
{
    NSArray *assignments;
    
    if ((assignments = [assignmentDict objectForKey:typeName]) == nil) {
        return Nil;
    }
    if ([assignments count] > 1) {                                  // don't try for grouped data
        return Nil;
    };
    LLDataAssignment *assign = [assignments objectAtIndex:0];                         // use the first device to get the Class
    return [[dataDevices objectAtIndex:[assign device]] class];
}

- (IBAction)configureDataDevice:(id)sender;
{
    [[self deviceWithName:configureMenu.titleOfSelectedItem] configure];
}

// Take the steps needed when an LLTaskPlugin activates
- (void)configureForPlugin:(NSString *)thePrefix;
{
    long rateHz;
    
    LLDataDevice *MCCDevice = [self deviceWithName:@"MCCDAQ"];
    if (MCCDevice == nil) {
        return;
    }
    NSString *key = [thePrefix stringByAppendingString:@"MCCDigitalOutRateHz"];
    rateHz = [[NSUserDefaults standardUserDefaults] integerForKey:key];
    if (rateHz < 100 || rateHz > 100000) {
        rateHz = kDigitalOutDefaultRateHz;
    }
    MCCDevice.digitalOutRateHz = rateHz;
}

- (void)contingentReadDataFromDevices:(BOOL)onlyIfEnabled;
{
    long deviceIndex, channel;
    NSData *newChannelSamples, *newChannelDI;
    NSArray *newDeviceSamples, *newDeviceDI;
    LLDataDevice *theDevice;

    [deviceLock lock];
    for (deviceIndex = 0; deviceIndex < [dataDevices count]; deviceIndex++) {
        theDevice = [dataDevices objectAtIndex:deviceIndex];
        if (onlyIfEnabled) {
            if (![theDevice deviceEnabled] || ![theDevice dataEnabled]) {
                continue;
            }
        }
        if ((newDeviceSamples = [theDevice deviceAIData]) != nil) {
            for (channel = 0; channel < newDeviceSamples.count; channel++) {
                newChannelSamples = newDeviceSamples[channel];
                [AIData[deviceIndex][channel] appendData:newChannelSamples];
            }
        }
        if ((newDeviceDI = [theDevice deviceDIData]) != nil) {
            for (channel = 0; channel < newDeviceDI.count; channel++) {
                newChannelDI = newDeviceDI[channel];
                if (newChannelDI.length > 0) {
                    [DIData[deviceIndex][channel] appendData:newChannelDI];
                }
            }
        }
    }
    lastCollectionTimeS = [LLSystemUtil getTimeS];
    [deviceLock unlock];
}

// Returns all data of that has been assigned to a given type

- (NSData *)dataOfType:(NSString *)typeName;
{
	long index, sample, sampleCount, members;
	unsigned short **memberData;
	LLDataAssignment *assign;
	NSArray *assignments;
	NSMutableData *data, *theData;
	NSMutableArray *dataArray;
    
    // Check the data type exists
	if ((assignments = [assignmentDict objectForKey:typeName]) == nil) {
        if (!self.warned) {
            [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController" informativeText:
                [NSString stringWithFormat:@"dataOfType: Asked for type \"%@\", which unknown (no further warning will be issued).",
                 typeName]];
            self.warned = YES;
        }
		return nil;
	}
	
    // Make sure that the data has been collected from devices recently
    if ([LLSystemUtil getTimeS] - lastCollectionTimeS > self.minCollectionIntS) {
		[self contingentReadDataFromDevices:YES];
	}
	
    // If this assignment is not grouped data, we can just return the single data entry
	members = [assignments count];
    if (members == 0) {
        return nil;
    }
	if (members == 1) {             // ungrouped data
		[deviceLock lock];
		assign = [assignments objectAtIndex:0];
		switch ([assign type]) {
		case kLLAIData:
            theData = AIData[[assign device]][[assign channel]];
			break;
        case kLLAOData:
            theData = AOData[[assign device]][[assign channel]];
            break;
        case kLLDIData:
        default:
            theData = DIData[[assign device]][[assign channel]];
            break;
		}
        data = [NSMutableData dataWithData:theData];
        theData.length = 0;
		[deviceLock unlock];
		return ([data length] > 0) ? data : nil;
	}

// If this assignment is grouped, we need to package the data 

	dataArray = [NSMutableArray arrayWithCapacity:members];
	[deviceLock lock];
	for (index = 0, sampleCount = LONG_MAX; index < members; index++) {
		assign = [assignments objectAtIndex:index];
        theData = [[AIData objectAtIndex:[assign device]] objectAtIndex:[assign channel]];
        [dataArray addObject:theData];
		sampleCount = MIN(sampleCount, [theData length] / sizeof(short));
	}
	if (sampleCount == 0) {
		[deviceLock unlock];
		return nil;
	}
	memberData = (unsigned short **)malloc(sizeof(unsigned short *) * members);
	for (index = 0; index < members; index++) {
		memberData[index] = (unsigned short *)[[dataArray objectAtIndex:index] bytes];
	}
	data = [NSMutableData dataWithLength:0];
	for (sample = 0; sample < sampleCount; sample++) {
		for (index = 0; index < members; index++) {
			[data appendBytes:memberData[index]++ length:sizeof(unsigned short)];
		}
	}
	for (index = 0; index < members; index++) {
		[[dataArray objectAtIndex:index] replaceBytesInRange:NSMakeRange(0, sampleCount * sizeof(unsigned short))
				withBytes:nil length:0];
	}
	free(memberData);
	[deviceLock unlock];
	return ([data length] > 0) ? data : nil;
}

// Return the class of the device currently assigned to data of a given type
- (LLDataDevice *)deviceForDataOfType:(NSString *)typeName;
{
    NSArray *assignments;
    
    // Check digital in/out assignments are not in the assignmentDict. Check for those requests first.

    if ([typeName isEqualToString:kLLDataDeviceDigitalInKey] || [typeName isEqualToString:kLLDataDeviceDigitalOutKey]) {
        return [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults] stringForKey:typeName]];
    }
    if ((assignments = [assignmentDict objectForKey:typeName]) == nil) {
        return nil;
    }
    if ([assignments count] > 1) {                                  // don't try for grouped data
        return nil;
    };
    LLDataAssignment *pdAssignment = assignments[0];
    return dataDevices[pdAssignment.device];
}

- (LLDataDevice *)deviceWithName:(NSString *)name;
{
    for (LLDataDevice *device in dataDevices) {
        if ([[device name] isEqualToString:name]) {
            return device;
        }
    }
    return nil;
}

// Respond to requests for digital input or output words.  The device is stored as a string 
// in defaults.  Note that if there is no device with the default name, nil will be returned
// forcing the command to the Null device, which is always placed at index 0.

- (unsigned long)digitalInputBits;
{
	LLDataDevice *inDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                       stringForKey:kLLDataDeviceDigitalInKey]];
	return [inDevice digitalInputBits];
}

- (void)digitalOutputBits:(unsigned long)bits;
{
    LLDataDevice *outDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
	[outDevice digitalOutputBits:bits];
}

- (void)digitalOutputBitsOff:(unsigned long)bits;
{
    LLDataDevice *outDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
	[outDevice digitalOutputBitsOff:bits];
}

- (void)digitalOutputBitsOn:(unsigned long)bits;
{
    LLDataDevice *outDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
	[outDevice digitalOutputBitsOn:bits];
}

- (void)digitalOutputPairs:(OutputPair *)pairBuffer count:(unsigned short)numPairs;
{
    LLDataDevice *outDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
    [outDevice digitalOutputPairs:pairBuffer count:numPairs];
}

- (void)disableData;
{
    for (LLDataDevice *theDevice in dataDevices) {
        [theDevice disableData];
    }
}

- (void)disableDevices;
{
    for (LLDataDevice *theDevice in dataDevices) {
        [theDevice disableDevice];
    }
}

- (void)enableData;
{
    for (LLDataDevice *theDevice in dataDevices) {
        [theDevice enableData];
    }
}

- (void)enableDevices;
{
    for (LLDataDevice *theDevice in dataDevices) {
        [theDevice enableDevice];
    }
}

// Enable all devices associated with sample or timestamp assignments, disable others
- (void)enableDevicesAndChannels;
{
    // first disable everything
    for (LLDataDevice *dataDevice in dataDevices) {
        [dataDevice disableData];
        [dataDevice setEnabledAIChannels:0];
        [dataDevice setEnabledDIChannels:0];
    }
    // then enable the currently requested devices and channels
    for (LLDataAssignment *assign in AIAssignments) {
        LLDataDevice *dataDevice = [dataDevices objectAtIndex:[assign device]];
        [dataDevice enableDevice];
        [dataDevice enableAIChannel:[assign channel]];
    }
    for (LLDataAssignment *assign in DIAssignments) {
        LLDataDevice *dataDevice = [dataDevices objectAtIndex:[assign device]];
        [dataDevice enableDevice];
        [dataDevice enableDIChannel:[assign channel]];
    }
}

- (long)indexForDeviceName:(NSString *)name;
{
    for (LLDataDevice *device in dataDevices) {
        if ([[device name] isEqualToString:name]) {
            return [device deviceIndex];
        }
    }
	return 0L;
}

- (instancetype)initWithDataPlugins:(NSArray *)dataPlugins rewardPump:(LLNE500Pump *)pump;
{
    DataAssignment standardAIAssignments[] = {eyeRXDataAssignment, eyeRYDataAssignment, eyeRPDataAssignment,
        eyeLXDataAssignment, eyeLYDataAssignment, eyeLPDataAssignment};
    DataAssignment standardDIAssignments[] = {leverDownDataAssignment, leverUpDataAssignment,
        lickStartDataAssignment, lickEndDataAssignment, photodiodeDataAssignment, spike0Assignment, spike1Assignment};
    DataAssignment standardAOAssignments[] = {opto0DataAssignment, opto1DataAssignment};

    if ((self =  [super initWithWindowNibName:@"LLDataDeviceController"]) != nil) {
		[self window];									// force window so we can init its contents
        _warned = NO;
        _rewardPump = pump;                             // pump device for microliter rewards
        _minCollectionIntS = 0.005;
        assignmentDict = [[NSMutableDictionary alloc] init];
		dataDevices = [[NSMutableArray alloc] init];
        deviceDict = [[NSMutableDictionary alloc] init];
        deviceLock = [[NSLock alloc] init];
        AOData = [[NSMutableArray alloc] init];
        AOAssignments = [[NSMutableArray alloc] init];
        AIAssignments = [[NSMutableArray alloc] init];
        AIData = [[NSMutableArray alloc] init];
        DIAssignments = [[NSMutableArray alloc] init];
        DIData = [[NSMutableArray alloc] init];
        AOCalibrators = [[NSMutableArray alloc] init];
        for (long c = 0; c < kMaxAOChannels; c++) {
            AOCalibrators[c] = [NSNull null];
        }
        [self loadAOCalibrations];
		[DOAsyncMenu removeAllItems];                   // remove any entries in the dialog pop-up menus
		[DIAsyncMenu removeAllItems];
		[self addDataDevice:[[LLNullDataDevice alloc] init]];
        for (LLDataDevice *dataPlugin in dataPlugins) {
            [self addDataDevice:dataPlugin];
        }
        // register the default data assignments, and then read the default settings
        self.numStandardAI = sizeof(standardAIAssignments) / sizeof(standardAIAssignments[0]);
        for (long s = 0; s < self.numStandardAI; s++) {
            [self assignAIData:standardAIAssignments[s]];
        }
        for (LLDataAssignment *theAssignment in AIAssignments) {
            [self writeDefault:theAssignment registerOnly:YES];
        }
        self.numStandardAO = sizeof(standardAOAssignments) / sizeof(standardAOAssignments[0]);
        for (long s = 0; s < self.numStandardAO; s++) {
            [self assignAOData:standardAOAssignments[s]];
        }
        for (LLDataAssignment *theAssignment in AOAssignments) {
            [self writeDefault:theAssignment registerOnly:YES];
        }
        self.numStandardDI = sizeof(standardDIAssignments) / sizeof(standardDIAssignments[0]);
        for (long s = 0; s < self.numStandardDI; s++) {
            [self assignDIData:standardDIAssignments[s]];
        }
        for (LLDataAssignment *theAssignment in DIAssignments) {
            [self writeDefault:theAssignment registerOnly:YES];
        }
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults registerDefaults:[NSDictionary dictionaryWithObject:@"Synthetic"
                    forKey:kLLDataDeviceDigitalInKey]];
        [defaults registerDefaults:[NSDictionary dictionaryWithObject:@"Synthetic"
                    forKey:kLLDataDeviceDigitalOutKey]];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingsChanged:)
                                                     name:kLLSettingsChangedKey object:nil];
        [self readDefaults];
    }
	return self;
}

- (void)loadAOCalibrations;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    for (long c = 0; c < kMaxAOChannels; c++) {
        NSString *key = [NSString stringWithFormat:@"LLAO%ldCalPath", c];
        NSString *filePath = [defaults stringForKey:key];
        if (filePath == nil) {
            NSString *infoStr = [NSString stringWithFormat: @"No calibration file registered for Analog Out %ld.", c];
            AOCalibrators[c]= [self loadDefaultCalibration:infoStr];
        }
        else {
            NSURL *calibrationURL = [NSURL fileURLWithPath:filePath];
            AOCalibrators[c] = [[LLPowerCalibrator alloc] initFromFile:calibrationURL];
            if (!((LLPowerCalibrator *)AOCalibrators[c]).calibrated) {
                [defaults removeObjectForKey:key];
                NSString *infoStr = [NSString stringWithFormat:@"%@ is not a valid analog out calibration file.",
                                     filePath];
                AOCalibrators[c]= [self loadDefaultCalibration:infoStr];
            }
        }
    }
}

- (LLPowerCalibrator *)loadDefaultCalibration:(NSString *)infoStr;
{
    LLPowerCalibrator *calibrator = nil;
    
    infoStr = [infoStr stringByAppendingString:
        @" Default values will be loaded. Please assign a valid calibration in the Data Assignment settings."];
    [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController" informativeText:infoStr];
    NSString *resourceDirPath = [[NSBundle mainBundle] resourcePath];
    NSArray<NSString *> *contentsOfResourceDir =
                    [[NSFileManager defaultManager] contentsOfDirectoryAtPath:resourceDirPath  error:nil];
    for (NSString *calPath in contentsOfResourceDir) {
        if ([calPath isEqualToString:@"Default Calibration.txt"]) {
            NSString *fileURL = [resourceDirPath stringByAppendingString:
                                 [NSString stringWithFormat:@"/%@", calPath]];
            NSURL *calibrationURL = [NSURL fileURLWithPath:fileURL];
            calibrator = [[LLPowerCalibrator alloc] initFromFile:calibrationURL];
            break;
        }
    }
    if (calibrator == nil || !calibrator.calibrated) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController" informativeText:
         @"Error loading default calibration" terminateAfter:YES];
    }
    return calibrator;
}

// The NIDAQ is the only one that has a console and logs entries, so we just pass all log request to it.
- (BOOL)logEntry:(NSString *)entryString;
{
    LLDataDevice *nidaq = (LLDataDevice *)[self deviceWithName:@"NIDAQ"];
    return [nidaq logEntry:entryString];
}

- (float)maxMWForChannel:(long)c;
{
    if (AOCalibrators[c] == [NSNull null] || !((LLPowerCalibrator *)AOCalibrators[c]).calibrated) {
        return 10.0;
    }
    return ((LLPowerCalibrator *)AOCalibrators[c]).maximumMW;
}

- (float)minMWForChannel:(long)c;
{
    if (AOCalibrators[c] == [NSNull null] || !((LLPowerCalibrator *)AOCalibrators[c]).calibrated) {
        return -10.0;
    }
    return ((LLPowerCalibrator *)AOCalibrators[c]).minimumMW;
}

- (float)maxVForChannel:(long)c;
{
    if (AOCalibrators[c] == [NSNull null] || !((LLPowerCalibrator *)AOCalibrators[c]).calibrated) {
        return 10.0;
    }
    return ((LLPowerCalibrator *)AOCalibrators[c]).maximumMW;
}

- (float)minVForChannel:(long)c;
{
    if (AOCalibrators[c] == [NSNull null] || !((LLPowerCalibrator *)AOCalibrators[c]).calibrated) {
        return -10.0;
    }
    return ((LLPowerCalibrator *)AOCalibrators[c]).minimumV;
}

// Return the name of the device currently assigned to data of a given type
- (NSString *)nameOfDeviceForDataOfType:(NSString *)typeName;
{
	LLDataAssignment *assign;
	NSArray *assignments;
    
    // Check digital in/out assignments first
    if ([typeName isEqualToString:kLLDataDeviceDigitalInKey]) {
        return [[NSUserDefaults standardUserDefaults] stringForKey:kLLDataDeviceDigitalInKey];
    }
    if ([typeName isEqualToString:kLLDataDeviceDigitalOutKey]) {
        return [[NSUserDefaults standardUserDefaults] stringForKey:kLLDataDeviceDigitalOutKey];
    }

    // Check the data type exists
	if ((assignments = [assignmentDict objectForKey:typeName]) == nil) {
		return nil;
	}
	
    // If this assignment is grouped, we don't try to handle this (although we could check whether it's one device).
	if ([assignments count] > 1) {
        return nil;
    };
    
    assign = [assignments objectAtIndex:0];
    return [[dataDevices objectAtIndex:[assign device]] name];
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    int numRows = 0;
    if (tableView == AITable) {
        numRows = (int)AIAssignments.count;
    }
    else if (tableView == DITable) {
        numRows = (int)DIAssignments.count;
    }
    else if (tableView == AOTable) {
        numRows = (int)AOAssignments.count;
    }
    return numRows;
}

// Respond to the OK button on the settings dialog.  The user has been allowed to change entries in the assignment
// tables willy-nilly without any checks. Here, we first check whether all the entries are valid and that each
// assignment has a unique device/channel combination.  If not, we return the user to the table.  If the assignments
// are acceptable, we update the assignment and data arrays.
- (IBAction)ok:(id)sender;
{
    NSArray *tableAssignments[] = {AIAssignments, DIAssignments, AOAssignments};

    LLDataDevice *noneDevice = [self deviceWithName:@"None"];           // get a handle to the "None" device
    for (long typeIndex = 0; typeIndex < kLLAssignmentTypes; typeIndex++) {  // for each type of assignment
        for (long aIndex = 0; aIndex < (long)tableAssignments[typeIndex].count - 1; aIndex++) {
            LLDataAssignment *aAssignment = tableAssignments[typeIndex][aIndex];
            if (aAssignment.device == noneDevice.deviceIndex) {         // duplicates OK on "None" device
                continue;
            }
            for (long bIndex = aIndex + 1; bIndex < (long)tableAssignments[typeIndex].count; bIndex++) {
                LLDataAssignment *bAssignment = tableAssignments[typeIndex][bIndex];
                if (aAssignment.device == bAssignment.device && aAssignment.channel == bAssignment.channel) {
                    [LLSystemUtil runAlertPanelWithMessageText:@"LLDataDeviceController -- Invalid data assignments"
                        informativeText:[NSString stringWithFormat:
                        @"Multiple assignments have selected device %@ and channel %ld. Each assignment must be unique.",
                        ((LLDataDevice *)dataDevices[aAssignment.device]).name, aAssignment.channel]];
                    return;                                             // stay in modal dialog
                }
            }
        }
    }
    [self writeDefaults];
	[NSApp stopModal];
}

// Force a read from all enabled or disabled devices. This is needed to purge the buffers after
// the data devices have been disabled. For normal reads, we don't want to be spending the time
// to query the disabled devices.

- (void)readDataFromDevices;
{
	[self contingentReadDataFromDevices:NO];
}

// Modify an LLDataAssignment based on values stored in defaults.  The deviceName
// is stored as a string, and is converted to an index before use.  If the name doesn't
// correspond to an existing device, it reverts to the Null device.  Other entries are
// not checked for validity.

- (BOOL)readDefault:(LLDataAssignment *)assign pTiming:(float *)pTiming;
{
    NSString *key = [NSString stringWithFormat:@"%@%@", kLLDataAssignmentKey, [assign name]];
	if (assign.type == kLLAIData) {
        key = [key stringByAppendingFormat:@"%ld", [assign groupIndex]];
	}
    NSArray *defaultsArray = [[NSUserDefaults standardUserDefaults] arrayForKey:key];
	if (defaultsArray != nil) {
        assign.device = [self indexForDeviceName:[defaultsArray objectAtIndex:kLLDeviceName]];
        assign.channel = [[defaultsArray objectAtIndex:kLLChannelIndex] intValue];
        *pTiming = [[defaultsArray objectAtIndex:kLLRateIndex] floatValue];
        return YES;
	}
	return NO;
}

- (void)readDefaults;
{
    float timing = 0;
    long numDeviceChannels;
    NSMutableArray *assignmentTypes[] = {AIAssignments, DIAssignments, AOAssignments};
    
    for (LLDataAssignmentType type = 0; type < kLLAssignmentTypes; type++) {
        for (LLDataAssignment *theAssignment in assignmentTypes[type]) {
            [self readDefault:theAssignment pTiming:&timing];
            theAssignment.device = MIN(theAssignment.device, dataDevices.count - 1);
            LLDataDevice *theDevice = dataDevices[theAssignment.device];
            switch (type) {
                case kLLAIData:
                    numDeviceChannels = ((LLDataDevice *)dataDevices[theAssignment.device]).numDeviceAIChannels;
                    theAssignment.channel = MIN(theAssignment.channel, numDeviceChannels);
                    [theDevice setAIPeriodMS:timing channel:theAssignment.channel];
                    break;
                case kLLAOData:
                    numDeviceChannels = ((LLDataDevice *)dataDevices[theAssignment.device]).numDeviceAOChannels;
                    theAssignment.channel = MIN(theAssignment.channel, numDeviceChannels);
                    [theDevice setAOPeriodMS:timing channel:theAssignment.channel];
                    break;
                case kLLDIData:
                    numDeviceChannels = ((LLDataDevice *)dataDevices[theAssignment.device]).numDeviceDIChannels;
                    theAssignment.channel = MIN(theAssignment.channel, numDeviceChannels);
                    [theDevice setDIPeriodMS:timing channel:theAssignment.channel];
                   break;
                case kLLAssignmentTypes:
                    break;
            }
        }
    }
}

// We once had each task plugin specify all the data types that it wanted to consider, and then removed all those
// assignments when the plugin was deactivated. Since moving to LLBehaveMonitors, we have overlapping needs,
// so most data assignments are loaded when the LLDataDeviceController has its LLDataDevices in place. We've
// left removeTaskAssignments to provide the ability of plugins to assign some uniquely specific data assignments.
// Here, we just use the counts set up earlier to remove any task-specific assignments.

- (void)removeTaskAssignments;
{
	[deviceLock lock];
    while (AIAssignments.count > self.numStandardAI) {
        LLDataAssignment *theAssignment = [AIAssignments lastObject];
        [assignmentDict removeObjectForKey:theAssignment.name];
        [AIAssignments removeLastObject];
    }
    [AITable noteNumberOfRowsChanged];
    while (DIAssignments.count > self.numStandardDI) {
        LLDataAssignment *theAssignment = [DIAssignments lastObject];
        [assignmentDict removeObjectForKey:theAssignment.name];
        [DIAssignments removeLastObject];
    }
    [DITable noteNumberOfRowsChanged];
    while (AOAssignments.count > self.numStandardAO) {
        LLDataAssignment *theAssignment = [AOAssignments lastObject];
        [assignmentDict removeObjectForKey:theAssignment.name];
        [AOAssignments removeLastObject];
        [AOTable noteNumberOfRowsChanged];
    }
    [AOTable noteNumberOfRowsChanged];
    [dataDevices makeObjectsPerformSelector:@selector(disableDevice)];
	[deviceLock unlock];
}

// Any of several devices might be used to deliver millisecond rewards, which involve control of a solenoid.
// Instruct the current asynchronous digital output device.
- (void)rewardMS:(float)rewardMS;
{
    LLDataDevice *rewardDevice =
            [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults] stringForKey:kLLDataDeviceDigitalOutKey]];
    [rewardDevice rewardMS:rewardMS];
}

// Microliter rewards can only be delivered by the NE500 pump, so there are no device decisions to
// be made for rewardUL
- (void)rewardUL:(float)rewardUL;
{
    [self.rewardPump doMicroliters:rewardUL];
}

- (void)setAOPowerToMinimum;
{
    for (LLDataDevice *device in dataDevices) {
        [device setAOPowerToMinimum];
    }
}

- (void)setAOPowerToMinimumForChannel:(long)channel;
{
    for (LLDataDevice *device in dataDevices) {
        if (device.numDeviceAOChannels >= channel + 1) {
            [device setAOPowerToMinimumForChannel:channel];
        }
    }
}

- (void)shutter:(ShutterState)state;
{
    LLDataDevice *shutterDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
    [shutterDevice shutter:state];
}

- (void)startDevices;
{
	[dataDevices makeObjectsPerformSelector:@selector(startDevice)];
}


- (BOOL)setTimer:(long)timerChannel state:(long)timerState;
{
    LLDataDevice *timerDevice = [deviceDict objectForKey:[[NSUserDefaults standardUserDefaults]
                                                                        stringForKey:kLLDataDeviceDigitalOutKey]];
    return [timerDevice setTimer:timerChannel state:timerState];
}

// settingsChanged gets called the settings file is changed.  We assume that this only takes place with all the device
// out of action
- (void)settingsChanged:(NSNotification *)notification;
{
    [dataDevices makeObjectsPerformSelector:@selector(disableDevice)];
    [self readDefaults];
    [self enableDevicesAndChannels];
}

- (void)setupAONoise:(LLNoiseProfile *)profile meanPowerMW:(float)meanPowerMW
                                                pulseContrast:(float)pulseContrast outputRateHz:(float)outputRateHz;
{
    NSArray *assignments = assignmentDict[@"opto0"];
    LLDataAssignment *assign = [assignments objectAtIndex:0];           // use the first device to get the Class
    LLDataDevice *device = dataDevices[assign.device];
    [device setupAONoise:profile channel:assign.channel meanPowerMW:meanPowerMW
                                                pulseContrast:pulseContrast outputRateHz:outputRateHz];
}

- (void)setupAOTrain:(PulseTrainData *)pTrain;
{
    LLDataDevice *device = [self deviceForDataOfType:@"opto0"];
    if (device.numDeviceAOChannels >= 1) {
        [device setupAOTrain:pTrain];
    }
}

- (void)setupAOOptoTrain:(OptoTrainData)optoTrain;
{
    NSArray *assignments = assignmentDict[@"opto0"];
    LLDataAssignment *assign = [assignments objectAtIndex:0];           // use the first device to get the Class
    LLDataDevice *device = dataDevices[assign.device];
    if (device.numDeviceAOChannels >= assign.channel) {
        [device setupAOOptoTrain:optoTrain channel:assign.channel
                                            outputRateHz:[device AOPeriodMSForChannel:assign.channel]];
    }
}

// Paired pulses must be on the same device.  We force them to channels 0, 1 on the device selected for @"opto0".
- (void)setupAOPulse0:(LLPulseProfile *)pulse0 pulse1:(LLPulseProfile *)pulse1;
{
    LLDataDevice *device = [self deviceForDataOfType:@"opto0"];
    if (device.numDeviceAOChannels >= kAOPairChannels) {
        [device setupAOPulse0:pulse0 pulse1:pulse1];
    }
}

- (void)setupAOPulse0MW:(float)pulse0MW duration0MS:(long)dur0MS delay0MS:(long)delay0MS
                        pulse1MW:(float)pulse1MW duration1MS:(long)dur1MS delay1MS:(long)delay1MS;
{
    LLDataDevice *device = [self deviceForDataOfType:@"opto0"];
    if (device.numDeviceAOChannels >= kAOPairChannels) {
        LLPulseProfile *pulseProfile = [LLPulseProfile profileWithPowerMW:pulse0MW durationMS:dur0MS delayMS:0.0];
        LLPulseProfile *quenchProfile = [LLPulseProfile profileWithPowerMW:pulse1MW durationMS:dur1MS delayMS:delay1MS];
        [self setupAOPulse0:pulseProfile pulse1:quenchProfile];
    }
}

- (BOOL)startScanOfType:(TaskType)type;
{
    return [self startScanOfType:type allowExtTrigger:YES];
}

- (BOOL)startScanOfType:(TaskType)type allowExtTrigger:(BOOL)allowExtTrigger;
{
    BOOL result = NO;
    switch (type) {
        // In the current implementation, we force all AO channels to have the same device and period.  We therefore
        // only need to call the device associated with the AO channel
        case kAnalogOutputType:
            return [[self deviceForDataOfType:@"opto0"] startScanOfType:kAnalogOutputType
                                                                                allowExtTrigger:allowExtTrigger];
            break;
        default:
            break;
    }
    return result;
}

- (void)stopDevices;
{
	[dataDevices makeObjectsPerformSelector:@selector(stopDevice)];
}

- (BOOL)stopScanOfType:(TaskType)type;
{
    BOOL result = NO;
    switch (type) {
        case kAnalogOutputType:
            for (LLDataDevice *device in dataDevices) {
                result = result | [device stopScanOfType:type];
            }
            break;
        default:
            break;
    }
    return result;
}
- (BOOL)syntheticPhotodiode;
{
    NSString *deviceName = [self nameOfDeviceForDataOfType:@"photodiode"];
    return ([deviceName isEqualToString:@"Synthetic"] || [deviceName isEqualToString:@"None"]);
}
    
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
	LLDataAssignment *assign;
    float (^getPeriodMS)(void);

    if (tableView == AITable) {
        NSParameterAssert(row >= 0 && row < AIAssignments.count);
        assign = AIAssignments[row];
        getPeriodMS = ^{
             return [[self->dataDevices objectAtIndex:[assign device]] AIPeriodMSForChannel:[assign channel]];
        };
    }
    else if (tableView == AOTable) {
        NSParameterAssert(row >= 0 && row < AOAssignments.count);
        assign = AOAssignments[row];
        getPeriodMS = ^{
            return [[self->dataDevices objectAtIndex:[assign device]] AOPeriodMSForChannel:[assign channel]];
        };
    }
    else if (tableView == DITable) {
        NSParameterAssert(row >= 0 && row < DIAssignments.count);
        assign = DIAssignments[row];
        getPeriodMS = ^{
            return [[self->dataDevices objectAtIndex:[assign device]] DIPeriodMSForChannel:[assign channel]];
        };
    }
    else {
        return nil;
    }
	if ([[tableColumn identifier] isEqual:@"name"]) {
		return ([assign groupIndex] == 0) ? assign.name :  @"\"";
	}
	else if ([[tableColumn identifier] isEqual:@"device"]) {
		return [NSNumber numberWithInt:(int)assign.device];
	}
	else if ([[tableColumn identifier] isEqual:@"channel"]) {
		return [NSNumber numberWithInt:(int)assign.channel];
	}
    else if ([[tableColumn identifier] isEqual:@"freqHz"]) {
        float periodMS = getPeriodMS();
        return [NSNumber numberWithLong:round(1000.0 / periodMS)];
    }
	else if ([[tableColumn identifier] isEqual:@"periodMS"]) {
        float periodMS = getPeriodMS();
        return [NSNumber numberWithFloat:periodMS];
	}
    else {
        NSLog(@"LLDataDeviceController: unrecognized table column identifier");
        return @"";
    }
}

// This method is called when the user has put a new entry in the table.  We need to validate
// all changes and update the LLDataAssignment and associated NSData objects.
- (void)tableView:(NSTableView *)aTableView setObjectValue:(id)theObject forTableColumn:(NSTableColumn *)aTableColumn
              row:(int)rowIndex;
{
    float periodMS;
    NSArray *assignments;
    NSMutableArray *typeData;
    void (^setPeriodMS)(void);
    LLDataAssignment *assign;

    if (theObject == nil) {
        return;
    }
    if ([aTableColumn.identifier isEqual:@"freqHz"]) {
        periodMS = 1000.0 / [theObject floatValue];
    }
    else if ([aTableColumn.identifier isEqual:@"periodMS"]) {
        periodMS = [theObject floatValue];
    }
    else {
        periodMS = 1.0;
    }
    if (aTableView == AITable) {
        assignments = AIAssignments;
        NSParameterAssert(rowIndex >= 0 && rowIndex < assignments.count);
        assign = assignments[rowIndex];
        typeData = AIData;
        setPeriodMS = ^{
            [((LLDataDevice *)self->dataDevices[assign.device]) setAIPeriodMS:periodMS channel:assign.channel];
        };
    }
    else if (aTableView == AOTable) {
        assignments = AOAssignments;
        NSParameterAssert(rowIndex >= 0 && rowIndex < assignments.count);
        assign = assignments[rowIndex];
        typeData = AOData;
        setPeriodMS = ^{
            [((LLDataDevice *)self->dataDevices[assign.device]) setAOPeriodMS:periodMS channel:assign.channel];
            return;
        };
    }
    else if (aTableView == DITable) {
        assignments = DIAssignments;
        NSParameterAssert(rowIndex >= 0 && rowIndex < assignments.count);
        assign = assignments[rowIndex];
        typeData = DIData;
        setPeriodMS = ^{
            [((LLDataDevice *)self->dataDevices[assign.device]) setDIPeriodMS:periodMS channel:assign.channel];
        };
    }
    else {
        return;
    }
    // Change the device
    [deviceLock lock];
    if ([aTableColumn.identifier isEqual:@"device"]) {
        long newDeviceIndex = [theObject intValue];
		if (newDeviceIndex < dataDevices.count) {
            assign.channel = MIN(assign.channel, ((NSMutableArray *)typeData[newDeviceIndex]).count - 1);
            // In the current implementation, we force all AO channels to have the same device and sample period
            if (aTableView == AOTable) {
                for (LLDataAssignment *a in AOAssignments) {
                    a.device = newDeviceIndex;
                    ((NSMutableData *)typeData[newDeviceIndex][a.channel]).length = 0;    // clear new buffer
                }
            }
            else {
                assign.device = newDeviceIndex;
                ((NSMutableData *)typeData[newDeviceIndex][assign.channel]).length = 0;    // clear new buffer
            }
		}
	}
    // Change the channel
	else if ([aTableColumn.identifier isEqual:@"channel"]) {
        long newChannel = [theObject intValue];
        assign.channel = MIN(newChannel, ((NSMutableArray *)typeData[assign.device]).count - 1);
        ((NSMutableData *)typeData[assign.device][assign.channel]).length = 0;
	}
    // Change the frequency
    else if ([aTableColumn.identifier isEqual:@"freqHz"]) {
        setPeriodMS();
    }
    // Change the period
	else if ([aTableColumn.identifier isEqual:@"periodMS"]) {
        setPeriodMS();
	}
    ((NSMutableData *)typeData[assign.device][assign.channel]).length = 0;       // clear any old data
    [deviceLock unlock];
	[aTableView reloadData];                                                    // display any revisions we've made
}

- (void)terminate;
{
    [dataDevices makeObjectsPerformSelector:@selector(terminate)];
    [dataDevices removeAllObjects];
}

- (BOOL)testPhotoDiode;
{
    NSArray *assignArray = [assignmentDict objectForKey:@"photodiode"];
    LLDataAssignment *assign = assignArray[0];
    LLDataDevice *diodeDevice = dataDevices[assign.device];
    return [diodeDevice testPhotodiode];
}

- (BOOL)usingSyntheticDevice;
{
    BOOL result = NO;
    NSArray *assignmentArray = [self allDataParam];
    if (assignmentArray == nil) {                                // no assignments?
        return result;
    }
    for (NSValue *paramValue in assignmentArray) {
        DataParam dataParam;
        [paramValue getValue:&dataParam];
        if (strcmp((char *)dataParam.deviceName, "Synthetic") == 0) {
            result = YES;
            break;
        }
    }
    if (!result) {
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        result = ([[defaults stringForKey:kLLDataDeviceDigitalInKey] isEqualToString:@"Synthetic"] ||
                  [[defaults stringForKey:kLLDataDeviceDigitalOutKey] isEqualToString:@"Synthetic"]);
    }
    return result;
}

// Write values for one LLDataAssignment to standardUserDefaults
- (void)writeDefault:(LLDataAssignment *)assign;
{
    [self writeDefault:assign registerOnly:NO];
}

// Write, or optionally register, values for one LLDataAssignment to standardUserDefaults
- (void)writeDefault:(LLDataAssignment *)assign registerOnly:(BOOL)registerOnly;
{
	float timing;
	NSString *key;
	long channel = assign.channel;
	LLDataDevice *dataDevice = [dataDevices objectAtIndex:assign.device];

	if ([assign type] == kLLAIData) {
		timing = [dataDevice AIPeriodMSForChannel:channel];
		key = [NSString stringWithFormat:@"%@%@%ld", kLLDataAssignmentKey, assign.name,  assign.groupIndex];
	}
    else if ([assign type] == kLLDIData) {
        timing = [dataDevice DIPeriodMSForChannel:channel];
        key = [NSString stringWithFormat:@"%@%@", kLLDataAssignmentKey, assign.name];
    }
    else if ([assign type] == kLLAOData) {
        timing = [dataDevice AIPeriodMSForChannel:channel];
        key = [NSString stringWithFormat:@"%@%@", kLLDataAssignmentKey, assign.name];
    }
	else {
		return;
	}
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSArray *writeArray = [NSArray arrayWithObjects:[dataDevice name], [NSNumber numberWithLong:channel],
                           [NSNumber numberWithFloat:timing], nil];
    if (registerOnly) {
        [defaults registerDefaults:[NSDictionary dictionaryWithObject:writeArray forKey:key]];
    }
    else {
        [defaults setObject:writeArray forKey:key];
    }
}

// Write values for all known LLDataAssignment to NSstandardUserDefaults
- (void)writeDefaults;
{
    for (LLDataAssignment *theAssignment in AIAssignments) {
        [self writeDefault:theAssignment registerOnly:NO];
    }
    for (LLDataAssignment *theAssignment in AOAssignments) {
        [self writeDefault:theAssignment registerOnly:NO];
    }
    for (LLDataAssignment *theAssignment in DIAssignments) {
        [self writeDefault:theAssignment registerOnly:NO];
    }
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    LLDataDevice *inDevice = [deviceDict objectForKey:[defaults stringForKey:kLLDataDeviceDigitalInKey]];
    [defaults setObject:inDevice.name forKey:kLLDataDeviceDigitalInKey];
    LLDataDevice *outDevice = [deviceDict objectForKey:[defaults stringForKey:kLLDataDeviceDigitalOutKey]];
    [defaults setObject:outDevice.name forKey:kLLDataDeviceDigitalOutKey];
}

@end

