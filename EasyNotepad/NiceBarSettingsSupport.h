//
//  NiceBarSettingsSupport.h
//  EasyNotepad
//
//  NiceBar Lite Settings UI and weather helpers adapted from
//  https://example.invalid/credits (AGPL-3.0).
//

#import <UIKit/UIKit.h>
#import "tweaks/nicebarlite.h"

typedef void (^EasyNotepadNiceBarWeatherCompletion)(BOOL ok,
                                                NSString *text,
                                                NSNumber *temp,
                                                NSNumber *code,
                                                BOOL fetched);

NSString *EasyNotepadNiceBarSystemDescription(NSInteger item);
NSString *EasyNotepadNiceBarSystemName(NSInteger item);
NSString *EasyNotepadNiceBarSystemLanguageName(NSString *language);
NSString *EasyNotepadNiceBarTimeFormatName(NSString *format);
NSString *EasyNotepadNiceBarPreviewForTimeFormat(NSString *format);
NSString *EasyNotepadNiceBarWeatherSummary(NSInteger code, BOOL chinese);

@interface EasyNotepadNiceBarWeatherRefresher : NSObject
+ (instancetype)sharedRefresher;
- (void)refreshWeatherForce:(BOOL)force
                 useCelsius:(BOOL)useCelsius
                 completion:(EasyNotepadNiceBarWeatherCompletion)completion;
@end

@interface EasyNotepadNiceBarTrafficHistoryViewController : UITableViewController
@end

typedef void (^EasyNotepadNiceBarTimeFormatSelection)(NSString *format);

@interface EasyNotepadNiceBarTimePresetPickerViewController : UITableViewController
- (instancetype)initWithSlotTitle:(NSString *)slotTitle
                   selectedFormat:(NSString *)selectedFormat
                        selection:(EasyNotepadNiceBarTimeFormatSelection)selection;
@end

typedef void (^EasyNotepadNiceBarSystemItemSelection)(NSInteger item, NSString *language);

@interface EasyNotepadNiceBarSystemItemPickerViewController : UITableViewController
- (instancetype)initWithSlotTitle:(NSString *)slotTitle
                     selectedItem:(NSInteger)selectedItem
                 selectedLanguage:(NSString *)selectedLanguage
                        selection:(EasyNotepadNiceBarSystemItemSelection)selection;
@end
