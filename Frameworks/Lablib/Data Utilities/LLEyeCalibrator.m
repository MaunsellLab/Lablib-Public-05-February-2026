//
// LLEyeCalibrator.m
// Lablib
//
// Copyright 2006-2026. All rights reserved.
//

#import <Lablib/LLEyeCalibrator.h>
#import <Lablib/LLSettingsController.h>
#import <Lablib/LLSVDSolver.h>

#define kCircleRadiusDeg        0.15
#define kCrossArmDeg            0.25
#define kDefaultScaleFactor     0.001
#define kLineWidthDeg           0.02

#define kDefaultCorrectFactor   0.025
#define kDefaultOffsetDeg       1.0
#define kDefaultM11             0.001
#define kDefaultM12             0.0
#define kDefaultM21             0.0
#define kDefaultM22             0.001
#define kDefaultTX              0.0
#define kDefaultTY              0.0

@interface LLEyeCalibrator()
{
    NSPoint     offsetDeg[kLLEyeCalibratorOffsets];
    NSPoint     offsetUnits[kLLEyeCalibratorOffsets];
    BOOL        positionDone[kLLEyeCalibratorOffsets];
}

@property float calibrationOffsetDeg;
@property (readonly) NSPoint calibrationOffsetPointDeg;
@property NSAffineTransformStruct currentCalibration;                // calibration with offset
@property (strong) NSAffineTransform *degToUnits;
@property (strong, nonatomic) NSString *keyPrefix;
@property (readonly) NSPoint offsetDeg;
@property (readonly) long offsetIndex;
@property long positionsDone;
@property (readonly) NSAffineTransformStruct readCalibration;
@property (strong) LLSVDSolver *SVDSolver;
@property (strong) NSAffineTransform *unitsToDeg;

@end

@implementation LLEyeCalibrator

// Draw bars to show the current calibration.  We construct a parallogram that reflect
// the X and Y scaling of where the actually fixation points are (when plotted in  
// isotropic degree space).

+ (NSBezierPath *)bezierPathForCalibration:(LLEyeCalibrationData)cal;
{
    long index;
    float factor, xSum, ySum;
    NSPoint xVector, yVector, actualDeg;
    NSSize xVectorSize, yVectorSize;
    NSPoint c, a;
    NSAffineTransform *unitsToDeg, *degToUnits;
    NSBezierPath *calBezierPath;
    
    if (cal.offsetSizeDeg == 0) {
        return nil;
    }
    unitsToDeg = [[NSAffineTransform alloc] init];
    degToUnits = [[NSAffineTransform alloc] init];
    
    [LLEyeCalibrator makeMatrixInvertible:&cal.calibration];

    unitsToDeg.transformStruct = cal.calibration;
    degToUnits.transformStruct = cal.calibration;
    [degToUnits invert];
    calBezierPath = [NSBezierPath bezierPath];
    
// Mark the offsets that are being used for calibration with circles

    c = cal.currentOffsetDeg;
    [calBezierPath setLineWidth:kLineWidthDeg];                            // line width in degrees
    for (index = 0; index < kLLEyeCalibratorOffsets; index++) {
        [calBezierPath moveToPoint:NSMakePoint(cal.targetDeg[index].x - c.x + kCircleRadiusDeg, cal.targetDeg[index].y - c.y)];    
        [calBezierPath appendBezierPathWithArcWithCenter:NSMakePoint(cal.targetDeg[index].x - c.x, cal.targetDeg[index].y - c.y)
                                                  radius:kCircleRadiusDeg startAngle:0.0 endAngle:360.0];
    }

// Mark the sites that the eye actually hits with small crosses

    for (index = 0; index < kLLEyeCalibratorOffsets; index++) {
        actualDeg = [unitsToDeg transformPoint:cal.actualUnits[index]];
        [calBezierPath moveToPoint:NSMakePoint(actualDeg.x - kCrossArmDeg, actualDeg.y)];    
        [calBezierPath lineToPoint:NSMakePoint(actualDeg.x + kCrossArmDeg, actualDeg.y)];    
        [calBezierPath moveToPoint:NSMakePoint(actualDeg.x, actualDeg.y - kCrossArmDeg)];    
        [calBezierPath lineToPoint:NSMakePoint(actualDeg.x, actualDeg.y + kCrossArmDeg)];
    }

// Make a parallogram to show the distortion in the affine transform.  We make the area equal
// to the area bounded by the offset target locations.

// Note, this is currently a rough approximation.  The correct parallelogram area is bh,
// where b is the base and h is the height normal to the base

    xVectorSize = [degToUnits transformSize:NSMakeSize(1.0, 0.0)];
    yVectorSize = [degToUnits transformSize:NSMakeSize(0.0, 1.0)];
    xVector.x = xVectorSize.width;
    xVector.y = xVectorSize.height;
    yVector.x = yVectorSize.width;
    yVector.y = yVectorSize.height;

    factor = (cal.offsetSizeDeg * cal.offsetSizeDeg) / 
                (sqrt(xVector.x * xVector.x + xVector.y * xVector.y) *
                sqrt(yVector.x * yVector.x + yVector.y * yVector.y));
    factor = sqrt(factor) / 2;                    // convert areal to linear and get half side
    xVector.x *= factor;
    xVector.y *= factor;
    yVector.x *= factor;
    yVector.y *= factor;
    
    for (index = xSum = ySum = 0; index < kLLEyeCalibratorOffsets; index++) {
        xSum += cal.actualUnits[index].x;
        ySum += cal.actualUnits[index].y;
    }
    a = [unitsToDeg transformPoint:NSMakePoint(xSum / kLLEyeCalibratorOffsets, ySum / kLLEyeCalibratorOffsets)];
    [calBezierPath moveToPoint:
                NSMakePoint(a.x - xVector.x - yVector.x, a.y - xVector.y - yVector.y)];
    [calBezierPath lineToPoint:
                NSMakePoint(a.x - xVector.x + yVector.x, a.y - xVector.y + yVector.y)];
    [calBezierPath lineToPoint:
                NSMakePoint(a.x + xVector.x + yVector.x, a.y + xVector.y + yVector.y)];
    [calBezierPath lineToPoint:
                NSMakePoint(a.x + xVector.x - yVector.x, a.y + xVector.y - yVector.y)];
    [calBezierPath lineToPoint:
                NSMakePoint(a.x - xVector.x - yVector.x, a.y - xVector.y - yVector.y)];
    return calBezierPath;
}

+ (void)makeMatrixInvertible:(NSAffineTransformStruct *)pCal;
{
    if (pCal->m11 * pCal->m22 - pCal->m12 * pCal->m21 == 0) { // if not invertible, apply an incremental change
        NSLog(@"LLEyeCalibrator +makeMatrixInvertible: attempting to invert non-invertable transform");
        NSLog(@"M11: %f, M22 %f, M12: %f, M21: %f", pCal->m11, pCal->m22, pCal->m12, pCal->m21);
        double epsilon = 1e-6;
        if (pCal->m11 != 0) {
            pCal->m22 += epsilon;               // add epsilon to d
        }
        else if (pCal->m22 != 0) {
            pCal->m11 += epsilon;               // add epsilon to a
        }
        else {                                  // if both a and d are zero, perturb b or c
            if (pCal->m12 != 0) {
                pCal->m21 += epsilon;
            } else {
                pCal->m12 += epsilon;
            }
        }
    }
//    else {
//        NSLog(@"LLEyeCalibrator +makeMatrixInvertible: transform is invertible M11: %f, M22 %f, M12: %f, M21: %f",
//              pCal->m11, pCal->m22, pCal->m12, pCal->m21);
//    }
}

- (NSAffineTransformStruct)calibration;
{
    return self.currentCalibration;
}

- (LLEyeCalibrationData *)calibrationData;
{
    static LLEyeCalibrationData data;

    data.offsetSizeDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey];
    data.currentOffsetDeg = [self calibrationOffsetPointDeg];
    for (long index = 0; index < kLLEyeCalibratorOffsets; index++) {
        data.actualUnits[index] = offsetUnits[index];
        data.targetDeg[index] = offsetDeg[index];
    }
    data.calibration = self.currentCalibration;
    return &data;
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

- (IBAction)changeToDefaults:(id)sender;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setFloat:kDefaultM11 forKey:[self keyFor:@"M11"]];
    [defaults setFloat:kDefaultM12 forKey:[self keyFor:@"M12"]];
    [defaults setFloat:kDefaultM21 forKey:[self keyFor:@"M21"]];
    [defaults setFloat:kDefaultM22 forKey:[self keyFor:@"M22"]];
    [defaults setFloat:kDefaultTX forKey:[self keyFor:@"TX"]];
    [defaults setFloat:kDefaultTY forKey:[self keyFor:@"TY"]];
    [self readDefaults];                            // Load transforms and compute parameters 
}

/*
Find the best fitting affine transform.  
Calibration is done by offseting the fixation point to the corners of square on different trials.  These corners 
(in units of degrees of azimuth and elevation) define a 2x4 matrix of values (4 pairs of x,y), Y.  The running average 
of eye positions values (in A/D units) associated with each of these offsets defines another 2x4 matrix, X. We want an 
affine transform, A, (2x2 matrix (without translation)) that minimizes the squared error between transformed X and Y (Y = AX).  
The transform that minimizes this error is given by A = YX+ where X+ is the pseudoinverse of X, 
A = YX+= Y Xt (X Xt)^-1, where Xt is X transposed. 
*/
// Getting crashes while setting floats.  Trying the main thread (although defaults should be thread safe).
- (void)computeTransformFromOffsets;
{
    _currentCalibration = [self.SVDSolver solveCalibration:kLLEyeCalibratorOffsets degPoints:offsetDeg unitPoints:offsetUnits];
    dispatch_sync(dispatch_get_main_queue(), ^{
        NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
        [defaults setFloat:self.currentCalibration.m11 forKey:[self keyFor:@"M11"]];
        [defaults setFloat:self.currentCalibration.m12 forKey:[self keyFor:@"M12"]];
        [defaults setFloat:self.currentCalibration.m21 forKey:[self keyFor:@"M21"]];
        [defaults setFloat:self.currentCalibration.m22 forKey:[self keyFor:@"M22"]];
        [defaults setFloat:self.currentCalibration.tX forKey:[self keyFor:@"TX"]];
        [defaults setFloat:self.currentCalibration.tY forKey:[self keyFor:@"TY"]];
        [self loadTransforms];
    });
}

- (void)dealloc {

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (NSPoint)degPointFromUnitPoint:(NSPoint)unitPoint {
   
   return [self.unitsToDeg transformPoint:unitPoint];
}

- (NSString *)description;
{
    return [NSString stringWithFormat:@"%@: m11 %.6f  m12 %.6f  %m21 %.6f  %m22 %.6f  tX %.2f  tY %.2f",
            [self class],
            self.currentCalibration.m11, self.currentCalibration.m12, self.currentCalibration.m21,
            self.currentCalibration.m22, self.currentCalibration.tX, self.currentCalibration.tY];
}

- (id)init;
{
    return [self initWithKeyPrefix:@"LLFixCal"];
}

- (instancetype)initWithKeyPrefix:(NSString *)theKey;
{
    NSString *defaultsPath;
    NSDictionary *defaultsDict;

    if ((self = [super initWithWindowNibName:@"LLEyeCalibrator"]) != nil) {
        _keyPrefix = theKey;
        self.windowFrameAutosaveName = @"LLEyeCalibrator";
        _unitsToDeg = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
        _degToUnits = [[NSAffineTransform alloc] initWithTransform:[NSAffineTransform transform]];
        _SVDSolver = [[LLSVDSolver alloc] init];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(settingsChanged:)
                                                     name:kLLSettingsChangedKey object:nil];

        // Set default calibration values, then try to read stored values

        defaultsPath = [[NSBundle bundleForClass:[LLEyeCalibrator class]] pathForResource:@"LLEyeCalibrator" ofType:@"plist"];
        defaultsDict = [NSDictionary dictionaryWithContentsOfFile:defaultsPath];
        [[NSUserDefaults standardUserDefaults] registerDefaults:defaultsDict];
        [self readDefaults];
    }
    return self;
}

- (NSString *)keyFor:(NSString *)keyType;
{
    return [NSString stringWithFormat:@"%@%@", self.keyPrefix, keyType];
}

// Load the offset arrays that hold the positions that should be used for calibration. The offsets contain the 
// fixation point coordinates in units and degrees.  This requires us to initialize two fixed coordinate systems.  
// For degrees, we place the origin at the center of the screen.  Later on individual trials, we translate our 
// degrees coordinate system to place the origin at the current fixation point.

- (void)loadOffsets;
{
    long index;
    float halfCalOffsetDeg;                // half of the offset used for calibration, in degrees
    float azimuthDeg, elevationDeg;
    
    // Load the offset values.  The fixation azimuth and elevation offsets are added in here 
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    azimuthDeg = [defaults floatForKey:kLLFixCalAzimuthDegKey];
    elevationDeg = [defaults floatForKey:kLLFixCalElevationDegKey];
    halfCalOffsetDeg = [defaults floatForKey:kLLFixCalOffsetDegKey] / 2.0;
    for (index = 0; index < kLLEyeCalibratorOffsets; index++) {
        offsetDeg[index].x = ((index % 2) ? azimuthDeg + halfCalOffsetDeg : azimuthDeg - halfCalOffsetDeg);
        offsetDeg[index].y = ((index / 2) ? elevationDeg - halfCalOffsetDeg : elevationDeg + halfCalOffsetDeg);
        offsetUnits[index] = [self unitPointFromDegPoint:offsetDeg[index]];
    }    
}

// Load the tranforms with the currentCalibration values

- (void)loadTransforms;
{
    [LLEyeCalibrator makeMatrixInvertible:&_currentCalibration];
    self.unitsToDeg.transformStruct = self.currentCalibration;
    self.degToUnits.transformStruct = self.currentCalibration;
    [self.degToUnits invert];
}

- (long)nextCalibrationPosition;
{
    double halfOffsetDeg;
    long index;
    
// If we have completed a block of positions, we need to update the calibration before moving on

    if (self.positionsDone >= kLLEyeCalibratorOffsets) {
        halfOffsetDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey] / 2.0;
        if (halfOffsetDeg > 0) {                                // avoid degenerate case
            [self computeTransformFromOffsets];
        }
        for (index = 0; index < kLLEyeCalibratorOffsets; index++) {
            positionDone[index] = NO;
        }
        _positionsDone = 0;
    }

// Choose a new offset to test
        
    _offsetIndex = (rand() % kLLEyeCalibratorOffsets);
    while (positionDone[self.offsetIndex]) {
        _offsetIndex = (self.offsetIndex + 1) % kLLEyeCalibratorOffsets;
    }
    _currentCalibration = [self readCalibration];                           // get calibration from user defaults
    _currentCalibration.tX -= offsetDeg[self.offsetIndex].x;                // apply offset
    _currentCalibration.tY -= offsetDeg[self.offsetIndex].y;
    [self loadTransforms];                                                  // load the transforms
    return self.offsetIndex;
}

// Return the total offset, including both the calibration offset and the azimuth/elevation offset.  If the
// calibration offset is zero (or we haven't yet assigned a calibration offset), this is just the fix offset.
// If there is a fixation offset, then we return the value from offsetDeg[], which already includes the fix offset
// and the calibration offset.

- (NSPoint)offsetDeg;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    if ((self.offsetIndex < 0) || ([defaults floatForKey:kLLFixCalOffsetDegKey] <= 0)) {
        return NSMakePoint([defaults floatForKey:kLLFixCalAzimuthDegKey],
                    [defaults floatForKey:kLLFixCalElevationDegKey]);
    }
    else {
        return NSMakePoint(offsetDeg[self.offsetIndex].x, offsetDeg[self.offsetIndex].y);
    }
}

// The values in the dialog window have changed.  We reload the calibration transforms, and
// reset the positions that we are testing.

- (IBAction)parametersChanged:(id)sender;
{
    _currentCalibration = [self readCalibration];
    [self loadTransforms];
    for (long index = 0; index < kLLEyeCalibratorOffsets; index++) {
        positionDone[index] = NO;
    }
    _positionsDone = 0;

    // Load the offset values.  The fixation azimuth and elevation offsets are added in here
    [self loadOffsets];
}

// Read the calibration from user defaults

- (NSAffineTransformStruct)readCalibration;
{
    NSAffineTransformStruct calibration;
    
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    calibration.m11 = [defaults floatForKey:[self keyFor:@"M11"]];
    calibration.m12 = [defaults floatForKey:[self keyFor:@"M12"]];
    calibration.m21 = [defaults floatForKey:[self keyFor:@"M21"]];
    calibration.m22 = [defaults floatForKey:[self keyFor:@"M22"]];
    calibration.tX = [defaults floatForKey:[self keyFor:@"TX"]];
    calibration.tY = [defaults floatForKey:[self keyFor:@"TY"]];
    return calibration;
}

- (void)readDefaults;
{
    _offsetIndex = -1;
    _currentCalibration = [self readCalibration];
    if (self.currentCalibration.m11 == 0) {
        _currentCalibration.m11 = kDefaultScaleFactor;
    }
    if (self.currentCalibration.m22 == 0) {
        _currentCalibration.m22 = kDefaultScaleFactor;
    }
    // We have to first load the transforms without the fixation window offset, so that we can use that transform
    // to compute the fixation window offset. Once the offset is calculated, we load the full transform.
    [self loadTransforms];
    [self loadOffsets];
}

// set the size of the offset step that will be used for calibration
 
- (void)setCalibrationOffsetDeg:(float)newOffset;
{
    [[NSUserDefaults standardUserDefaults] setFloat:newOffset forKey:kLLFixCalOffsetDegKey];
    [self parametersChanged:self];
}

// When we use two calibrators, only one of them will select the next offset to use (via nextCalibrationPosition).
// The second calibrator is kept in synch by passing the newly selected offset to it using this function.
- (void)setCalibrationPosition:(long)newOffsetIndex;
{
    long index;
    double halfOffsetDeg;
    
// If we have completed a block of positions, we need to update the calibration before moving on
    
    if (self.positionsDone >= kLLEyeCalibratorOffsets) {
        halfOffsetDeg = [[NSUserDefaults standardUserDefaults] floatForKey:kLLFixCalOffsetDegKey] / 2.0;
        if (halfOffsetDeg > 0) {                                // avoid degenerate case
            [self computeTransformFromOffsets];
        }
        for (index = 0; index < kLLEyeCalibratorOffsets; index++) {
            positionDone[index] = NO;
        }
        _positionsDone = 0;
    }
    _offsetIndex = newOffsetIndex;
    _currentCalibration = [self readCalibration];
    _currentCalibration.tX -= offsetDeg[self.offsetIndex].x;
    _currentCalibration.tY -= offsetDeg[self.offsetIndex].y;
    [self loadTransforms];
}

- (void)setFixAzimuthDeg:(float)newAzimuthDeg elevationDeg:(float)newElevationDeg;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    [defaults setFloat:newAzimuthDeg forKey:kLLFixCalAzimuthDegKey];
    [defaults setFloat:newElevationDeg forKey:kLLFixCalElevationDegKey];
    [self parametersChanged:self];
}

- (void)setKeyPrefix:(NSString *)newKey;
{
    _keyPrefix = newKey;
    [self readDefaults];
}

// This function gets called at initialization and when the settings folder is changed.
// Neither of these should happen when the task is running.

- (void)settingsChanged:(NSNotification *)notification;
{
    [self readDefaults];
}

- (NSPoint)unitPointFromDegPoint:(NSPoint)degPoint {

    return [self.degToUnits transformPoint:degPoint];
}

- (NSRect)unitRectFromDegRect:(NSRect)degRect;
{
    NSRect unitRect;

    unitRect.origin = [self.degToUnits transformPoint:degRect.origin];
    unitRect.size = [self.degToUnits transformSize:degRect.size];
    if (unitRect.size.width < 0) {
        unitRect.size.width = -unitRect.size.width;
        unitRect.origin.x -= unitRect.size.width;
    }
    if (unitRect.size.height < 0) {
        unitRect.size.height = -unitRect.size.height;
        unitRect.origin.y -= unitRect.size.height;
    }
    return unitRect;
}

- (NSRect)unitRectFromEyeWindow:(LLEyeWindow *)eyeWindow;
{
    NSRect unitRect, degRect;

    degRect = [eyeWindow rectDeg];
    unitRect.origin = [self.degToUnits transformPoint:degRect.origin];
    unitRect.size = [self.degToUnits transformSize:degRect.size];
    if (unitRect.size.width < 0) {
        unitRect.size.width = -unitRect.size.width;
        unitRect.origin.x -= unitRect.size.width;
    }
    if (unitRect.size.height < 0) {
        unitRect.size.height = -unitRect.size.height;
        unitRect.origin.y -= unitRect.size.height;
    }    
    return unitRect;
}

- (NSSize)unitSizeFromDegSize:(NSSize)sizeDeg;
{
    NSSize unitSize = [self.degToUnits transformSize:sizeDeg];
    
    unitSize.width = fabs(unitSize.width);
    unitSize.height = fabs(unitSize.height);
    return unitSize;
}

- (void)updateCalibration:(NSPoint)pointDeg;
{
    NSUserDefaults *defaults = [NSUserDefaults standardUserDefaults];
    NSPoint unitPoint = [self.degToUnits transformPoint:pointDeg];
    offsetUnits[self.offsetIndex].x = offsetUnits[self.offsetIndex].x + (unitPoint.x - offsetUnits[self.offsetIndex].x) *
                [defaults floatForKey:kLLFixCorrectFactorKey];
    offsetUnits[self.offsetIndex].y = offsetUnits[self.offsetIndex].y + (unitPoint.y - offsetUnits[self.offsetIndex].y) *
                [defaults floatForKey:kLLFixCorrectFactorKey];
    positionDone[self.offsetIndex] = YES;
    _positionsDone++;
}

@end
