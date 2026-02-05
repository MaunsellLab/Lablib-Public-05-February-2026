//
// LLStandardDataEvents.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLStandardDataEvents.h>
#import <Lablib/LLDisplays.h>
#import <Lablib/LLEyeCalibrator.h>
#import <Lablib/LLDataDeviceController.h>

// Definitation for the contents of Cocoa structures that might appear in data events

EventDataDef NSAffineTransformStructDataDef[] = {
	{"CGFloat", "m11", 1, offsetof(NSAffineTransformStruct, m11)},
	{"CGFloat", "m12", 1, offsetof(NSAffineTransformStruct, m12)},
	{"CGFloat", "m21", 1, offsetof(NSAffineTransformStruct, m21)},
	{"CGFloat", "m22", 1, offsetof(NSAffineTransformStruct, m22)},
	{"CGFloat", "tX", 1, offsetof(NSAffineTransformStruct, tX)},
	{"CGFloat", "tY", 1, offsetof(NSAffineTransformStruct, tY)},
	{nil},
};

EventDataDef NSPointDataDef[] = {
	{"CGFloat", "x", 1, offsetof(NSPoint, x)},
	{"CGFloat", "y", 1, offsetof(NSPoint, y)},
	{nil},
};

EventDataDef NSSizeDataDef[] = {
	{"CGFloat", "width", 1, offsetof(NSSize, width)},
	{"CGFloat", "height", 1, offsetof(NSSize, height)},
	{nil},
};

EventDataDef NSRectDataDef[] = {
	{"struct", "origin", 1, offsetof(NSRect, origin), sizeof(NSPoint), NSPointDataDef},
	{"struct", "size", 1, offsetof(NSRect, size), sizeof(NSSize), NSSizeDataDef},
	{nil},
};

// Definitiona of Lablib structures that might appear in data events

EventDataDef RGBDoubleDef[] = {
	{"double", "red", 1, offsetof(RGBDouble, red)},
	{"double", "green", 1, offsetof(RGBDouble, green)},
	{"double", "blue", 1, offsetof(RGBDouble, blue)},
	{nil},
};

EventDataDef ADDataDef[] = {
    {"short",	"channel", 1, offsetof(ADData, channel)},
    {"short",	"data", 1, offsetof(ADData, data)},
    {nil}};

EventDataDef dataParamDef[] = {
    {"char",	"dataName", sizeof(Str31), offsetof(DataParam, dataName)},
    {"char",	"deviceName", sizeof(Str31), offsetof(DataParam, deviceName)},
    {"long",	"channel", 1, offsetof(DataParam, channel)},
    {"float",	"timing", 1, offsetof(DataParam, timing)},
    {"long",	"type", 1, offsetof(DataParam, type)},
    {nil}};

EventDataDef displayParamDataDef[] = {
    {"double",	"frameRateHz", 1, offsetof(DisplayParam, frameRateHz)},
    {"long",	"pixelBits", 1, offsetof(DisplayParam, pixelBits)},
    {"long",	"widthPix", 1, offsetof(DisplayParam, widthPix)},
    {"long",	"heightPix", 1, offsetof(DisplayParam, heightPix)},
    {"struct", "CIEx", 1, offsetof(DisplayParam, CIEx), sizeof(RGBDouble), RGBDoubleDef},
    {"struct", "CIEy", 1, offsetof(DisplayParam, CIEy), sizeof(RGBDouble), RGBDoubleDef},
    {"double",	"distanceMM", 1, offsetof(DisplayParam, distanceMM)},
    {"double",	"widthMM", 1, offsetof(DisplayParam, widthMM)},
    {"double",	"heightMM", 1, offsetof(DisplayParam, heightMM)},
    {nil}};

EventDataDef eyeCalibrationDataDef[] = {
    {"float",	"offsetSizeDeg", 1, offsetof(LLEyeCalibrationData, offsetSizeDeg)},
    {"struct", "currentOffsetDeg", 1, offsetof(LLEyeCalibrationData, currentOffsetDeg), sizeof(NSPoint), NSPointDataDef},
    {"struct", "targetDeg", kLLEyeCalibratorOffsets, offsetof(LLEyeCalibrationData, targetDeg), sizeof(NSPoint), NSPointDataDef},
    {"struct", "actualUnits", kLLEyeCalibratorOffsets, offsetof(LLEyeCalibrationData, actualUnits), sizeof(NSPoint), NSPointDataDef},
    {"struct", "cal", 1, offsetof(LLEyeCalibrationData, calibration), sizeof(NSAffineTransformStruct), NSAffineTransformStructDataDef},
    {nil}};

EventDataDef fixWindowDataDef[] = {
    {"long",	"index", 1, offsetof(EyeWindowData, index)},
    {"struct", "windowDeg", 1, offsetof(EyeWindowData, windowDeg), sizeof(NSRect), NSRectDataDef},
    {"struct", "windowUnits", 1, offsetof(EyeWindowData, windowUnits), sizeof(NSRect), NSRectDataDef},
    {nil}};
		
EventDataDef timestampDef[] = {
    {"short",	"channel", 1, offsetof(TimestampData, channel)},
    {"long",	"time", 1, offsetof(TimestampData, time)},
    {nil}};

//	event name				bytes in one data element		definition of data
//
// definition of the data has the following field:
//	typeName, dataName, elements (for arrays), offsetBytes (in structs), elementBytes, contents (for structs),
// tags (for structs)

static EventDefinition standardEventsWithDataDefs[] = {
	{"fileEnd",			    0,						{"no data"}},
	{"trialStart",			sizeof(long),			{"long"}},
	{"trialEnd",			sizeof(long),			{"long"}},
	{"trialCertify",		sizeof(long),			{"long"}},
	{"spikeZero",			sizeof(long),			{"long"}},
	{"sampleZero",			sizeof(long),			{"long"}},
    {"timestamp",           sizeof(TimestampData),  {"struct", "spike", 1, 0, sizeof(TimestampData), timestampDef}},
    {"spike",               sizeof(TimestampData),  {"struct", "spike", 1, 0, sizeof(TimestampData), timestampDef}},
	{"spike0",				sizeof(long),			{"long"}},
	{"sample",				sizeof(ADData),			{"struct", "ADData", 1, 0, sizeof(ADData), ADDataDef}},
	{"sample01",			sizeof(short),		    {"short", "sample01", 2}},
	{"dataParam",			sizeof(DataParam),		{"struct", "dataParam", 1, 0, sizeof(DataParam), dataParamDef}},
	{"eyeData",			    sizeof(short),		    {"short", "eyeData", -1, 0, sizeof(short)}},
	{"eyePData",			sizeof(short),			{"short", "eyePData", -1, 0, sizeof(short)}},
	{"eyeXData",			sizeof(short),			{"short", "eyeXData", -1, 0, sizeof(short)}},
	{"eyeYData",			sizeof(short),			{"short", "eyeYData", -1, 0, sizeof(short)}},
	{"eyeLXData",			sizeof(short),			{"short", "eyeLXData", -1, 0, sizeof(short)}},
	{"eyeLYData",			sizeof(short),			{"short", "eyeLYData", -1, 0, sizeof(short)}},
	{"eyeLPData",			sizeof(short),			{"short", "eyeLPData", -1, 0, sizeof(short)}},
	{"eyeRXData",			sizeof(short),			{"short", "eyeRXData", -1, 0, sizeof(short)}},
	{"eyeRYData",			sizeof(short),			{"short", "eyeRYData", -1, 0, sizeof(short)}},
	{"eyeRPData",			sizeof(short),			{"short", "eyeRPData", -1, 0, sizeof(short)}},
	{"spikeData",			sizeof(short),			{"short", "spikeData", -1, 0, sizeof(short)}},
	{"VBLData",			    sizeof(short),			{"short", "VBLData", -1, 0, sizeof(short)}},
	{"stimulusOn",			sizeof(long),			{"long"}},
	{"stimulusOff",		    sizeof(long),			{"long"}},
	{"eyeWindow",			sizeof(EyeWindowData),	{"struct", "fixWindowData", 1, 0, sizeof(EyeWindowData),
                                                            fixWindowDataDef}},
	{"eyeCalibration",		sizeof(LLEyeCalibrationData), {"struct", "eyeCalibrationData", 1, 0,
                                                            sizeof(LLEyeCalibrationData), eyeCalibrationDataDef}},
	{"eyeLeftCalibration",	sizeof(LLEyeCalibrationData), {"struct", "eyeLeftCalibrationData", 1, 0,
                                                            sizeof(LLEyeCalibrationData), eyeCalibrationDataDef}},
	{"eyeRightCalibration", sizeof(LLEyeCalibrationData), {"struct", "eyeRightCalibrationData", 1, 0,
                                                            sizeof(LLEyeCalibrationData), eyeCalibrationDataDef}},
	{"displayCalibration",  sizeof(DisplayParam),	{"struct", "displayCalibration", 1, 0,
                                                            sizeof(DisplayParam), displayParamDataDef}},
    {"frameRateHz",         sizeof(float),          {"float"}},
	{"fixOn",				0,						{"no data"}},
	{"fixOff",				0,						{"no data"}},
	{"fixate",				0,						{"no data"}},
    {"leverDown",           0,                      {"no data"}},
    {"leverUp",             0,                      {"no data"}},
    {"leverDownTime",       sizeof(long),           {"long"}},
    {"leverUpTime",         sizeof(long),           {"long"}},
    {"lickStartTime",       sizeof(long),           {"long"}},
    {"lickEndTime",         sizeof(long),           {"long"}},
    {"keyDown",             0,                      {"no data"}},
    {"keyUp",               0,                      {"no data"}},
    {"photodiodeTime",      sizeof(long),           {"long"}},
    {"acquireTimeS",        sizeof(float),          {"float"}},
	{"blocked",			    0,						{"no data"}},
    {"reactMS",             sizeof(long),           {"long"}},
    {"reward",              sizeof(float),          {"float"}},         // might be µL or ms
    {"tooFastMS",           sizeof(long),           {"long"}},
    {"videoRetrace",        sizeof(long),           {"long"}},
    {"subjectNumber",       sizeof(long),           {"long"}},
    {"extendedEOT",         sizeof(long),           {"long"}},
    {"version",             sizeof(float),          {"float"}},
	{"text",				sizeof(char),			{"string", "text", -1}}
};

// Standard events with data definitions

static float eotColorValues[kLLMaxEOTColors][kGuns] = {
    {0.0, 0.7, 0.0},		// green
    {0.9, 0.0, 0.0},		// red
    {0.6, 0.4, 0.2},		// brown
    {0.0, 0.0, 1.0},		// blue
    {0.5, 0.5, 0.5},		// gray
    {1.0, 0.5, 0.0},		// orange
    {0.7, 0.0, 0.7},		// purple
    {0.0, 0.0, 0.0},		// black
};

static NSString *eotNames[] = {@"Correct", @"Wrong", @"Failed", @"Broke", @"Ignored", @"Quit"};

@implementation LLStandardDataEvents

+ (long)countOfEventsWithDataDefs;
{
	return (sizeof(standardEventsWithDataDefs) / sizeof(EventDefinition));
}

// Colors for behavioral end of trial codes

+ (NSColor *)eotColor:(long)index;
{
	if (index >= kLLMaxEOTColors) {
		return [NSColor whiteColor];
	}
	return [NSColor colorWithDeviceRed:eotColorValues[index][0] green:eotColorValues[index][1]
					blue:eotColorValues[index][2] alpha:1.0];
}

+ (EventDefinition *)eventsWithDataDefs;
{
	return standardEventsWithDataDefs;
}

+ (NSArray<NSColor *> *)standardEOTColorOrder;
{
    NSMutableArray *cArray = [[NSMutableArray alloc] init];
    for (long index = 0; index < kLLMaxEOTColors; index++) {
        [cArray addObject:[LLStandardDataEvents eotColor:index]];
    }
    return cArray;
}

+ (NSString *)trialEndName:(short)eotCode;
{
	if (eotCode >= 0 && eotCode < kEOTTypes) {
		return eotNames[eotCode];
	}
	else {
		return [NSString stringWithFormat:@"EOT %d", eotCode];
    }
}

@end
