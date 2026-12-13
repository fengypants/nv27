//
//  NSString_MultiMarkdown.h
//  Notation
//
//  Created by Christian Tietze on 2010-10-10.
//

#import <Cocoa/Cocoa.h>

@class AppController;
@class NoteObject;
@class PreviewController;

@interface NSString (MultiMarkdown)

+ (NSString*)stringWithProcessedMultiMarkdown:(NSString*)inputString;
+ (NSString*)documentWithProcessedMultiMarkdown:(NSString*)inputString;
+ (NSString*)xhtmlWithProcessedMultiMarkdown:(NSString*)inputString;
+ (NSString*)processMultiMarkdown:(NSString*)inputString;
//without the headers' id attributes, for HTML copied out of nv27
+ (NSString*)processMultiMarkdown:(NSString*)inputString headerIDs:(BOOL)headerIDs;
+ (NSString*)processTaskPaper:(NSString*)inputString;

@end
