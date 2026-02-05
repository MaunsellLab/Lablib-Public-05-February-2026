//
// LLMCCDAQConfigure.m
// Lablib
//
// Copyright 2021-2026 All rights reserved.
//

@import AppKit;
#import "LLMCCDAQConfigure.h"
#import "LLMCCDAQDataDevice.h"

typedef enum {kSampleTable = 0, kTimestampTable} LLTableType;

@interface LLMCCDAQConfigure()

@property (retain) LLDataDevice *MCCdaq;
@property (retain) NSArray *topLevelObjects;

@end

@implementation LLMCCDAQConfigure

- (void)configure;
{
    [NSApp runModalForWindow:self.settingsWindow];
    [self.settingsWindow orderOut:self];
}

- (instancetype)init:(LLDataDevice *)MCCDataDevice;
{
    NSArray *theArray;

    if ((self = [super init]) != nil) {
        _MCCdaq = MCCDataDevice;
        [[NSBundle bundleForClass:[_MCCdaq class]] loadNibNamed:@"LLMCCDAQDataSettings" owner:self topLevelObjects:&theArray];
        _topLevelObjects = theArray;
    }
    return self;
}

- (int)numberOfRowsInTableView:(NSTableView *)tableView;
{
    switch (tableView.tag) {
        case kSampleTable:
            return kNumAIChannels;
            break;
        case kTimestampTable:
            return kNumDIBits;
            break;
        default:
            return 0;
            break;
    }
}

- (IBAction)ok:(id)sender;
{
    [NSApp stopModal];
}

// Delegate method that supplies the table in the configuration dialog with values to display
- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(int)row;
{
    unsigned long enabledBits, rows;
    NSArray *valueArray;

    switch (tableView.tag) {
        case kSampleTable:
            rows = kNumAIChannels;
            valueArray = [self.MCCdaq AIPeriodMS];
            enabledBits = [self.MCCdaq enabledAIChannels];
            break;
        case kTimestampTable:
            rows = kNumDIBits;
            valueArray = self.MCCdaq.DIPeriodMS;
            enabledBits = [self.MCCdaq enabledDIChannels];
            break;
        default:
            return nil;
            break;
    }
    NSParameterAssert(row >= 0 && row < rows);
    if ([tableColumn.identifier isEqual:@"enabled"]) {
        return [NSNumber numberWithBool:((enabledBits & (0x1 << row)) > 0)];
    }
    if ([tableColumn.identifier isEqual:@"channel"]) {
        return @(row);
    }
    if ([tableColumn.identifier isEqual:@"periodMS"] || [tableColumn.identifier isEqual:@"DIPeriodMS"]) {
        return valueArray[row];
    }
    return @"???";
}

// Delegate method called when the user changes values in the sample or timestamp tables in the
// configuration dialog.
- (void)tableView:(NSTableView *)aTableView setObjectValue:(id)anObject
                                        forTableColumn:(NSTableColumn *)aTableColumn row:(int)rowIndex;
{
    unsigned long enabledBits, rows;
    
    switch (aTableView.tag) {
        case kSampleTable:
            rows = kNumAIChannels;
            enabledBits = [self.MCCdaq enabledAIChannels];
            break;
        case kTimestampTable:
            rows = kNumDIBits;
            enabledBits = [self.MCCdaq enabledDIChannels];
            break;
        default:
            return;
            break;
    }
    NSParameterAssert(rowIndex >= 0 && rowIndex < rows);
    if ([aTableColumn.identifier isEqual:@"enabled"]) {
        if ([anObject boolValue]) {
            enabledBits |= (0x01 << rowIndex);
        }
        else {
            enabledBits &= ~(0x01 << rowIndex);
        }
        if (aTableView.tag == kSampleTable) {
            self.MCCdaq.enabledAIChannels = enabledBits;
        }
        else {
            self.MCCdaq.enabledDIChannels = enabledBits;
        }
    }
    else {
        // All rates are linked for now, so propagate the value across channels.
        if ([aTableColumn.identifier isEqual:@"periodMS"]) {
            for (long c = 0; c < kNumAIChannels; c++) {
                [[self.MCCdaq AIPeriodMS] replaceObjectAtIndex:c withObject:anObject];
            }
        }
        else if ([aTableColumn.identifier isEqual:@"DIPeriodMS"]) {
            for (long b = 0; b < kNumDIBits; b++) {
                [[self.MCCdaq DIPeriodMS] replaceObjectAtIndex:b withObject:anObject];
            }
        }
        [aTableView setNeedsDisplay:YES];                       // display all the changed values
    }
}

@end
