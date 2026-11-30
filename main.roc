app [main!] { parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/7.0.0/AQYo9jyEyvvZDqbburZzjF2v1H2Ei1PSsipXYeQypWyh.tar.zst", pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.OsStr
import pf.Stdout
import parser.Parser

# parseAnswer : Parser(Parser.Utf8.Bytes, [Unanswered, NilAnswer, IntAnswer(U64)], _)
parseAnswer = {
	Parser.Utf8.codeunit('#')
}

Puzzle : { name : Try(Str, [Unnamed]) }

# is_whitespace : Parser.Utf8.Bytes -> Bool
is_whitespace = |n| n == ' ' or n == '\t'

skip_ws = |parser| Parser.const(|n| n)
	.skip(Parser.chomp_while(is_whitespace))
	.keep(parser)
	.skip(Parser.chomp_while(is_whitespace))

# parse_name : Parser(Parser.Utf8.Bytes, Try(Str, _), _)
parse_key = Parser.Utf8.codeunit_satisfies(|n| (n >= 'a' and n <= 'z') or (n >= '1' and n <= '9') or n == '_')
	.one_or_more()
	.map(Str.from_utf8_lossy)

parse_answer : Parser(Parser.Utf8.Bytes, [Unanswered, NilAnswer, IntAnswer(U64)], _)
parse_answer = Parser.one_of([Parser.Utf8.digits({}).map(|n| IntAnswer(n)), Parser.Utf8.string("nil").map(|_| NilAnswer), Parser.const(Unanswered)])

expect (parse_answer).parse_str("2") == Ok(IntAnswer(2))
expect (parse_answer).parse_str("nil") == Ok(NilAnswer)
expect (parse_answer).parse_str("") == Ok(Unanswered)
expect (parse_answer).parse_str("wrong").is_err()

parse_value = Parser.Utf8.codeunit_satisfies(|n| (n >= 'a' and n <= 'z') or (n >= '1' and n <= '9'))
	.one_or_more()
	.map(Str.from_utf8_lossy)

parse_entry = Parser.const(|n| { key: n})
	.keep(parse_key)
	.skip(skip_ws(Parser.Utf8.codeunit('=')))

puzzle : Parser(Parser.Utf8.Bytes, Puzzle, _)
puzzle = Parser.const({ name: Ok("wtf") })
	.skip(Parser.Utf8.codeunit('#'))
	.skip(Parser.Utf8.codeunit('{'))
	# .keep(parse_name)
	.skip(Parser.Utf8.codeunit('}'))

main! : List(OsStr) => Try({}, _)
main! = |_| {
	Stdout.line!("Hello, world!")
}

expect (parse_entry).parse_str("name=") == Ok({ key: "name" })
expect (parse_entry).parse_str("name    =  ") == Ok({ key: "name" })
expect (puzzle).parse_str("#{}") == Ok({ name: Ok("wtf") })
