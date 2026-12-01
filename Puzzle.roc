import pf.OsStr
import pf.Stdout
import pf.Path
import parser.Parser

pad_day : U8 -> Str
pad_day = |d| match d {
	s if s > 0 and s <= 9 => "0${U8.to_str(s)}"
	_ => U8.to_str(d)
}

expect pad_day(6) == "06"
expect pad_day(12) == "12"

Puzzle := {
 name : Try(Str, [None]), comment : Try(Str, [None]), p1 : Answer, p2 : Answer, input : Str 
}.{
	Answer : [Unanswered, NilAnswer, IntAnswer(U64)]

	read! : U64, U8 => Try(List(Puzzle), _)
	read! = |year, day| {
		input : Path
		input = "inputs/${U64.to_str(year)}/day${pad_day(day)}.aoc"
		content = input.read_utf8!()?
		(parse_puzzles).parse_str(content)
	}

	is_eq : _
}

is_whitespace = |n| n == ' ' or n == '\t'

skip_ws = |parser| Parser.const(|n| n)
	.skip(Parser.chomp_while(is_whitespace))
	.keep(parser)
	.skip(Parser.chomp_while(is_whitespace))

parse_key = Parser.Utf8.codeunit_satisfies(|n| (n >= 'a' and n <= 'z') or (n >= '1' and n <= '9') or n == '_')
	.one_or_more()
	.map(Str.from_utf8_lossy)

parse_answer : Parser(Parser.Utf8.Bytes, Answer, _)
parse_answer = Parser.one_of([Parser.Utf8.digits({}).map(|n| IntAnswer(n)), Parser.Utf8.string("nil").map(|_| NilAnswer), Parser.const(Unanswered)])

expect (parse_answer).parse_str("2") == Ok(IntAnswer(2))
expect (parse_answer).parse_str("nil") == Ok(NilAnswer)
expect (parse_answer).parse_str("") == Ok(Unanswered)
expect (parse_answer).parse_str("wrong").is_err()

parse_text = Parser.chomp_while(|b| b != '"')
	.map(Str.from_utf8_lossy)
	.between(Parser.Utf8.codeunit('"'), Parser.Utf8.codeunit('"'))

expect (parse_text).parse_str("\"quote\"") == Ok("quote")

parse_value = Parser.alt(Parser.const(|n| QuotedText(n)).keep(parse_text), Parser.const(|n| AnAnswer(n)).keep(parse_answer))

parse_entry = Parser.const(|k| |v| { key: k, value: v })
	.keep(parse_key)
	.skip(skip_ws(Parser.Utf8.codeunit('=')))
	.keep(parse_value)

parse_entries = parse_entry.sep_by_one_or_more(skip_ws(Parser.Utf8.codeunit(',')))

expect (parse_entries).parse_str("p1 = 2, p2 = 3") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(2)) }, { key: "p2", value: AnAnswer(IntAnswer(3)) }])
expect (parse_entries).parse_str("p1 = 123, p2 = 456") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(123)) }, { key: "p2", value: AnAnswer(IntAnswer(456)) }])
expect (parse_entries).parse_str("p1 =123, p2= 456") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(123)) }, { key: "p2", value: AnAnswer(IntAnswer(456)) }])
expect (parse_entries).parse_str("p1=5360891,p2=0") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(5360891)) }, { key: "p2", value: AnAnswer(IntAnswer(0)) }])
expect (parse_entries).parse_str("p1=9876") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(9876)) }])
expect (parse_entries).parse_str("p2=5432") == Ok([{ key: "p2", value: AnAnswer(IntAnswer(5432)) }])
expect (parse_entries).parse_str("p1=nil") == Ok([{ key: "p1", value: AnAnswer(NilAnswer) }])
expect (parse_entries).parse_str("p1= 123, p2 =nil") == Ok([{ key: "p1", value: AnAnswer(IntAnswer(123)) }, { key: "p2", value: AnAnswer(NilAnswer) }])

expect (parse_entries).parse_str("name=\"name\", p1=nil") == Ok([{ key: "name", value: QuotedText("name") }, { key: "p1", value: AnAnswer(NilAnswer) }])
expect (parse_entries).parse_str("name =   \"opa\" ,p2=5432") == Ok([{ key: "name", value: QuotedText("opa") }, { key: "p2", value: AnAnswer(IntAnswer(5432)) }])

body_len : List(U8) -> U64
body_len = |input| {
	Str.from_utf8_lossy(input).split_on("\n").keep_until(
		|n| match n.to_utf8() {
			['#', '{', ..] => True
			_ => False
		},
	)
		|> List.intersperse("\n")
		|> List.fold("", Str.concat)
		|> Str.to_utf8
		|> List.len
}

expect {
	input =
		\\1 2 3
		\\4 5 6
		\\#{name=foo}
	res = body_len(Str.to_utf8(input))
	res == 11
}

get_text = |vals, k| match vals.keep_if(|{ key, .. }| key == k) {
	[{ value: QuotedText(val), .. }] => Ok(val)
	_ => Err(None)
}

get_answer = |vals, k| match vals.keep_if(|{ key, .. }| key == k) {
	[{ value: AnAnswer(ans), .. }] => ans
	_ => Unanswered
}

parse_body = Parser.custom(
	|input| {
		len = body_len(input)
		Ok({ value: Str.from_utf8_lossy(input.take_first(len)).trim(), rest: input.drop_first(len) })
	},
)

parse_puzzle : Parser(Parser.Utf8.Bytes, Puzzle, _)
parse_puzzle = Parser.const(|vals| |body| { name: get_text(vals, "name"), comment: get_text(vals, "comment"), p1: get_answer(vals, "p1"), p2: get_answer(vals, "p2"), input: body })
	.skip(Parser.Utf8.codeunit('#'))
	.keep(parse_entries.between(Parser.Utf8.codeunit('{'), Parser.Utf8.codeunit('}')))
	.skip(Parser.Utf8.codeunit('\n'))
	.keep(parse_body)
	.skip(Parser.maybe(Parser.Utf8.codeunit('\n')))

parse_puzzles : Parser(Parser.Utf8.Bytes, List(Puzzle), _)
parse_puzzles = parse_puzzle.one_or_more()

expect {
	result = (parse_puzzles).parse_str("#{name=\"wut\"}\n1 2 3\n4 5 6\n#{p1 = 123, p2 = 456}\n....#\n#....")
	result == Ok([
		{ name: Ok("wut"), comment: Err(None), p1: Unanswered, p2: Unanswered, input: "1 2 3\n4 5 6" },
		{ name: Err(None), comment: Err(None), p1: IntAnswer(123), p2: IntAnswer(456), input: "....#\n#...." }
	])
}
