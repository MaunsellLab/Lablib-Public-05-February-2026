//
// LLBinocCalibrator.m
// Lablib
//
// Copyright 2012-2026 All rights reserved.
//

#import <Lablib/LLBinocCalibrator.h>
#import <Lablib/LLDisplayPhysical.h>

#define kDefaultCorrectFactor   0.025
#define kDefaultOffsetDeg       1.0
#define kDefaultM11             0.001
#define kDefaultM12             0.0
#define kDefaultM21             0.0
#define kDefaultM22             0.001
#define kDefaultTX              0.0
#define kDefaultTY              0.0

NSString *LLFixCalLM11Key = @"LLFixCalLM11";
NSString *LLFixCalLM12Key = @"LLFixCalLM12";
NSString *LLFixCalLM21Key = @"LLFixCalLM21";
NSString *LLFixCalLM22Key = @"LLFixCalLM22";
NSString *LLFixCalLTXKey = @"LLFixCalLTX";
NSString *LLFixCalLTYKey = @"LLFixCalLTY";
NSString *LLFixCalRM11Key = @"LLFixCalRM11";
NSString *LLFixCalRM12Key = @"LLFixCalRM12";
NSString *LLFixCalRM21Key = @"LLFixCalRM21";
NSString *LLFixCalRM22Key = @"LLFixCalRM22";
NSString *LLFixCalRTXKey = @"LLFixCalRTX";
NSString *LLFixCalRTYKey = @"LLFixCalRTY";

@interface LLBinocCalibrator()

@property NSMutableArray *editFields;

@end

@implementation LLBinocCalibrator

NSPoint offsetDeg[kLLEyeCalibratorOffsets];
NSPoint screenCenterDeg;

- (NSAffineTransformStruct)calibration;
{
    return [calibrators[kLeftEye] calibration];
}

- (NSAffineTransformStruct)calibrationForEye:(long)eyeIndex;
{
    return [calibrators[eyeIndex] calibration];
}

- (LLEyeCalibrationData *)calibrationData;
{    
    return [calibrators[kLeftEye] calibrationData];
}

- (LLEyeCalibrationData *)calibrationDataForEye:(long)eyeIndex;
{    
    return [calibrators[eyeIndex] calibrationData];
}

// Return the current calibration offset, without the azimuth or elevation offset

- (float)calibrationOffsetDeg;
{
    return [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey];
}

- (NSPoint)calibrationOffsetPointDeg;
{
    return offsetDeg[self.offsetIndex];
}

- (LLEyeCalibrator *)calibratorForEye:(long)eyeIndex;
{
    return calibrators[eyeIndex];
}

- (IBAction)changeToDefaults:(id)sender;
{
    [calibrators[kLeftEye] changeToDefaults:self];
    [calibrators[kRightEye] changeToDefaults:self];
}

- (void)dealloc;
{
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLViewOriginXDegKey];
    [[NSUserDefaults standardUserDefaults] removeObserver:self forKeyPath:kLLViewOriginYDegKey];
}

- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint;
{   
    return [calibrators[kLeftEye] degPointFromUnitPoint:unitPoint];
}

- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint forEye:(long)eyeIndex;
{   
    return [calibrators[eyeIndex] degPointFromUnitPoint:unitPoint];
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"%@:\n Left: %@\n Right %@", [self class],
        calibrators[kLeftEye].description, calibrators[kRightEye].description];
}

// We were getting crashes when updating the user defaults associated with calibration if the user
// was editing one of the NSTextFields.  This seems to be some problem stemming from having both the
// LLBinocCalibrator and its two subordinate LLEyeCalibrators using key-value binding on the values in the
// user defaults.  We can avoid this problem by detecting ongoing editing of the relevant NSTextFields and
// aborting that editing.  However, most of the relevant API is only allowed on the main thread.  This includes
// accessing the list of subview in the LLBinocCalibrator.  For that reason, we extract the NSTextField entries
// here at the time of initialization.
- (void)extractTextFields;
{
    [self window];                                      // force window to load
    _editFields = [[NSMutableArray alloc] init];
    for (id item in self.window.contentView.subviews) {
        if ([[item className] isEqualTo:@"NSTextField"] && [(NSTextField *)item isEditable]) {
            [_editFields addObject:item];
        }
    }
}

- (instancetype)init;
{
    long eyeIndex;
    NSString *defaultsPath;
    NSDictionary *defaultsDict;
    NSString *keyStrings[kEyes] = {@"LLFixCalL", @"LLFixCalR"};
    
    if ((self = [super initWithWindowNibName:@"LLBinocCalibrator"]) != nil) {
        screenCenterDeg.x = [[NSUserDefaults standardUserDefaults] floatForKey:kLLViewOriginXDegKey];
        screenCenterDeg.y = [[NSUserDefaults standardUserDefaults] floatForKey:kLLViewOriginYDegKey];

        // Set default calibration values, then try to read stored values
        defaultsPath = [[NSBundle bundleForClass:[LLEyeCalibrator class]] pathForResource:@"LLBinocCalibrator"
                                                                                   ofType:@"plist"];
        defaultsDict = [NSDictionary dictionaryWithContentsOfFile:defaultsPath];
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultsDict];
        [self loadOffsets];
        for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
            calibrators[eyeIndex] = [[LLEyeCalibrator alloc] initWithKeyPrefix:keyStrings[eyeIndex]];
        }
        [self nextCalibrationPosition:0];
        [self extractTextFields];
    }
    return self;
}

- (instancetype)initWithKeyPrefix:(NSString *)prefix;
{
    long eyeIndex;
    NSString *defaultsPath, *extendedPrefix;
    NSDictionary *defaultsDict;
    NSString *extensionStrings[kEyes] = {@"L", @"R"};
    
    if ((self = [super initWithWindowNibName:@"LLBinocCalibrator"]) != nil) {
        
        // Set default calibration values, then try to read stored values
        defaultsPath = [[NSBundle bundleForClass:[LLEyeCalibrator class]] pathForResource:@"LLBinocCalibrator"
                                                                                   ofType:@"plist"];
        defaultsDict = [NSDictionary dictionaryWithContentsOfFile:defaultsPath];
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultsDict];
        
        [self loadOffsets];
        for (eyeIndex = kLeftEye; eyeIndex < kEyes; eyeIndex++) {
            extendedPrefix = [NSString stringWithFormat:@"%@%@", prefix, extensionStrings[eyeIndex]];
            calibrators[eyeIndex] = [[LLEyeCalibrator alloc] initWithKeyPrefix:extendedPrefix];
        }
        [self nextCalibrationPosition:0];
        [self extractTextFields];
    }
    return self;
}

// Load the offset arrays that hold the positions that should be used for calibration. The offsets contain the 
// fixation point coordinates in units and degrees.  This requires us to initialize two fixed coordinate systems.  
// For degrees, we place the origin at the center of the screen.  Later on individual trials, we translate our 
// degrees coordinate system to place the origin at the current fixation point.

- (void)loadOffsets;
{
    // Load the offset values. The fixation azimuth and elevation offsets are added in here
    float azimuthDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalAzimuthDegKey];
    float elevationDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalElevationDegKey];
    float halfCalOffsetDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey] / 2.0;
    _offsetIndex = 0;
    for (long index = 0; index < kLLEyeCalibratorOffsets; index++) {
        offsetDeg[index].x = ((index % 2) ? azimuthDeg + halfCalOffsetDeg : azimuthDeg - halfCalOffsetDeg);
        offsetDeg[index].y = ((index / 2) ? elevationDeg - halfCalOffsetDeg : elevationDeg + halfCalOffsetDeg);
    }    
}

// Choose a new offset to test
- (long)nextCalibrationPosition;
{
    long index;

    if (positionsDone < kLLEyeCalibratorOffsets) {
        index = self.offsetIndex;
        while (positionDone[index]) {
            index = (index + 1) % kLLEyeCalibratorOffsets;
            if (index == self.offsetIndex) {
                NSLog(@"LLBinocCalibrator: Failed to find uncalibrated position");
            }
        }
    }
    else {
        index = (rand() % kLLEyeCalibratorOffsets);
    }
    return [self nextCalibrationPosition:index];
}

// Set a selected offset to be the next test position
- (long)nextCalibrationPosition:(long)newIndex;
{
    long posIndex;
    double halfOffsetDeg;
    
    // If we have completed a block of positions, we need to update the calibration before moving on
    if (positionsDone >= kLLEyeCalibratorOffsets) {
        // See extractTextFields
        dispatch_sync(dispatch_get_main_queue(), ^{
            for (NSControl *item in self.editFields) {
                if ([item currentEditor] != 0) {        // currentEditor allowed only on main queue
                    [item abortEditing];                // abortEditing allowed only on main queue
                    break;
               }
            }
        });
       halfOffsetDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey] / 2.0;
        if (halfOffsetDeg > 0) {                                // avoid degenerate case
            [calibrators[kLeftEye] computeTransformFromOffsets];
            [calibrators[kRightEye] computeTransformFromOffsets];
        }
        for (posIndex = 0; posIndex < kLLEyeCalibratorOffsets; posIndex++) {
            positionDone[posIndex] = NO;
        }
        positionsDone = 0;
    }
    [calibrators[kLeftEye] setCalibrationPosition:newIndex];
    [calibrators[kRightEye] setCalibrationPosition:newIndex];
    _offsetIndex = newIndex;
    return self.offsetIndex;
}

// Return the total offset, including both the calibration offset and the fixation point offset.  If the
// calibration offset is zero (or we haven't yet assigned a calibration offset), this is just the fixation offset.
// If there is a fixation offset, then we return the value from offsetDeg[], which already includes the fix offset
// and the calibration offset. NB: The fixation offset is set from within the Eye Calibraiton dialog. It is not
// the azimuth and elevation of the fixation point used by the various plugins.  The design is that the eye
// calibration offset will affect all visual stimuli (and the eye calibration), including any fixation point

- (NSPoint)offsetDeg;
{
    NSPoint totalOffsetDeg, calOffsetDeg;

    if ([[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey] <= 0) {
        calOffsetDeg = NSMakePoint([[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalAzimuthDegKey],
                           [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalElevationDegKey]);
    }
    else {
        calOffsetDeg = offsetDeg[self.offsetIndex];
    }
    totalOffsetDeg.x = screenCenterDeg.x + calOffsetDeg.x;
    totalOffsetDeg.y = screenCenterDeg.x + calOffsetDeg.y;
    return totalOffsetDeg;
}

// Triggered when certain values in the dialog window change. We reload the calibration transforms and
// reset the positions that we are testing.

- (IBAction)parametersChanged:(id)sender;
{
    for (long index = 0; index < kLLEyeCalibratorOffsets; index++) {
        positionDone[index] = NO;
    }
    positionsDone = 0;
    [self loadOffsets];
    [calibrators[kLeftEye] parametersChanged:self];
    [calibrators[kRightEye] parametersChanged:self];
}

// set the size of the offset step that will be used for calibration
- (void)setCalibrationOffsetDeg:(float)newOffset;
{
    [[NSUserDefaults standardUserDefaults] setFloat:newOffset forKey:kLLFixCalOffsetDegKey];
    [self parametersChanged:self];
}

- (void)setFixAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
{
    [[NSUserDefaults standardUserDefaults] setFloat:newAzimuthDeg forKey:kLLFixCalAzimuthDegKey];
    [[NSUserDefaults standardUserDefaults] setFloat:newElevationDeg forKey:kLLFixCalElevationDegKey];
    [self parametersChanged:self];
}

- (void)settingsChanged:(NSNotification *)notification;
{
    [calibrators[kLeftEye] readDefaults];
    [calibrators[kRightEye] readDefaults];
}

- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint;
{
    return [calibrators[kLeftEye] unitPointFromDegPoint:degPoint];
}

- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint forEye:(long)eyeIndex;
{
    return [calibrators[eyeIndex] unitPointFromDegPoint:degPoint];
}

- (NSRect)unitRectFromDegRect:(NSRect)degRect;
{
    return [calibrators[kLeftEye] unitRectFromDegRect:degRect];
}

- (NSRect)unitRectFromDegRect:(NSRect)degRect forEye:(long)eyeIndex;
{
    return [calibrators[eyeIndex] unitRectFromDegRect:degRect];
}

- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow;
{
    return [calibrators[kLeftEye] unitRectFromEyeWindow:eyeWindow];
}

- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow forEye:(long)eyeIndex;
{
    return [calibrators[eyeIndex] unitRectFromEyeWindow:eyeWindow];
}

- (NSSize)unitSizeFromDegSize:(NSSize)sizeDeg;
{
    return [calibrators[kLeftEye] unitSizeFromDegSize:sizeDeg];
}

- (NSSize)unitSizeFromDegSize:(NSSize)sizeDeg forEye:(long)eyeIndex;
{
    return [calibrators[eyeIndex] unitSizeFromDegSize:sizeDeg];
}

- (void)updateCalibration:(NSPoint)pointDeg;
{
    [calibrators[kLeftEye] updateCalibration:pointDeg];
    if (!positionDone[self.offsetIndex]) {
        positionDone[self.offsetIndex] = YES;
        positionsDone++;
    }
}

- (void)updateCalibration:(NSPoint)pointDeg forEye:(long)eyeIndex;
{
    [calibrators[eyeIndex] updateCalibration:pointDeg];
    if (!positionDone[self.offsetIndex]) {
        positionDone[self.offsetIndex] = YES;
        positionsDone++;
    }
}

- (void)updateLeftCalibration:(NSPoint)pointLDeg rightCalibration:(NSPoint)pointRDeg;
{
    [calibrators[kLeftEye] updateCalibration:pointLDeg];
    [calibrators[kRightEye] updateCalibration:pointRDeg];
    if (!positionDone[self.offsetIndex]) {
        positionDone[self.offsetIndex] = YES;
        positionsDone++;
    }
}

@end
