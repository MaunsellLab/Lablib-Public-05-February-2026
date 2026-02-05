//
//  LLDisplays.h
//
//  Created by John Maunsell on Thu Feb 13 2003.
//  Copyright 2003-2023. All rights reserved.
//

#import <Lablib/LLDisplayPhysical.h>
#import <Lablib/LLDisplayUtilities.h>

typedef struct {
    float rtc;
    float gcb;
    float gtc;
    float bcb;
} kdlTransform;

typedef struct {
    double      frameRateHz;        // the following entries are read from the device
    long        pixelBits;    
    long        widthPix;
    long        heightPix;
    RGBDouble   CIEx;                // the following entries are read from system-wide settings
    RGBDouble   CIEy;
    double      distanceMM;
    double      widthMM;
    double      heightMM;
} DisplayParam;

typedef struct {
    long    widthPix;
    long    heightPix;
    long    pixelBits;
    float   frameRateHz;
} DisplayModeParam;

@interface LLDisplays : NSObject { 
 
@protected
    LLDisplayPhysical       *displayPhysical;
    DisplayParam            displayParam[kMaxDisplay];
    CGDirectDisplayID       displayIDs[kMaxDisplay];
    kdlTransform            kdlConstants[kMaxDisplay];
}

@property (readonly) CGDisplayCount numDisplays;

+ (NSString *)displayNameUsingID:(CGDirectDisplayID)displayID;
+ (NSString *)displayNameUsingIndex:(long)displayIndex;

- (size_t)bitsPerPixelForMode:(CGDisplayModeRef)mode;
- (NSRect)displayBounds:(long)mainDisplayIndex;
- (NSRect)displayBoundsLLOrigin:(long)displayIndex;
- (CGDirectDisplayID)displayID:(long)displayIndex;
- (DisplayParam)displayParameters:(long)displayIndex;
- (NSSize)displaySizeDeg:(long)displayIndex;
- (double)distanceMM:(long)displayIndex;
- (void)doSettingsPanel:(long)displayIndex;
- (void)dumpCurrentDisplayMode:(CGDisplayCount)displayIndex;
//- (void)dumpDisplayModes:(CGDisplayCount)displayIndex;
- (float)frameRateHz:(long)displayIndex;
- (void)hideCursor:(long)displayIndex;
- (u_int32_t)openGLDisplayID:(CGDisplayCount)displayIndex;
- (long)getValue:(CFDictionaryRef)values forKey:(CFStringRef)key;
- (double)heightMM:(long)displayIndex;
- (long)heightPix:(long)displayIndex;
- (float)highestSpatialFreqCPD:(long)displayIndex;
- (void)loadDisplayParameters:(long)displayIndex;
- (float)lowestSpatialFreqCPD:(long)displayIndex;
- (RGBDouble)luminanceToRGB:(long)displayIndex;
- (long)pixelBits:(long)displayIndex;
- (float)pixelsPerDeg:(long)displayIndex;
- (CGRect)quartzScreenFrame:(CGDisplayCount)displayIndex;
- (RGBDouble)RGB:(long)displayIndex kdlTheta:(double)kdlTheta kdlPhi:(double)kdlPhi;
- (CGRect)screenFrame:(long)displayIndex;
- (BOOL)setDisplayMode:(long)displayIndex size:(CGSize)size bitDepth:(size_t)pixelDepthBits 
                frameRate:(CGRefreshRate)hz;
- (void)showCursor:(long)displayIndex;
- (void)showDisplayParametersPanel:(long)index;
- (long)widthPix:(long)displayIndex;
- (double)widthMM:(long)displayIndex;
- (void)updatePhysicalParam:(DisplayPhysicalParam *)pDP displayIndex:(long)displayIndex;

@end

