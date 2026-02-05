//
// LLDisplays.m
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLDisplays.h>
#import <Lablib/LLDisplayPhysical.h>
#import <Lablib/LLMathUtil.h>
#import <Lablib/LLSystemUtil.h>

NSString *LLPixelBitsKey = @"LL Pixel Bits";
NSString *LLWidthPixKey = @"LL Width Pix";
NSString *LLHeightPixKey = @"LL Height Pix";
NSString *LLFrameRateKey = @"LL Frame Rate Hz";

@implementation LLDisplays

+ (NSString *)displayNameUsingID:(CGDirectDisplayID)displayID;
{
    return @"Unknown Display Name";
}

+ (NSString *)displayNameUsingIndex:(long)displayIndex;
{
    CGDirectDisplayID IDs[kMaxDisplay];
    CGDisplayCount displayCount;
    
    CGGetActiveDisplayList(kMaxDisplay, IDs, &displayCount);
    return [LLDisplays displayNameUsingID:IDs[displayIndex]];
}

struct screenMode {
    size_t width;
    size_t height;
    size_t bitsPerPixel;
};

// CGDisplayModeCopyPixelEncoding was deprecated in 10.11,with not alternative listed for finding the pixel depth
// for displays.  I found the following methods to pull up a dictionary that contains display parameters.  This
// is currently undocumented by Apple.  JHRM 151125

- (size_t)bitsPerPixelForMode:(CGDisplayModeRef)mode;
{    
    return [self getValue:(CFDictionaryRef)*((int64_t *)mode + 2) forKey:kCGDisplayBitsPerPixel];
}

- (void)computeKdlConstants:(long)displayIndex {

    ColorPatches calibratedColor;
    
    calibratedColor = computeKdlColors(displayParam[displayIndex].CIEx, displayParam[displayIndex].CIEy);
    kdlConstants[displayIndex].rtc = (calibratedColor.equalEnergy.red - calibratedColor.cardinalYellow.red) /
                                        calibratedColor.equalEnergy.red;
    kdlConstants[displayIndex].gcb = (calibratedColor.equalEnergy.green - calibratedColor.cardinalGreen.green) /
                                        calibratedColor.equalEnergy.green;
    kdlConstants[displayIndex].gtc = (calibratedColor.equalEnergy.green - calibratedColor.cardinalYellow.green) /
                                        calibratedColor.equalEnergy.green;
    kdlConstants[displayIndex].bcb = (calibratedColor.equalEnergy.blue - calibratedColor.cardinalGreen.blue) /
                                        calibratedColor.equalEnergy.blue;
}

// Report the displayBounds as reported by Core Graphics.  The origin is taken as the upper left corner

- (NSRect)displayBounds:(long)displayIndex {

    CGRect rect;
    
    if (displayIndex >= self.numDisplays) {
        return NSMakeRect(0, 0, 0, 0);
    }
    rect = CGDisplayBounds(displayIDs[displayIndex]);
    return NSMakeRect(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

// CGDisplayBounds returns a CGRect in which the origin is taken to be the upper left corner,
// relative to the upperleft corner of the main screen.  We convert this into the position
// of the lower left corner, relative to the lower left corner of the main screen.

- (NSRect)displayBoundsLLOrigin:(long)displayIndex;
{
    CGRect rect;
    
    if (displayIndex >= self.numDisplays) {
        return NSMakeRect(0, 0, 0, 0);
    }
    rect = CGDisplayBounds(displayIDs[displayIndex]);
    rect.origin.y = [NSScreen mainScreen].frame.size.height - rect.origin.y - rect.size.height;
    return NSMakeRect(rect.origin.x, rect.origin.y, rect.size.width, rect.size.height);
}

- (CGDirectDisplayID)displayID:(long)displayIndex;
{
    return displayIDs[displayIndex];
}

// Update the display parameters

- (DisplayParam)displayParameters:(long)displayIndex;
{
    return displayParam[displayIndex];
}

- (NSSize)displaySizeDeg:(long)displayIndex {

    float pixelsPerDeg = [self pixelsPerDeg:displayIndex];

    return NSMakeSize(displayParam[displayIndex].widthPix / pixelsPerDeg,
                                                                displayParam[displayIndex].heightPix / pixelsPerDeg);
}

- (double)distanceMM:(long)displayIndex {

    return displayParam[displayIndex].distanceMM;
}

- (void)doSettingsPanel:(long)displayIndex {

    [displayPhysical doSettingsPanel:displayIndex];
    [self updatePhysicalParam:[displayPhysical displayParameters:displayIndex] displayIndex:displayIndex];
}

- (void)dumpCurrentDisplayMode:(CGDisplayCount)displayIndex;
{
    CGDisplayModeRef theRef;

    if (displayIndex < self.numDisplays) {
        theRef = CGDisplayCopyDisplayMode(displayIDs[displayIndex]);
        [self dumpDisplayModeValues:theRef];
        CFRelease(theRef);
    }
}

- (void)dumpDisplayModeValues:(CGDisplayModeRef)mode;
{
    NSString *hzString = (CGDisplayModeGetRefreshRate(mode) == 0) ?
                            @"" : [NSString stringWithFormat:@", %.1f Hz", CGDisplayModeGetRefreshRate(mode)];
    NSLog(@"Stimulus window: %ld x %ld, %ld bits/pixel%@", CGDisplayModeGetWidth(mode),
                            CGDisplayModeGetHeight(mode), [self bitsPerPixelForMode:mode], hzString);
}

- (float)frameRateHz:(long)displayIndex;
{
    return displayParam[displayIndex].frameRateHz;
}

- (long)getValue:(CFDictionaryRef)dictionary forKey:(CFStringRef)key {

    int value = -1;
    CFNumberRef num;

    if (CFGetTypeID(dictionary) == CFDictionaryGetTypeID()
                        && CFDictionaryGetValueIfPresent(dictionary, key, (const void**)&num)) {
        CFNumberGetValue(num, kCFNumberSInt32Type, (void*)&value);
    }
    return value;
}

- (double)heightMM:(long)displayIndex {

    return displayParam[displayIndex].heightMM;
}
    
- (long)heightPix:(long)displayIndex {

    return displayParam[displayIndex].heightPix;
}

- (void)hideCursor:(long)displayIndex {
    
    CGDisplayHideCursor(displayIDs[displayIndex]);
}

- (float)highestSpatialFreqCPD:(long)displayIndex;
{
    return (displayParam[displayIndex].widthPix / [self displaySizeDeg:displayIndex].width / 2.0);
}

- (instancetype)init;
{
    long index;
    
    if ((self = [super init]) != nil) {
        displayPhysical = [[LLDisplayPhysical alloc] init];
        CGGetActiveDisplayList(kMaxDisplay, displayIDs, &_numDisplays);
        for (index = 0; index < self.numDisplays; index++) {
            [self loadDisplayParameters:index];
        }
    }
    return self;
}

// Load the DisplayParam structure for a display, and precompute the values that will be needed
// for providing calibrated color values

- (void)loadDisplayParameters:(long)displayIndex;
{    
    CGDirectDisplayID displayID = displayIDs[displayIndex];
    CGDisplayModeRef displayMode;
    DisplayParam *pDP = &displayParam[displayIndex];
    
// Some display parameters are values that the controller determines, such
// as frame rate and pixel width.  These are read from the hardware.

    displayMode = CGDisplayCopyDisplayMode(displayID);
    pDP->widthPix = CGDisplayModeGetWidth(displayMode);
    pDP->heightPix = CGDisplayModeGetHeight(displayMode);
    pDP->frameRateHz = CGDisplayModeGetRefreshRate(displayMode);
    pDP->pixelBits = [self bitsPerPixelForMode:displayMode];
    CFRelease(displayMode);
    if (pDP->frameRateHz <= 0.0) {
        pDP->frameRateHz = 60.0;
        NSLog(@"Assuming display %ld frame rate is %f", displayIndex, pDP->frameRateHz);
    }
    else {
        NSLog(@"Display %ld frame rate is %f", displayIndex, pDP->frameRateHz);
    }
    [self updatePhysicalParam:[displayPhysical displayParameters:displayIndex] displayIndex:displayIndex];

    // Force the screen dimenions to the same aspect as the pixels (square pixels).  This is needed if there is
    // letter boxing or other distortions on the display.
    if (pDP->widthPix / pDP->heightPix > pDP->widthMM / pDP->heightMM) {
        pDP->heightMM = pDP->widthMM * ((float)pDP->heightPix / pDP->widthPix);
    }
    else if (pDP->widthPix / pDP->heightPix < pDP->widthMM / pDP->heightMM) {
        pDP->widthMM = pDP->heightMM * ((float)pDP->widthPix / pDP->heightPix);
    }
}

- (float)lowestSpatialFreqCPD:(long)displayIndex;
{
    return (1.0 / [self displaySizeDeg:displayIndex].width);
}

- (long)pixelBits:(long)displayIndex {

    return displayParam[displayIndex].pixelBits;
}

// Because the displayed aspect might be letterboxed, take the larger value as the pixelsPerDeg.  Obviously, we are
// treating the display as a tangent screen

- (float)pixelsPerDeg:(long)displayIndex;
{
    float widthDeg = atan2(displayParam[displayIndex].widthMM / 2.0, displayParam[displayIndex].distanceMM) *
                                kDegPerRadian * 2.0;
    float heightDeg = atan2(displayParam[displayIndex].heightMM / 2.0, displayParam[displayIndex].distanceMM) *
                                kDegPerRadian * 2.0;
    float hPixelsPerDeg = displayParam[displayIndex].widthPix / widthDeg;
    float vPixelsPerDeg = displayParam[displayIndex].heightPix / heightDeg;
    return MAX(hPixelsPerDeg, vPixelsPerDeg);
}

- (CGRect)quartzScreenFrame:(CGDisplayCount)displayIndex;
{
    if (displayIndex >= self.numDisplays) {
        return CGRectMake(0, 0, 0, 0);
    }
    return CGDisplayBounds(displayIDs[displayIndex]);
}

- (u_int32_t)openGLDisplayID:(CGDisplayCount)displayIndex {

    if (displayIndex >= self.numDisplays) {
        return 0;
    }
    return CGDisplayIDToOpenGLDisplayMask(displayIDs[displayIndex]);
}

// Return RGB for a kdlTheta and kdlPhi

- (RGBDouble)RGB:(long)displayIndex kdlTheta:(double)kdlTheta kdlPhi:(double)kdlPhi;
{
    double lum, cb, tc;
    RGBDouble rgb;

    lum = sin(kRadiansPerDeg * kdlTheta);
    cb = tc = cos(kRadiansPerDeg * kdlTheta);
    cb *= cos(kRadiansPerDeg * kdlPhi);
    tc *= sin(kRadiansPerDeg * kdlPhi);
    rgb.red = (lum + cb + kdlConstants[displayIndex].rtc * tc) / sqrt(2.0);
    rgb.green = (lum + cb * kdlConstants[displayIndex].gcb + tc * kdlConstants[displayIndex].gtc) / sqrt(2.0);
    rgb.blue = (lum + cb * kdlConstants[displayIndex].bcb + tc) / sqrt(2.0);
    return rgb;
}

-(RGBDouble)luminanceToRGB:(long)displayIndex {

    return [self RGB:displayIndex kdlTheta:90.0 kdlPhi:0.0];
}

- (CGRect)screenFrame:(long)displayIndex;
{
    if (displayIndex >= self.numDisplays) {
        return CGRectMake(0, 0, 0, 0);
    }
    NSScreen *screen = [NSScreen screens][displayIndex];
    return screen.frame;
}

- (BOOL)setDisplayMode:(long)displayIndex size:(CGSize)size bitDepth:(size_t)pixelBits frameRate:(CGRefreshRate)hz;
{                
    long index;
    CGDisplayModeRef mode = NULL;
    float bestDifference = FLT_MAX;
    CGError status;
    CGDirectDisplayID displayID;
    CGDisplayModeRef displayMode;
    DisplayParam dp, *pDP;

    if (displayIndex >= self.numDisplays) {
        return NO;
    }
    dp.widthPix = size.width;
    dp.heightPix = size.height;
    dp.frameRateHz = hz;
    dp.pixelBits = pixelBits;

    // find the best match for the requested mode

    pDP = &dp;
    displayID = displayIDs[displayIndex];

    // Get a copy of the current display mode

    displayMode = CGDisplayCopyDisplayMode(displayID);

    // Loop through all display modes to determine the closest match.
    // CGDisplayBestModeForParameters is deprecated on 10.6 so we will emulate its behavior
    // Try to find a mode with the requested depth and equal or greater dimensions first.
    // If no match is found, try to find a mode with greater depth and same or greater dimensions.
    // If still no match is found, just use the current mode.

    CFArrayRef allModes = CGDisplayCopyAllDisplayModes(displayID, NULL);
    for (index = 0; index < CFArrayGetCount(allModes); index++)    {
        mode = (CGDisplayModeRef)CFArrayGetValueAtIndex(allModes, index);
        if ([self bitsPerPixelForMode:mode] != pDP->pixelBits) {            // must match pixel depth
            continue;
        }
        if ((CGDisplayModeGetWidth(mode) == pDP->widthPix) && (CGDisplayModeGetHeight(mode) == pDP->heightPix)) {
            if (CGDisplayModeGetRefreshRate(mode) == pDP->frameRateHz) {
                CFRelease(displayMode);
                displayMode = mode;
                CFRetain(displayMode);
                break;
            }
            else {
                if (fabs(CGDisplayModeGetRefreshRate(mode) - pDP->frameRateHz) < bestDifference) {
                    bestDifference = fabs(CGDisplayModeGetRefreshRate(mode) - pDP->frameRateHz);
                    CFRelease(displayMode);
                    displayMode = mode;
                    CFRetain(displayMode);
                }
            }
        }
    }
    CFRelease(allModes);
    if (displayMode == NULL) {
        [LLSystemUtil runAlertPanelWithMessageText:@"LLDisplayPhysical" informativeText:
            [NSString stringWithFormat:@"Could not match requested display mode: %ld bpp (%ld x %ld).",
            pDP->pixelBits, pDP->widthPix, pDP->heightPix] terminateAfter:YES];
        status = FALSE;
    }
    else {
        status = CGDisplaySetDisplayMode(displayIDs[displayIndex], displayMode, NULL);
        CFRelease(displayMode);
        [self loadDisplayParameters:displayIndex];
    }
    return (status == CGDisplayNoErr);
}

- (void)showCursor:(long)displayIndex {
    
    CGDisplayShowCursor(displayIDs[displayIndex]);
}

// Show the dialog for changing display settings. 

- (void)showDisplayParametersPanel:(long)displayIndex {

    [self doSettingsPanel:displayIndex];
}

- (double)widthMM:(long)displayIndex {

    return displayParam[displayIndex].widthMM;
}

- (long)widthPix:(long)displayIndex;
{
    return displayParam[displayIndex].widthPix;
}

- (void)updatePhysicalParam:(DisplayPhysicalParam *)pDP displayIndex:(long)displayIndex {

    displayParam[displayIndex].CIEx = pDP->CIEx;
    displayParam[displayIndex].CIEy = pDP->CIEy;
    displayParam[displayIndex].distanceMM = pDP->distanceMM;
    displayParam[displayIndex].widthMM = pDP->widthMM;
    displayParam[displayIndex].heightMM = pDP->heightMM;    

    [self computeKdlConstants:displayIndex];        // update the kdl constants for the new entries
}

@end
