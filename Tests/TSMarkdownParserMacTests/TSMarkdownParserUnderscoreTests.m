//
//  TSMarkdownParserUnderscoreTests.m
//  TSMarkdownParserMacTests
//
//  macOS tests (run with `swift test`). Underscores never format: file names,
//  sheet names and identifiers such as "01_tbc_products.csv" or "snake_case"
//  must come out exactly as written. Only asterisks make text italic or bold.
//  Requires ProximaNova installed: -[TSMarkdownParser init] has no font fallback.
//

#import <XCTest/XCTest.h>
#import <AppKit/AppKit.h>
@import TSMarkdownParser;

static NSString *const kEmMarker = @"TSTestEmphasis";
static NSString *const kStrongMarker = @"TSTestStrong";

@interface TSMarkdownParserUnderscoreTests : XCTestCase
// Strong reference: the parser's rule blocks read their attributes through a weak parser.
@property (nonatomic, strong) TSMarkdownParser *parser;
@end

@implementation TSMarkdownParserUnderscoreTests

- (void)setUp {
    [super setUp];
    // Arrange: the standard parser, with marker attributes so emphasis and
    // strong ranges can be found regardless of which fonts are installed.
    self.parser = [TSMarkdownParser standardParser];
    self.parser.emphasisAttributes = @{ kEmMarker: @YES };
    self.parser.strongAttributes = @{ kStrongMarker: @YES };
}

- (NSAttributedString *)parse:(NSString *)markdown {
    return [self.parser attributedStringFromMarkdown:markdown];
}

- (BOOL)string:(NSAttributedString *)string hasAttribute:(NSString *)name {
    __block BOOL found = NO;
    [string enumerateAttribute:name inRange:NSMakeRange(0, string.length) options:0
                    usingBlock:^(id value, NSRange range, BOOL *stop) {
        if (value) { found = YES; *stop = YES; }
    }];
    return found;
}

- (NSRange)rangeOfAttribute:(NSString *)name inString:(NSAttributedString *)string {
    __block NSRange result = NSMakeRange(NSNotFound, 0);
    [string enumerateAttribute:name inRange:NSMakeRange(0, string.length) options:0
                    usingBlock:^(id value, NSRange range, BOOL *stop) {
        if (value) { result = range; *stop = YES; }
    }];
    return result;
}

- (void)assertUnformatted:(NSString *)markdown {
    NSAttributedString *result = [self parse:markdown];
    XCTAssertEqualObjects(result.string, markdown, @"text changed for: %@", markdown);
    XCTAssertFalse([self string:result hasAttribute:kEmMarker], @"emphasis applied to: %@", markdown);
    XCTAssertFalse([self string:result hasAttribute:kStrongMarker], @"strong applied to: %@", markdown);
}

#pragma mark - Underscores never format

- (void)testUnderscoresInsideFileName_shouldStayAsWritten {
    [self assertUnformatted:@"Importing CSV 01_tbc_products.csv ..."];
}

- (void)testUnderscoresAroundFileName_shouldStayAsWritten {
    [self assertUnformatted:@"_alt_.csv"];
}

- (void)testUnderscoresAroundFolderName_shouldStayAsWritten {
    [self assertUnformatted:@"/Volumes/_Archiv_/a.csv"];
}

- (void)testDoubleUnderscoresAroundWord_shouldStayAsWritten {
    [self assertUnformatted:@"__init__"];
}

- (void)testDoubleUnderscoresInsideWord_shouldStayAsWritten {
    [self assertUnformatted:@"x__y__ z"];
}

- (void)testSpacedUnderscores_shouldStayAsWritten {
    [self assertUnformatted:@"a _ b _ c"];
}

- (void)testSingleUnderscoreWithNonLatinText_shouldStayAsWritten {
    // Regression guard (already unformatted before the change).
    [self assertUnformatted:@"姓_名.pdf"];
}

#pragma mark - Asterisks format as before

- (void)testAsterisks_shouldMakeItalicAndBold {
    NSAttributedString *result = [self parse:@"*x* and **y**"];
    XCTAssertEqualObjects(result.string, @"x and y");
    XCTAssertTrue(NSEqualRanges([self rangeOfAttribute:kEmMarker inString:result], NSMakeRange(0, 1)));
    XCTAssertTrue(NSEqualRanges([self rangeOfAttribute:kStrongMarker inString:result], NSMakeRange(6, 1)));
}

- (void)testBoldAroundUnderscores_shouldBeBoldAndKeepUnderscores {
    NSAttributedString *result = [self parse:@"**_x_**"];
    XCTAssertEqualObjects(result.string, @"_x_");
    XCTAssertTrue(NSEqualRanges([self rangeOfAttribute:kStrongMarker inString:result], NSMakeRange(0, 3)));
    XCTAssertFalse([self string:result hasAttribute:kEmMarker]);
}

- (void)testBoldLabelBeforeFileName_shouldBeBoldAndKeepFileName {
    NSAttributedString *result = [self parse:@"**Reason**\nFile 01_tbc_products.csv not found"];
    XCTAssertEqualObjects(result.string, @"Reason\nFile 01_tbc_products.csv not found");
    XCTAssertTrue(NSEqualRanges([self rangeOfAttribute:kStrongMarker inString:result], NSMakeRange(0, 6)));
    XCTAssertFalse([self string:result hasAttribute:kEmMarker]);
}

#pragma mark - Links

- (void)testLinkWithUnderscoresInURL_shouldKeepURL {
    // Regression guard (links are taken out before emphasis runs).
    NSAttributedString *result = [self parse:@"[a](https://x.com/a_b_c)"];
    XCTAssertEqualObjects(result.string, @"a");
    id link = [result attribute:@"CustomLinkAttributeName" atIndex:0 effectiveRange:NULL];
    XCTAssertEqualObjects([link description], @"https://x.com/a_b_c");
}

@end
