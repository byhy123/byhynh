//
//  SBLArchiveExtractor.h
//  EasyNotepad
//  Adapted from https://example.invalid/credits (AGPL-3.0).
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

BOOL SBLExtractArchiveToDirectory(NSURL *url, NSString *destination, NSError **error);

NS_ASSUME_NONNULL_END
