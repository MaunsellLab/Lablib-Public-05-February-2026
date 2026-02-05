//
//  MTCANDiagnosticsController.m
//
//  Window with diagnosis stimLists for MTCAN
//
//  Copyright 2012-2022. All rights reserved.
//

#define NoGlobals

#import "MTCDiagnosticsController.h"
#import "MTC.h"
#import "MTCUtilities.h"

#define kMTCDiagnosticWindowVisibleKey      @"MTCDiagnosticWindowVisible"
#define kMTCDiagnosticsAutosaveKey          @"MTCDiagnosticsAutosave"
#define kMTCDiagnoisticsWindowVisibleKey    @"MTCDiagnoisticsWindowVisible"

@interface MTCDiagnosticsController()

@property (retain) IBOutlet NSTableView *countTable;
@property (retain) IBOutlet NSTableView *stimListTable;

@end

@implementation MTCDiagnosticsController

- (void)addStimList:(NSArray *)stimList trialDesc:(TrialDesc)trial;
{
    StimDesc stimDesc;
	NSEnumerator *stimEnumerator;
	NSValue *value;

    [stimListLock lock];
    [stimListArray addObject:[NSArray arrayWithArray:stimList]];     // stimList is reused, so make a copy
    [stimListLock unlock];
    [trialDescLock lock];
    [trialDescArray addObject:[NSValue valueWithBytes:&trial objCType:@encode(TrialDesc)]];
    [trialDescLock unlock];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.stimListTable reloadData];
        NSRect rect = [self.stimListTable visibleRect];
        NSRange rowRange = [self.stimListTable rowsInRect:rect];
        if (self.stimListTable.numberOfRows - 1 <= rowRange.location + rowRange.length) {
            [self.stimListTable scrollRowToVisible:self.stimListTable.numberOfRows - 1];
        }
    });
	stimEnumerator = [stimList objectEnumerator];
	while (value = [stimEnumerator nextObject]) {					// For each stimulus
		[value getValue:&stimDesc];
        if (stimDesc.listTypes[kGabor0] == kValidStim && stimDesc.listTypes[kGabor1] == kValidStim && 
                                                         stimDesc.listTypes[kGaborFar] == kValidStim) {
            stimCounts[trial.attendLoc] [stimDesc.stimTypes[kGabor0] * kRFStimTypes + stimDesc.stimTypes[kGabor1]]++;
        }
    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.countTable reloadData];
    });
}

- (id)countTableObject:(NSTableColumn *)tableColumn row:(int)row;
{
    long columnIndex;
    NSString *string = @"";
    NSString *conditionStrings[kNumLocations] = {@"RF 0", @"RF 1", @"Far"};
    
    if ([tableColumn.identifier isEqualToString:@"State"]) {
        return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%1d", row]
                                                attributes:fontAttrCenter];
    }
    if ([tableColumn.identifier isEqualToString:@"Condition"]) {
        return [[NSAttributedString alloc] initWithString:conditionStrings[row] attributes:fontAttrCenter];
    }
    columnIndex = [tableColumn.identifier intValue];
    string = (columnIndex >= 0 && columnIndex <= kStimPerLocation) ?
                                            [NSString stringWithFormat:@"%ld", stimCounts[row][columnIndex]] : nil;
    return [[NSAttributedString alloc] initWithString:string attributes:fontAttrCenter];
}

- (void)countTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{    
    if ([tableColumn.identifier isEqualToString:@"State"] || [tableColumn.identifier isEqualToString:@"Condition"]) {
        [cell setDrawsBackground:YES]; 
        [cell setBackgroundColor:[stateColors[row] blendedColorWithFraction:0.5 ofColor:[NSColor whiteColor]]];
        return;
    }
    [cell setBackgroundColor:[NSColor selectedTextColor]];
}

- (void)dealloc;
{
    [stimListLock lock];
    stimListArray = nil;
    [stimListLock  unlock];
    [trialDescLock lock];
    trialDescArray = nil;
    [trialDescLock unlock];
}
    
- (id)init;
{
    if ((self = [super initWithWindowNibName:@"MTCDiagnosticsController"]) != nil) {
        stimListArray = [[NSMutableArray alloc] init];
        stimListLock = [[NSLock alloc] init];
        trialDescArray = [[NSMutableArray alloc] init];
        trialDescLock = [[NSLock alloc] init];
        fontAttrCenter = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                                           alignment:NSTextAlignmentCenter tailIndex:-12];
        fontAttrRight = [self makeAttributesForFont:[NSFont systemFontOfSize:[NSFont smallSystemFontSize]]
                                          alignment:NSTextAlignmentRight tailIndex:-12];
        [self window];						// Force the window to load now
        stateColors[kGabor0] = [NSColor colorWithDeviceRed:0.8 green:0.0 blue:0.0 alpha:1.0];       // red
        stateColors[kGabor1] = [NSColor colorWithDeviceRed:0.0 green:0.6 blue:0.0 alpha:1.0];       // green
        stateColors[kGaborFar] = [NSColor colorWithDeviceRed:0.6 green:0.0 blue:0.8 alpha:1.0];    // blue
//        stateColors[kNumLocations] = [NSColor colorWithDeviceRed:0.9 green:0.6 blue:0.0 alpha:1.0];    // orange
        stateColors[kNumLocations] = [NSColor colorWithDeviceRed:0.8 green:0.8 blue:0.8 alpha:1.0]; // light gray
        stateColors[kNumLocations + 1] = [NSColor colorWithDeviceRed:0.5 green:0.5 blue:0.5 alpha:1.0]; // dark gray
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
    long rows = kNumLocations;
    if (tableView == self.stimListTable) {
        [stimListLock lock];
        rows = stimListArray.count;
        [stimListLock unlock];
    }
    return (int)rows;
}

- (void)reset;
{
    for (long state = 0; state < kNumLocations; state++) {
        for (long stim = 0; stim < kStimPerLocation; stim++) {
            stimCounts[state][stim] = 0;
        }
    }
    [stimListLock lock];
	[stimListArray removeAllObjects];
    [stimListLock unlock];
    [trialDescLock lock];
	[trialDescArray removeAllObjects];
    [trialDescLock unlock];
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.countTable reloadData];
        [self.stimListTable reloadData];
    });
}

// Return an NSAttributedString for a cell in the percent performance table
// Display the color patches showing the EOT color coding, and highlight the text for the last EOT type

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    if (tableView == self.stimListTable) {
        return [self stimListTableObject:tableColumn row:row];
    }
    else if (tableView == self.countTable) {
        return [self countTableObject:tableColumn row:row];
    }
    else {
        return nil;
    }
}

- (id)stimListTableObject:(NSTableColumn *)tableColumn row:(int)row;
{
    long entryNum;
    NSString *string, *trialChar;
 	NSArray	*stimList;
    StimDesc stimDesc;
    TrialDesc trial;
    
    if (row >= trialDescArray.count) {                  // sometimes we get ahead of the reset
        return nil;
    }
    if ([tableColumn.identifier isEqualToString:@"listNum"]) {
        return [[NSAttributedString alloc] initWithString:[NSString stringWithFormat:@"%2d", row]
                                                attributes:fontAttrCenter];
    }
    [trialDescLock lock];
    [[trialDescArray objectAtIndex:row] getValue:&trial];
    [trialDescLock unlock];
    if ([tableColumn.identifier isEqualToString:@"type"]) {
        if (trial.catchTrial) {
            trialChar = @"C";
        }
        else if (trial.instructTrial) {
            trialChar = @"I";
        }
        else if (trial.targetLoc != trial.attendLoc) {
            trialChar = @"X";
        }
        else {
            trialChar = @"";
        }
        return [[NSAttributedString alloc] initWithString:trialChar attributes:fontAttrCenter];
    }
    [stimListLock lock];
    stimList = [stimListArray objectAtIndex:row];
    [stimListLock unlock];
    entryNum = [tableColumn.identifier intValue];
    if (entryNum >= [stimList count]) {
        return nil;
    }
    [[stimList objectAtIndex:entryNum] getValue:&stimDesc];
    string = [MTCUtilities stringForStimDescEntry:stimList entryIndex:entryNum trialDesc:trial];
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
    if (tableView == self.stimListTable) {
        [self stimListTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row];
    }
    else if (tableView == self.countTable) {
        [self countTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row];
    }
}    
   
- (void)stimListTableWillDisplay:(id)cell forTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{    
    TrialDesc rowTrial;
    StimDesc stimDesc;
    BOOL valid;

    if (row >= trialDescArray.count) {                      // sometimes gets ahead on reset
        return;
    }
    [[trialDescArray objectAtIndex:row] getValue:&rowTrial];
    if ([tableColumn.identifier isEqualToString:@"type"]) {
        [cell setDrawsBackground:YES];
        [cell setBackgroundColor:
                [stateColors[rowTrial.attendLoc] blendedColorWithFraction:0.5 ofColor:[NSColor whiteColor]]];
        return;
    }
    if ([tableColumn.identifier isEqualToString:@"listNum"]) {
        [cell setDrawsBackground:YES];
        [cell setBackgroundColor:
                [stateColors[rowTrial.attendLoc] blendedColorWithFraction:0.5 ofColor:[NSColor whiteColor]]];
        return;
    }
    
    // targets and distractors get special treatment
    long entryNum = [tableColumn.identifier intValue];
    if (entryNum == rowTrial.targetIndex) {
        NSColor *backColor = stateColors[kNumLocations + ((rowTrial.targetLoc == rowTrial.attendLoc) ? 0 : 1)];
        [cell setBackgroundColor:[backColor blendedColorWithFraction:0.5 ofColor:[NSColor whiteColor]]];
        [cell setDrawsBackground:YES];
        return;
    }
    [stimListLock lock];
    NSArray *stimList = [stimListArray objectAtIndex:row];
    [stimListLock unlock];
    if (entryNum >= [stimList count]) {                         // beyond the end of the list for this row
        [cell setDrawsBackground:NO];
        return;
    }
    [[stimList objectAtIndex:entryNum] getValue:&stimDesc];     // get stimulus description
    for (long t = 0; t < kNumLocations; t++) {
        if (!(valid = (stimDesc.listTypes[t] == kValidStim))) {
            break;
        }
    }
    [cell setDrawsBackground:valid]; 
    if (valid) {
        [trialDescLock lock];
        [[trialDescArray objectAtIndex:row] getValue:&rowTrial];
        [trialDescLock unlock];
        [cell setBackgroundColor:
                    [stateColors[rowTrial.attendLoc] blendedColorWithFraction:0.5 ofColor:[NSColor whiteColor]]];
    }
}

- (void)windowDidBecomeKey:(NSNotification *)aNotification;
{
	[[NSUserDefaults standardUserDefaults] setObject:[NSNumber numberWithBool:YES]
                                                                                forKey:kMTCDiagnosticWindowVisibleKey];
}

// Initialization is handled through the following delegate method for our window 

- (void)windowDidLoad;
{
	[[self window] setFrameUsingName:kMTCDiagnosticsAutosaveKey];			// Needed when opened a second time
    if ([[NSUserDefaults standardUserDefaults] boolForKey:kMTCDiagnosticWindowVisibleKey]) {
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
                                                                                forKey:kMTCDiagnosticWindowVisibleKey];
    [NSApp addWindowsItem:[self window] title:[[self window] title] filename:NO];
    return NO;
}

@end
