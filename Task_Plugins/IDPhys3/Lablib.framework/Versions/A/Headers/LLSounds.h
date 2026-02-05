//
//  LLSounds.h
//  Lablib
//
//  Created by John Maunsell on Sat Aug 23 2003.
//  Copyright 2003-2023. All rights reserved.
//

#define kBrokeSound     @"200Hz100msSq"     //Different sound for wrong and broke trials
#define kCorrectSound   @"Correct"
#define kFailedSound    @"Wrong"
#define kFixOnSound     @"6C"
#define kFixateSound    @"7G"
#define kStimOnSound    @"5C"
#define kStimOffSound   @"5C"
#define kWrongSound     @"Wrong"

@interface LLSounds : NSObject {

	NSMutableDictionary 	*sounds;
	NSSound					*theSound;
}

+ (NSDictionary *)monkeySoundDict;
+ (NSDictionary *)mouseSoundDict;
- (void)playSound:(NSString *)soundName;

@end
