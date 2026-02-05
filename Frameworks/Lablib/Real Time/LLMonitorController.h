//
// LLMonitorController.h
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLMonitor.h>

@interface LLMonitorController : NSWindowController {

@protected
    IBOutlet NSButton	 	*configureButton;
    IBOutlet NSButton	 	*freezeButton;
	IBOutlet NSPopUpButton	*monitorMenu;
    IBOutlet NSButton	 	*refreshButton;
    IBOutlet NSTextField	*headerField;
    IBOutlet NSTextView		*text;
}

@property BOOL frozen;
@property (strong) NSMutableArray *monitors;

- (void)addMonitor:(id <LLMonitor>)monitor;
- (IBAction)changeMonitor:(id)sender;
- (IBAction)configureMonitor:(id)sender;
- (IBAction)freeze:(id)sender;
- (IBAction)refresh:(id)sender;
- (void)removeMonitorWithID:(NSString *)IDString;

@end
