//
//  MTNANDiagnosticsController.m
//
//  Window with diagnosis stimLists for MTNAN
//
//  Copyright 2012-2023. All rights reserved.
//

#define NoGlobals

#import "MTNDiagnosticsController.h"
#import "MTN.h"
#import "MTNUtilities.h"

#define kMTNDiagnosticWindowVisibleKey      @"MTNDiagnosticWindowVisible"
#define kMTNDiagnosticsAutosaveKey          @"MTNDiagnosticsAutosave"
#define kMTNDiagnoisticsWindowVisibleKey    @"MTNDiagnoisticsWindowVisible"

typedef NS_ENUM (long, TableID) {kC0C0Table = 0, kC0C1Table, kC1C0Table, kC1C1Table, kD0C1Table, kD0C2Table,
    kD1C1Table, kD1C2Table, kNullTable, kNumTableskNumTables};

@interface MTNDiagnosticsController()

@property (retain) IBOutlet NSTableView *C0C0Table;
@property (retain) IBOutlet NSTableView *C0C1Table;
@property (retain) IBOutlet NSTableView *C1C0Table;
@property (retain) IBOutlet NSTableView *C1C1Table;
@property (retain) IBOutlet NSTableView *D0C1Table;
@property (retain) IBOutlet NSTableView *D0C2Table;
@property (retain) IBOutlet NSTableView *D1C1Table;
@property (retain) IBOutlet NSTableView *D1C2Table;
@property (retain) IBOutlet NSTableView *nullTable;
@property (retain) IBOutlet NSTableView *labelTable1;
@property (retain) IBOutlet NSTableView *labelTable2;
@property (retain) IBOutlet NSTableView *labelTable3;
@property (retain) IBOutlet NSTableView *labelTable4;

@property (retain) NSArray *dialogTables;

@end

@implementation MTNDiagnosticsController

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

- (id)tableObjectFor:(NSTableColumn *)tableColumn row:(int)row contrastIndex0:(long)c0 contrastIndex1:(long)c1;
{
    long colIndex;
    NSString *string = @"";
    
    if ([tableColumn.identifier isEqualToString:@"header"]) {
        return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%1d", row]
                                                attributes:fontAttrCenter];
    }
    colIndex = [tableColumn.identifier intValue];
    string = (colIndex >= 0 && colIndex <= kNumDirections) ?
                                    [NSString stringWithFormat:@"%ld", stimCounts[c0][c1][colIndex][row]] : nil;
    return [[NSAttributedString alloc] initWithString:string attributes:fontAttrCenter];
}

- (id)init;
{
    if ((self = [super initWithWindowNibName:@"MTNDiagnosticsController"]) != nil) {
        fontAttrCenter = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                                           alignment:NSTextAlignmentCenter tailIndex:-12];
        [self window];						// Force the window to load now
        _dialogTables = [NSArray arrayWithObjects:_C0C0Table, _C0C1Table, _C1C0Table, _C1C1Table,
                         _D0C1Table, _D0C2Table, _D1C1Table, _D1C2Table, _nullTable, nil];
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
    int rows;
    if (tableView.tag == kD0C1Table || tableView.tag == kD0C2Table || tableView.tag == kNullTable) {
        rows = 1;
    }
    else {
        rows = kNumDirections;
    }
    return rows;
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

// Return an NSAttributedString for a cell in the percent performance table.  Each of the visible tables has a tag
// incrementing from 0 to 3, so we can use math to get the contrast indicees for these.

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    long c0, c1;
    id cellContents;
    
    if (tableView == self.labelTable1 || tableView == self.labelTable2) {
        return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%1d", row]
                                                attributes:fontAttrCenter];
    }
    switch (tableView.tag) {
        case kC0C0Table:
        case kC0C1Table:
        case kC1C0Table:
        case kC1C1Table:
        case kD1C1Table:
        case kD1C2Table:
        {
            if (tableView.tag == kD1C1Table || tableView.tag == kD1C2Table) {
                c0 = 0;
                c1 = tableView.tag - kD1C1Table + 1;
            }
            else {
                c0 = tableView.tag / 2 + 1;
                c1 = tableView.tag % 2 + 1;
            }
            break;
        }
        case kD0C1Table:
        case kD0C2Table:
        {
            c0 = tableView.tag - kD0C1Table + 1;
            c1 = 0;
            break;
        }
        default:
        case kNullTable: {
            c0 = 0;
            c1 = 0;
            break;
        }
    }
    cellContents = [self tableObjectFor:tableColumn row:row contrastIndex0:c0 contrastIndex1:c1];
    return cellContents;
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(int)row;
{
	return NO;
}

// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (void)tableView:(NSTableView *)tableView willDisplayCell:(id)cell forTableColumn:(NSTableColumn *)tableColumn
              row:(int)row;
{
    if (tableView == self.labelTable1 || tableView == self.labelTable2 || tableView == self.labelTable3 ||
                                                                              tableView == self.labelTable4) {
        [cell setDrawsBackground:YES];
        [cell setBackgroundColor:[NSColor colorWithDeviceRed:0.9 green:0.9 blue:0.9 alpha:1.0]];
    }
}
   

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:YES]
                                                                                forKey:kMTNDiagnosticWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void)windowDidLoad;
{
	[[self window] setFrameUsingName:kMTNDiagnosticsAutosaveKey];			// Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTNDiagnosticWindowVisibleKey]) {
        [[self window] makeKeyAndOrderFront:self];
    }
    else {
        [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    }
    [super windowDidLoad];
}

- (BOOL)windowShouldClose:(NSNotification *)aNotification;
{
    [[self window] orderOut:self];
    [[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:NO]
                                                                                forKey:kMTNDiagnosticWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

@end
