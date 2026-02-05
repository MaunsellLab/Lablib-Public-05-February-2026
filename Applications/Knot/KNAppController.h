//
// KNAppController.h
// Knot
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLGitController.h>
#import <Lablib/LLPluginController.h>
#import <Lablib/LLMatlabEngine.h>
#import "KNSummaryController.h"

@interface KNAppController : NSApplication <NSApplicationDelegate> {

	NSWindowController		*aboutPanel;					// About this application panel 
    LLDataDoc				*dataDoc;						// LLDataDoc for data events
	LLDataDeviceController	*dataDeviceController;
	LLBinocCalibrator		*eyeCalibration;
	BOOL					initialized;
    LLMatlabEngine          *matlabEngine;
	id                      mouseDataDevice;
	LLMonitorController		*monitorController;
	LLPluginController		*pluginController;
	LLVisualStimController	*stimController;
    KNSummaryController		*summaryController;
	LLSynthDataDevice		*synthDataDevice;
	
    IBOutlet NSButton       *leftRadioButton;
    IBOutlet NSTextField    *pluginDefaultDataText;
    IBOutlet NSMenuItem     *pluginPrefMenuItem;
    IBOutlet NSWindow       *preferencesDialog;
	IBOutlet NSMenuItem		*recordDontRecordMenuItem;		// Menu item for recording or not
	IBOutlet NSMenu			*taskMenu;
}

@property (retain) LLTaskPlugIn *currentTask;
@property (copy) NSString *currentDataKey;
@property (retain) LLGitController *gitController;
@property BOOL matlabLaunching;
@property (retain) IBOutlet NSMenu *settingsMenu;

- (void)activateCurrentTask;
- (void)configurePlugins;
- (void)deactivateCurrentTask;
- (void)doRFMap;
- (NSArray *)loadDataDevicePlugins;
- (void)postDataParamEvents;

- (IBAction)changeDataSource:(id)sender;
- (IBAction)doBehaviorMonitorController:(id)sender;
- (IBAction)doPhotodiode:(id)sender;
- (IBAction)doPhotodiodePosition:(id)sender;
- (IBAction)doPhotodiodeTest:(id)sender;
- (IBAction)doPluginController:(id)sender;
- (IBAction)doPluginDefaultData:(id)sender;
- (IBAction)doTaskMenu:(id)sender;
- (IBAction)moveWindowsToMenuScreen:(id)sender;
- (IBAction)recordDontRecord:(id)sender;
- (IBAction)showDisplayCalibratorPanel:(id)sender;
- (IBAction)showEyeCalibratorPanel:(id)sender;
- (IBAction)showMatlabWindow:(id)sender;
- (IBAction)showReportPanel:(id)sender;
- (IBAction)showRewardPumpWindow:(id)sender;
- (IBAction)showSocketsWindow:(id)sender;

@end
