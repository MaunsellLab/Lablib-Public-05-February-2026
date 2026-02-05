//
// LLMonitorController.m
// Lablib
//
// Copyright 2003-2026. All rights reserved.
//

#import <Lablib/LLMonitorController.h>
#import <Lablib/LLSystemUtil.h>

@implementation LLMonitorController

- (void)addMonitor:(id <LLMonitor>)monitor;
{
    if (monitor == nil) {                       // do nothing if the monitor isn't valid
        return;
    }
    if (self.monitors.count == 0) {
        [monitorMenu removeAllItems];
    }
    if ([monitorMenu indexOfItemWithTitle:[monitor IDString]] != -1) {
        [self removeMonitorWithID:[monitor IDString]];
    }
    [monitorMenu insertItemWithTitle:[monitor IDString] atIndex:self.monitors.count];
    [self.monitors addObject:monitor];
}

// Respond to a new monitor being selected from the pop-up menu

- (IBAction)changeMonitor:(id)sender {

    [self refresh:self];
}

- (IBAction)configureMonitor:(id)sender {

    if ([self.monitors[monitorMenu.indexOfSelectedItem] isConfigurable]) {
        [self.monitors[monitorMenu.indexOfSelectedItem] configure];
    }
}

- (IBAction)freeze:(id)sender {

    self.frozen = [sender intValue];
    [sender setTitle:(self.frozen) ? @"Unfreeze" : @"Freeze"];
}

- (void)dealloc {

    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (instancetype)init {
    
    if ((self =  [super initWithWindowNibName:@"LLMonitorController"]) != nil) {
        self.windowFrameAutosaveName = @"LLMonitorController";
        [self window];
        _monitors = [[NSMutableArray alloc] init];
        [[NSNotificationCenter defaultCenter] addObserver:self
                selector:@selector(monitorUpdated:) name:kLLMonitorUpdated object:nil];
        _frozen = NO;
    } 
    return self;
}
    
// Get new reports from the selected monitor

- (IBAction)refresh:(id)sender {

    NSAttributedString *textString;
    id <LLMonitor> monitor;
    NSString *datestr;
    
    if ((self.monitors.count > 0) && [self.monitors[monitorMenu.indexOfSelectedItem] isConfigurable]) {
        [configureButton setEnabled:YES];
    }
    else {
        [configureButton setEnabled:NO];
    }
    datestr = [LLSystemUtil formattedDateString:[NSDate date] format:@"'Updated 'MMM dd yyyy HH:mm:ss"];  
    headerField.stringValue = datestr;
    if (self.monitors.count == 0) {                                            // No monitors yet
        textString = [[NSAttributedString alloc] initWithString:@"\n\n(No monitors have been assigned)"];
    }
    else {
        monitor = self.monitors[monitorMenu.indexOfSelectedItem];
        textString = [monitor report];
    }
    [text.textStorage setAttributedString:textString]; 
}

- (void)monitorUpdated:(NSNotification *)notification;
{
    id<LLMonitor> monitor = notification.object;
    dispatch_async(dispatch_get_main_queue(), ^{
        if (!self.frozen && (monitor == self.monitors[self->monitorMenu.indexOfSelectedItem])) {
                [self refresh:self];
        }
    });
}

- (void)removeMonitorWithID:(NSString *)IDString;
{
    for (id <LLMonitor> monitor in self.monitors) {
        if ([[monitor IDString] isEqualToString:IDString]) {
            [monitorMenu removeItemWithTitle:IDString];
            [self.monitors removeObject:monitor];
            break;
        }
    }
}

- (BOOL) shouldCascadeWindows {

    return NO;
}

- (IBAction)showWindow:(id)sender {

    BOOL valid = self.monitors.count > 0;
    
    monitorMenu.enabled = valid;
    freezeButton.enabled = valid;
    refreshButton.enabled = valid;
    [self refresh:self];
    [super showWindow:sender];
}

@end
