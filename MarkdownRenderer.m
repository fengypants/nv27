//
//  MarkdownRenderer.m
//  Notation
//

#import "MarkdownRenderer.h"

#include <cmark-gfm.h>
#include <cmark-gfm-core-extensions.h>

@implementation MarkdownRenderer

static NSString *RenderedNode(cmark_node *node, int options, cmark_llist *extensions) {
	char *rendered = cmark_render_html(node, options, extensions);
	if (!rendered)
		return @"";
	NSString *html = [NSString stringWithUTF8String:rendered] ?: @"";
	cmark_get_default_mem_allocator()->free(rendered);
	return html;
}

//the last line of a block that isn't blank: cmark counts a list's or a rule's trailing blank line as part of it
static int LastTextLineOfNode(cmark_node *node, NSArray *lines) {
	int start = cmark_node_get_start_line(node), end = cmark_node_get_end_line(node);
	NSCharacterSet *whitespace = [NSCharacterSet whitespaceCharacterSet];
	while (end > start && end <= (int)[lines count] &&
		   ![[[lines objectAtIndex:end - 1] stringByTrimmingCharactersInSet:whitespace] length])
		end--;
	return end;
}

//the note's top-level blocks one at a time, with a blank line between two of them wherever the note has one, so the
//HTML's source reads like the note (cmark otherwise writes every block straight after the one before); line breaks
//inside a block are as cmark writes them, nothing becomes <br>, and footnotes go last, together, as cmark puts them
static NSString *RenderedBlocks(cmark_node *document, int options, cmark_llist *extensions, NSString *markdown) {
	NSString *normalized = [[markdown stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"]
							stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
	NSArray *lines = [normalized componentsSeparatedByString:@"\n"];
	NSMutableString *html = [NSMutableString string];
	cmark_node *footnotes = NULL;
	int previousEndLine = 0;
	cmark_node *child = cmark_node_first_child(document);
	while (child) {
		cmark_node *next = cmark_node_next(child);
		if (cmark_node_get_type(child) == CMARK_NODE_FOOTNOTE_DEFINITION) {
			if (!footnotes)
				footnotes = cmark_node_new_with_mem(CMARK_NODE_DOCUMENT, cmark_get_default_mem_allocator());
			if (footnotes && cmark_node_append_child(footnotes, child)) {
				child = next;
				continue;
			}
		}
		NSString *block = RenderedNode(child, options, extensions);
		if ([block length]) {
			if (previousEndLine && cmark_node_get_start_line(child) > previousEndLine + 1)
				[html appendString:@"\n"];
			[html appendString:block];
		}
		previousEndLine = LastTextLineOfNode(child, lines);
		child = next;
	}
	if (footnotes) {
		NSString *section = RenderedNode(footnotes, options, extensions);
		if ([section length]) {
			if ([html length])
				[html appendString:@"\n"];
			[html appendString:section];
		}
		cmark_node_free(footnotes);
	}
	return html;
}

static NSString *RenderCommonMark(NSString *markdown, BOOL smartPunctuation) {
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		cmark_gfm_core_extensions_ensure_registered();
	});

	if (![markdown length])
		return @"";

	//raw HTML in notes is intentional (as with Markdown.pl and MultiMarkdown), so render it unescaped
	int options = CMARK_OPT_UNSAFE | CMARK_OPT_FOOTNOTES | CMARK_OPT_STRIKETHROUGH_DOUBLE_TILDE;
	if (smartPunctuation)
		options |= CMARK_OPT_SMART;

	cmark_parser *parser = cmark_parser_new(options);
	if (!parser)
		return @"";

	static const char *extensionNames[] = { "table", "strikethrough", "autolink", "tasklist" };
	for (size_t i = 0; i < sizeof(extensionNames) / sizeof(extensionNames[0]); i++) {
		cmark_syntax_extension *extension = cmark_find_syntax_extension(extensionNames[i]);
		if (extension)
			cmark_parser_attach_syntax_extension(parser, extension);
	}

	const char *utf8 = [markdown UTF8String];
	cmark_parser_feed(parser, utf8, strlen(utf8));
	cmark_node *document = cmark_parser_finish(parser);

	NSString *html = @"";
	if (document) {
		html = RenderedBlocks(document, options, cmark_parser_get_syntax_extensions(parser), markdown);
		cmark_node_free(document);
	}
	cmark_parser_free(parser);

	return html;
}

//MultiMarkdown metadata: "Key: value" lines (with indented continuation lines) at the very top of
//the note, terminated by a blank line; also accepts YAML front matter delimited by "---"
static NSString *StringByRemovingMetadata(NSString *markdown) {
	static NSRegularExpression *keyLineExpression = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		keyLineExpression = [[NSRegularExpression alloc] initWithPattern:@"^[A-Za-z0-9][A-Za-z0-9 _-]*:(?!//)" options:0 error:NULL];
	});

	NSString *normalized = [[markdown stringByReplacingOccurrencesOfString:@"\r\n" withString:@"\n"]
							stringByReplacingOccurrencesOfString:@"\r" withString:@"\n"];
	NSArray *lines = [normalized componentsSeparatedByString:@"\n"];
	if (![lines count])
		return markdown;

	NSString *firstLine = [lines objectAtIndex:0];

	if ([firstLine isEqualToString:@"---"]) {
		NSUInteger i;
		for (i = 1; i < [lines count]; i++) {
			NSString *line = [lines objectAtIndex:i];
			if ([line isEqualToString:@"---"] || [line isEqualToString:@"..."]) {
				return [[lines subarrayWithRange:NSMakeRange(i + 1, [lines count] - (i + 1))] componentsJoinedByString:@"\n"];
			}
		}
		return markdown;
	}

	if (![keyLineExpression firstMatchInString:firstLine options:0 range:NSMakeRange(0, [firstLine length])])
		return markdown;

	NSUInteger i;
	for (i = 1; i < [lines count]; i++) {
		NSString *line = [lines objectAtIndex:i];
		if (![[line stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] length])
			break;
		BOOL isContinuation = [line hasPrefix:@" "] || [line hasPrefix:@"\t"];
		if (!isContinuation && ![keyLineExpression firstMatchInString:line options:0 range:NSMakeRange(0, [line length])])
			return markdown; //not a metadata block after all
	}

	if (i >= [lines count])
		return @"";
	return [[lines subarrayWithRange:NSMakeRange(i, [lines count] - i)] componentsJoinedByString:@"\n"];
}

//each header gets an id derived from its text, for links within the note and custom CSS/JS: lowercased, without
//punctuation, and with a dash for each run of spaces ("Heading 1" -> "heading-1"; MultiMarkdown itself closes
//the spaces up, "heading1")
static NSString *StringByAddingHeaderIDs(NSString *html) {
	static NSRegularExpression *headerExpression = nil, *tagExpression = nil;
	static NSCharacterSet *allowedCharacters = nil;
	static dispatch_once_t onceToken;
	dispatch_once(&onceToken, ^{
		headerExpression = [[NSRegularExpression alloc] initWithPattern:@"<h([1-6])>(.*?)</h\\1>" options:0 error:NULL];
		tagExpression = [[NSRegularExpression alloc] initWithPattern:@"<[^>]*>|&[#A-Za-z0-9]+;" options:0 error:NULL];
		NSMutableCharacterSet *set = [[NSCharacterSet alphanumericCharacterSet] mutableCopy];
		[set addCharactersInString:@"-_:."];
		allowedCharacters = [set copy];
		[set release];
	});

	NSArray *matches = [headerExpression matchesInString:html options:0 range:NSMakeRange(0, [html length])];
	if (![matches count])
		return html;

	NSMutableString *result = [[html mutableCopy] autorelease];
	for (NSTextCheckingResult *match in [matches reverseObjectEnumerator]) {
		NSString *innerHTML = [html substringWithRange:[match rangeAtIndex:2]];
		NSString *text = [tagExpression stringByReplacingMatchesInString:innerHTML options:0 range:NSMakeRange(0, [innerHTML length]) withTemplate:@""];

		NSMutableString *label = [NSMutableString stringWithCapacity:[text length]];
		NSString *lowercaseText = [[text lowercaseString] stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
		BOOL pendingDash = NO;
		NSUInteger i;
		for (i = 0; i < [lowercaseText length]; i++) {
			unichar c = [lowercaseText characterAtIndex:i];
			if ([[NSCharacterSet whitespaceAndNewlineCharacterSet] characterIsMember:c]) {
				pendingDash = [label length] > 0;
			} else if ([allowedCharacters characterIsMember:c]) {
				if (pendingDash) [label appendString:@"-"];
				pendingDash = NO;
				[label appendFormat:@"%C", c];
			}
		}
		if (![label length])
			continue;

		NSString *level = [html substringWithRange:[match rangeAtIndex:1]];
		NSRange openingTagRange = NSMakeRange([match range].location, 4); //"<hN>"
		[result replaceCharactersInRange:openingTagRange withString:[NSString stringWithFormat:@"<h%@ id=\"%@\">", level, label]];
	}
	return result;
}

+ (NSString *)HTMLFromMultiMarkdown:(NSString *)markdown {
	return StringByAddingHeaderIDs(RenderCommonMark(StringByRemovingMetadata(markdown), YES));
}

@end
