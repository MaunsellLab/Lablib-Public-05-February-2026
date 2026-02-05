//
//  SpatialRFMap.h
//  SpatialRFMap
//
//  Created by John Maunsell on 12/23/04.
//  Copyright 2004. All rights reserved.
//

#import "SRFM.h"
#import "SRFMStateSystem.h"
#import "SRFMEyeXYController.h"
#import "SRFMSpikeController.h"
#import "SRFMSummaryController.h"
#import "SRFMXTController.h"
#import "SRFMDigitalOut.h"

@interface SpatialRFMap : LLTaskPlugIn {

	BOOL					collectorActive;
	BOOL					collectorShouldTerminate;
	LLControlPanel			*controlPanel;
	NSMenuItem				*settingsMenuItem;
	NSMenuItem				*actionsMenuItem;  
	SRFMEyeXYController		*eyeXYController;				// Eye position display
    SRFMSummaryController 	*summaryController;
    SRFMXTController 		*xtController;
	SRFMSpikeController		*spikeWindowController;
    NSArray                 *topLevelObjects;
    
    IBOutlet NSMenu			*settingsMenu;
    IBOutlet NSMenu			*actionsMenu;
	IBOutlet NSMenuItem		*runStopMenuItem;
}

- (IBAction)doJuice:(id)sender;
- (void)doJuiceOff;
- (IBAction)doReset:(id)sender;
- (IBAction)doRunStop:(id)sender;
- (IBAction)doFixSettings:(id)sender;
- (IBAction)doGaborSettings:(id)sender;
- (IBAction)doDotsSettings:(id)sender;
- (void)requestReset;
- (SRFMStimuli *)stimuliSRFM;

@end
