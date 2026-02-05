//
//  LLStandardDataEvents.h
//  Lablib
//
//  Created by John Maunsell on Sat May 31 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import <Lablib/LLDataDoc.h>

#define kLLEyeWindowEventDesc \
{{"long",   "shape", 1, offsetof(EyeWindowData, shape)},\
{"long",    "index", 1, offsetof(EyeWindowData, index)},\
{"CGFloat", "windowDeg.origin.x", 1, offsetof(EyeWindowData, windowDeg.origin.x)},\
{"CGFloat", "windowDeg.origin.y", 1, offsetof(EyeWindowData, windowDeg.origin.y)},\
{"CGFloat", "windowDeg.size.width", 1, offsetof(EyeWindowData, windowDeg.size.width)},\
{"CGFloat", "windowDeg.size.height", 1, offsetof(EyeWindowData, windowDeg.size.height)},\
{"CGFloat", "windowUnits.origin.x", 1, offsetof(EyeWindowData, windowUnits.origin.x)},\
{"CGFloat", "windowUnits.origin.y", 1, offsetof(EyeWindowData, windowUnits.origin.y)},\
{"CGFloat", "windowUnits.size.width", 1, offsetof(EyeWindowData, windowUnits.size.width)},\
{"CGFloat", "windowUnits.size.height", 1, offsetof(EyeWindowData, windowUnits.size.height)},\
{nil}}

typedef struct {
    short channel;                      // spike channel
    long time;                          // spike time
} TimestampData;

typedef struct {
    short channel;                      // spike channel
    short data;                         // channel data
} ADData;

typedef struct {    
    short device;                       // data device index
    short channel;                      // spike channel
    long time;                          // spike time
} DeviceTimestampData;

typedef struct {    
    short device;                       // data device index
    short channel;                      // spike channel
    short data;                         // channel data
} DeviceADData;

typedef struct {    
    short device;                       // data device index
    short channel;                      // data channel
    long count;                         // number of samples or timestamps
} DeviceDataHeader;

typedef struct {
    long    shape;                      // window shape
    long    index;                      // window id
    NSRect  windowDeg;                  // window in degrees
    NSRect  windowUnits;                // window in A/D eye units
} EyeWindowData;

#define kLLEyeXChannel            0
#define kLLEyeYChannel            1

typedef NS_ENUM(long, EOTType) {kEOTNoCode = -1, kEOTCorrect = 0, kEOTWrong, kEOTFailed, kEOTBroke, kEOTIgnored, kEOTQuit, kEOTTypes};
typedef NS_ENUM(long, CertifyType) {kCertifyVideoBit = 0, kCertifyDataBit, kCertifyTypes};
typedef NS_ENUM(long, TaskMode) {kTaskIdle, kTaskStopping, kTaskRunning, kTaskEnding, kTaskQuitting, kTaskModes};

#define kLLFileOpen     0
#define kLLFileOpenBit  4
#define kLLFileOpenMask (0x00000001 << kLLFileOpenBit)
#define kLLTaskModeMask 0x0000000f
#define kLLMaxEOTColors 8
#define kGuns           3

@interface LLStandardDataEvents : NSObject {

}
+ (long)countOfEventsWithDataDefs;
+ (NSColor *)eotColor:(long)index;
+ (EventDefinition *)eventsWithDataDefs;
+ (NSString *)trialEndName:(short)eotCode;
@end
