//
//  LLDataEvent.h
//  Lablib
//
//  Created by John Maunsell on 3/29/18.
//



@interface LLDataEvent : NSObject

@property (retain) NSString *name;
@property (retain) NSData *data;
@property unsigned long time;
@property unsigned long trialTime;
@property unsigned long code;
@property unsigned long fileIndex;

@end
