//
//  LLDisplayPhysical.h
//  Lablib
//
//  Created by John Maunsell on Tue Jul 15 2003.
//  Copyright 2003-2023. All rights reserved.
//

@import AppKit;
#import <Lablib/LLDisplayUtilities.h>

#define kMaxDisplay             16
#define kLLScreenDomainName     @"org.lablib.knot.screen"
#define kLLViewOriginXDegKey    @"LLViewOriginXDeg"
#define kLLViewOriginYDegKey    @"LLViewOriginYDeg"

typedef struct {
    double frameRateHz;                    // the following entries are read from the device
    long pixelBits;    
    long widthPix;
    long heightPix;
    RGBDouble CIEx;                        // the following entries are read from system-wide settings
    RGBDouble CIEy;
    double distanceMM;
    double widthMM;
    double heightMM;
} DisplayPhysicalParam;

@interface LLDisplayPhysical : NSWindowController {
    
    DisplayPhysicalParam        currentParam;
    DisplayPhysicalParam        displayParam[kMaxDisplay];
    BOOL                        initialized[kMaxDisplay];
    BOOL                        permissionChecked;
    
    IBOutlet NSTextField        *blueXField;
    IBOutlet NSTextField        *blueYField;
    IBOutlet NSColorWell        *cardinalGreenPatch;
    IBOutlet NSColorWell        *cardinalYellowPatch;
    IBOutlet NSTextField        *distanceField;
    IBOutlet NSColorWell        *equalEnergyPatch;
    IBOutlet NSTextField        *greenXField;
    IBOutlet NSTextField        *greenYField;
    IBOutlet NSTextField        *heightInchField;
    IBOutlet NSTextField        *redXField;
    IBOutlet NSTextField        *redYField;
    IBOutlet NSTextField        *screenCenterXField;
    IBOutlet NSTextField        *screenCenterYField;
    IBOutlet NSTextField        *widthInchField;
}

@property NSPoint screenCenterDeg;
@property NSPoint screenCenterInch;

- (DisplayPhysicalParam *)displayParameters:(long)displayIndex NS_RETURNS_INNER_POINTER;
- (void)doSettingsPanel:(long)displayIndex;
- (RGBDouble)maxColor:(RGBDouble)inColor;
- (BOOL)readDomain:(NSString *)domainName key:(NSString *)keyName doublePtr:(double *)pValue;
- (BOOL)readParameters:(long)displayIndex;
- (void)showColors;
- (void)writeDomain:(NSString *)domainName key:(NSString *)keyName doublePtr:(double *)pValue;
- (void)writeParameters:(long)index;

- (IBAction)changeCenterX:(id)sender;
- (IBAction)changeCenterY:(id)sender;
- (IBAction)changeDistance:(id)sender;
- (IBAction)changeHeightInch:(id)sender;
- (IBAction)changeWidthInch:(id)sender;
- (IBAction)changeRedX:(id)sender;
- (IBAction)changeRedY:(id)sender;
- (IBAction)changeGreenX:(id)sender;
- (IBAction)changeGreenY:(id)sender;
- (IBAction)changeBlueX:(id)sender;
- (IBAction)changeBlueY:(id)sender;
- (IBAction)ok:(id)sender;


@end

