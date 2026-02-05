//
// MTODiagnosticsController.m
//
// Window with diagnosis stimLists for MTNC
//
// Copyright 2012-2026. All rights reserved.
//

#define NoGlobals

#import "MTODiagnosticsController.h"
#import "MTO.h"
#import "MTOUtilities.h"

#define kMTODiagnosticWindowVisibleKey      @"MTODiagnosticWindowVisible"
#define kMTODiagnosticsAutosaveKey          @"MTODiagnosticsAutosave"
#define kMTODiagnoisticsWindowVisibleKey    @"MTODiagnoisticsWindowVisible"

typedef NS_ENUM (long, TableID) {kC1C1Table = 0, kD0C1Table, kD1C1Table, kC0C0Table};

@interface MTODiagnosticsController()

@property (retain) IBOutlet NSTableView *C0C0Table;
@property (retain) IBOutlet NSTableView *D0C1Table;
@property (retain) IBOutlet NSTableView *D1C1Table;
@property (retain) IBOutlet NSTableView *nullTable;
@property (retain) IBOutlet NSTableView *labelTable0;
@property (retain) IBOutlet NSTableView *labelTable1;

@property (retain) NSArray *dialogTables;

@end

@implementation MTODiagnosticsController

- (void)addStimList0:(NSArray *)list0 stimList1:(NSArray *)list1;
{
    StimDesc stimDesc0, stimDesc1;

    for (long index = 0; index < list0.count; index++) {					// For each stimulus
        [list0[index] getValue:&stimDesc0];
        if (stimDesc0.listType != kValidStim) {
            continue;
        }
        [list1[index] getValue:&stimDesc1];
        // direction indices are undefined when contrast is zero.  We set them to zero to keep the tallys
        // in known locations in the sparse array
        stimDesc0.dirIndex = (stimDesc0.contIndex == 0) ? 0 : stimDesc0.dirIndex;
        stimDesc1.dirIndex = (stimDesc1.contIndex == 0) ? 0 : stimDesc1.dirIndex;
        stimCounts[stimDesc0.contIndex][stimDesc1.contIndex][stimDesc0.dirIndex][stimDesc1.dirIndex]++;
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.dialogTables makeObjectsPerformSelector:@selector(reloadData)];
    });
}

- (id)init;
{
    if ((self = [super initWithWindowNibName:@"MTODiagnosticsController"]) != nil) {
        fontAttrCenter = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                                           alignment:NSTextAlignmentCenter tailIndex:-12];
        [self window];						// Force the window to load now
        _dialogTables = [NSArray arrayWithObjects:_C0C0Table, _D0C1Table, _D1C1Table, _nullTable, nil];
        [_labelTable0 reloadData];
        [_labelTable1 reloadData];
   }
    return self;
}

- (NSDictionary *)makeAttributesForFont:(NSFont *)font alignment:(NSTextAlignment)align tailIndex:(float)indent;
{    
    NSMutableParagraphStyle *para = [[NSMutableParagraphStyle alloc] init];
    [para setParagraphStyle:[NSParagraphStyle defaultParagraphStyle]];
    [para setAlignment:align];
    NSMutableDictionary *attr = [[NSMutableDictionary alloc] init];
    [attr setObject:font forKey:NSFontAttributeName];
    [attr setObject:para forKey:NSParagraphStyleAttributeName];
    return attr;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    return (tableView.tag == kD0C1Table || tableView.tag == kC0C0Table) ? 1: kNumDirections;
}

- (void)reset;
{
    for (long c0 = 0; c0 < kNumContrasts; c0++) {
        for (long c1 = 0; c1 < kNumContrasts; c1++) {
            for (long d0 = 0; d0 < kNumDirections; d0++) {
                for (long d1 = 0; d1 < kNumDirections; d1++) {
                    stimCounts[c0][c1][d0][d1] = 0;
                }
            }
        }
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.dialogTables makeObjectsPerformSelector:@selector(reloadData)];
    });
}

// Return an NSAttributedString for a cell in a table.  Each of the visible tables has a tag
// incrementing from 0 to 3, so we can use math to get the contrast indicees for these.

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    long c0, c1;
    
    if (tableView == self.labelTable0) {
        return [[NSAttributedString alloc] initWithString:tableColumn.identifier attributes:fontAttrCenter];
    }
    if (tableView == self.labelTable1) {
        return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%1d", row]
                                                   attributes:fontAttrCenter];
    }
    switch (tableView.tag) {
        case kC1C1Table:
            c0 = c1 = 1;
            break;
        case kD0C1Table:
        {
            c0 = 1;
            c1 = 0;
            break;
        }
        case kD1C1Table:
        {
            c0 = 0;
            c1 = 1;
            break;
        }
        default:
        case kC0C0Table: {
            c0 = 0;
            c1 = 0;
            break;
        }
    }
    long colIndex = [tableColumn.identifier intValue];
    NSString *string = (colIndex >= 0 && colIndex <= kNumDirections) ?
                                    [NSString stringWithFormat:@"%ld", stimCounts[c0][c1][colIndex][row]] : nil;
    return [[NSAttributedString alloc] initWithString:string attributes:fontAttrCenter];
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
	return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
              row:(int)row;
{
    if (tableView == self.labelTable0 || tableView == self.labelTable1) {
        [cell setDrawsBackground:YES];
        [cell setBackgroundColor:[NSColor colorWithDeviceRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
    }
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:YES]
                                                                                forKey:kMTODiagnosticWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void)windowDidLoad;
{
    [super windowDidLoad];
	[[self window] setFrameUsingName:kMTODiagnosticsAutosaveKey];			// Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTODiagnosticWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [[self window] orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:NO]
                                                                                forKey:kMTODiagnosticWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

@end
