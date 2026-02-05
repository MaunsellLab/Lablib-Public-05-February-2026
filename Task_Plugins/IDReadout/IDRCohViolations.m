//
//  IDRCohViolations.m
//  IDReadout
//
//  Created by John Maunsell on 11/5/25.
//

#import <Foundation/Foundation.h>

#import "IDR.h"
#import "IDRCohViolations.h"

#define kTableRows  5
typedef NS_ENUM (long, RowTypes) {kPref = 0, kProbe0, kProbe1, kSum, kRand};

@interface IDRCohViolations() <NSTableViewDataSource, NSTableViewDelegate>
{
}
@property (nonatomic, assign, readonly) ChangeType changeType;
@property (nonatomic, assign, readonly) BlockStatus *pBS;
@property (nonatomic, weak, readonly) NSTableView *tableView;   // weak is fine; table owns its views
@end

@implementation IDRCohViolations
{
        NSMutableDictionary<NSString *, NSMutableArray *> *dataDict;
        NSMutableDictionary<NSString *, NSMutableArray<NSColor *> *> *colorDict;
}

- (instancetype)initWithTable:(NSTableView *)table blockStatusPtr:(BlockStatus *)pBS type:(ChangeType)type;
{
    if ((self = [super init])) {
        _changeType = type;
        _pBS = pBS;
        _tableView = table;
        table.dataSource = self;
        table.delegate = self;
        table.usesAlternatingRowBackgroundColors = NO;
        table.selectionHighlightStyle = NSTableViewSelectionHighlightStyleNone;
        [table deselectAll:nil];
        table.allowsMultipleSelection = table.allowsColumnSelection = NO;
        dataDict  = [@{@"direction" :  [@[@"Pref", @"+Probe", @"-Probe", @"Pref+Probe", @"Random"] mutableCopy],
                       @"base" :       [@[@"", @"", @"", @"", @""] mutableCopy],
                       @"noise" :      [@[@"", @"", @"", @"", @""] mutableCopy],
                       @"base+noise" : [@[@"", @"", @"", @"", @""] mutableCopy],
                       @"max step" :   [@[@"", @"", @"", @"", @""] mutableCopy]} mutableCopy];
        NSColor *c = [NSColor whiteColor];
        colorDict = [@{@"direction" :  [@[c, c, c, c, c] mutableCopy],
                       @"base" :       [@[c, c, c, c, c] mutableCopy],
                       @"noise" :      [@[c, c, c, c, c] mutableCopy],
                       @"base+noise" : [@[c, c, c, c, c] mutableCopy],
                       @"max step" :   [@[c, c, c, c, c] mutableCopy]} mutableCopy];
    }
    return self;
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView {
    return kTableRows;
}

- (CGFloat)tableView:(NSTableView *)tableView heightOfRow:(NSInteger)row {
    return 17.0;
}

- (NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
    // Also give each column a prototype NSTableCellView with the column identifier.
    NSTableCellView *cellView = [tableView makeViewWithIdentifier:tableColumn.identifier owner:self];

    // Fallback if prototype view isn’t in the nib (creates a simple text view programmatically)
    if (!cellView) {
        cellView = [[NSTableCellView alloc] initWithFrame:NSMakeRect(0, 0, tableColumn.width, 20)];
        NSTextField *tf = [[NSTextField alloc] initWithFrame:cellView.bounds];
        tf.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
        tf.bezeled = NO; tf.drawsBackground = NO; tf.editable = NO; tf.selectable = NO;
        cellView.textField = tf;
        [cellView addSubview:tf];
        cellView.identifier = tableColumn.identifier;
    }
    cellView.textField.editable = cellView.textField.selectable = NO;
    cellView.textField.focusRingType = NSFocusRingTypeNone;
    cellView.textField.font = [NSFont labelFontOfSize:[NSFont smallSystemFontSize]];
    cellView.textField.alignment = NSTextAlignmentCenter;
    NSString *colKey = tableColumn.identifier;  // Text
    cellView.textField.stringValue = dataDict[colKey][row];
    cellView.wantsLayer = YES;                          // Per-cell background color (requires layer-backed view)
    NSColor *bg = colorDict[colKey][row];
    cellView.layer.backgroundColor = bg.CGColor;
    
    return cellView;
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectRow:(NSInteger)row;
{
    return NO;
}

- (BOOL)tableView:(NSTableView *)tableView shouldSelectTableColumn:(NSTableColumn *)tableColumn;
{
    return NO;
}

- (BOOL)selectionShouldChangeInTableView:(NSTableView *)tableView;
{
    return NO;
}

- (void)updateBlockStatus;
{
    // We need to find out whether any noise is being applied, and what the biggest step will be
    BOOL noiseActive = NO;
    long maxCohNoiseStep = (self.changeType == kIncChange) ? LONG_MIN : LONG_MAX;
    long maxCohNoNoiseStep = maxCohNoiseStep;
    for (long step = 0; step < self.pBS->numSteps[self.changeType]; step++) {
        // if this step has a non-zero number of reps it contributes to maxStep
        // if it has noise, then noise is active for this inc/dec
        if (self.pBS->numRepsEachBlock[self.changeType][step] > 0) {
            if (self.pBS->cohNoise[self.changeType][step]) {
                maxCohNoiseStep = (self.changeType == kIncChange) ?
                MAX(maxCohNoiseStep, self.pBS->stepCohPC[self.changeType][step]) :
                MIN(maxCohNoiseStep, self.pBS->stepCohPC[self.changeType][step]);
                noiseActive = YES;
            }
            else {
                maxCohNoNoiseStep = (self.changeType == kIncChange) ?
                    MAX(maxCohNoNoiseStep, self.pBS->stepCohPC[self.changeType][step]) :
                    MIN(maxCohNoNoiseStep, self.pBS->stepCohPC[self.changeType][step]);
            }
            NSLog(@"Step %ld coherence %ld reps %ld, maxCohNoiseStep %ld, maxCohNoNoiseStep %ld", step, self.pBS->stepCohPC[self.changeType][step], self.pBS->numRepsEachBlock[self.changeType][step],
                  maxCohNoiseStep, maxCohNoNoiseStep);
       }
        else {
            NSLog(@"Step %ld coherence %ld reps %ld, maxCohNoiseStep %ld, maxCohNoNoiseStep %ld (no reps)", step, self.pBS->stepCohPC[self.changeType][step], self.pBS->numRepsEachBlock[self.changeType][step],
                  maxCohNoiseStep, maxCohNoNoiseStep);
        }
    }
    
    long prefBase = self.pBS->baseCohs[self.changeType];
    long prefNoise = (noiseActive) ? self.pBS->prefCohNoisePC : 0;
    long probeNoise = (noiseActive) ? self.pBS->probeCohNoisePC : 0;
    long probeBase = (noiseActive) ? probeNoise : 0;
    // if no steps are active, the max step doesn't depart from base
    if (maxCohNoiseStep == LONG_MAX || maxCohNoiseStep == LONG_MIN) {
        maxCohNoiseStep = prefBase;
    }

    [self updateCol:@"base" row:kPref minValue:LONG_MAX maxValue:prefBase];
    [self updateCol:@"base" row:kProbe0 minValue:LONG_MAX maxValue:probeBase];
    [self updateCol:@"base" row:kProbe1 minValue:LONG_MAX maxValue:probeBase];
    [self updateCol:@"base" row:kSum minValue:LONG_MAX maxValue:prefBase + 2 * probeBase];
    [self updateCol:@"base" row:kRand minValue:LONG_MAX maxValue:MAX(0, 100 - (prefBase + 2 * probeBase))];

    [self updateCol:@"noise" row:kPref minValue:LONG_MIN maxValue:prefNoise];
    [self updateCol:@"noise" row:kProbe0 minValue:LONG_MIN maxValue:probeNoise];
    [self updateCol:@"noise" row:kProbe1 minValue:LONG_MIN maxValue:probeNoise];
    [self updateCol:@"noise" row:kSum minValue:LONG_MIN maxValue:prefNoise + 2 * probeNoise];
    [self updateCol:@"noise" row:kRand minValue:LONG_MAX maxValue:0];

    [self updateCol:@"base+noise" row:kPref minValue:prefBase - prefNoise maxValue:prefBase + prefNoise];
    [self updateCol:@"base+noise" row:kProbe0 minValue:0 maxValue:2 * probeNoise];
    [self updateCol:@"base+noise" row:kProbe1 minValue:0 maxValue:2 * probeNoise];
    long sumMax = prefBase + 2 * probeBase + (prefNoise + 2 * probeNoise);
    long sumMin = prefBase + 2 * probeBase - (prefNoise + 2 * probeNoise);
    [self updateCol:@"base+noise" row:kSum minValue:sumMin maxValue:sumMax];
    [self updateCol:@"base+noise" row:kRand minValue:MAX(0, 100 - MAX(0, sumMin)) maxValue:MAX(0, 100 - MAX(0, sumMax))];

    sumMax = maxCohNoiseStep + 2 * probeBase + (prefNoise + 2 * probeNoise);
    sumMin = maxCohNoiseStep + 2 * probeBase - (prefNoise + 2 * probeNoise);
    if (!noiseActive || (self.changeType == kIncChange && sumMax > maxCohNoNoiseStep) ||
                        (self.changeType == kDecChange && sumMin < maxCohNoNoiseStep)) {
        [self updateCol:@"max step" row:kPref minValue:maxCohNoiseStep - prefNoise maxValue:maxCohNoiseStep + prefNoise];
        [self updateCol:@"max step" row:kProbe0 minValue:0 maxValue:2 * probeNoise];
        [self updateCol:@"max step" row:kProbe1 minValue:0 maxValue:2 * probeNoise];
        [self updateCol:@"max step" row:kSum minValue:sumMin maxValue:sumMax];
        [self updateCol:@"max step" row:kRand minValue:MAX(0, 100 - MAX(0, sumMin)) maxValue:MAX(0, 100 - MAX(0, sumMax))];
    }
    else {
        [self updateCol:@"max step" row:kPref minValue:LONG_MAX maxValue:maxCohNoNoiseStep];
        [self updateCol:@"max step" row:kProbe0 minValue:LONG_MAX maxValue:0];
        [self updateCol:@"max step" row:kProbe1 minValue:LONG_MAX maxValue:0];
        [self updateCol:@"max step" row:kSum minValue:LONG_MAX maxValue:maxCohNoNoiseStep];
        [self updateCol:@"max step" row:kRand minValue:LONG_MAX maxValue:MAX(0, 100 - maxCohNoNoiseStep)];

    }
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.tableView reloadData];
    });
}

- (void)updateCol:(NSString *)key row:(long)row minValue:(long)minVal maxValue:(long)maxVal
{
    NSMutableArray<NSString *> *dataArray = dataDict[key];
    NSMutableArray<NSColor *>  *colorArray = colorDict[key];
    
    BOOL minValid = YES;
    if (minVal == LONG_MAX) {
        dataArray[row] = [NSString stringWithFormat:@"%ld%%", maxVal];
    } else if (minVal == LONG_MIN) {
        dataArray[row] = [NSString stringWithFormat:@"±%ld%%", maxVal];
    } else {
        dataArray[row] = [NSString stringWithFormat:@"%ld%%-%ld%%", minVal, maxVal];
        minValid = (minVal >= 0);
    }
    colorArray[row] = (minValid && maxVal <= 100) ? NSColor.whiteColor : NSColor.redColor;
}

@end

