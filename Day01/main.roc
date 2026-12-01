app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import "example.txt" as example : Str
import "input.txt" as input : Str

import pf.OsStr
import pf.Stdout

parse = |str| List.map_try(str.trim().split_on("\n"), |n| U64.from_str(n))?
	|> List.sort
	|> List.fold(
		Dict.empty(),
		|acc, n| acc.update(
			n,
			|x| match x {
				Err(Missing) => Ok(1.U8)
				Ok(val) => Ok(val + 1)
			},
		),
	)
	|> Dict.to_list
	|> Ok

part = |vals, sort| sort(vals, |(_, v)| v)
	|> List.map(|(k, _)| k)
	|> List.take_first(3)
	.fold(1, U64.times)

part1 = |vals| part(vals, List.sort_by_reversed)

expect {
	vals = parse(example)?
	part1(vals) == 186276
}

expect {
	vals = parse(input)?
	part1(vals) == 289762200
}

part2 = |vals| part(vals, List.sort_by)

expect {
	vals = parse(example)?
	part2(vals) == 193050
}

expect {
	vals = parse(input)?
	part2(vals) == 67156852
}

main! : List(OsStr) => Try({}, _)
main! = |_| {
	vals = parse(input)?
	_ = Stdout.line!("Part 1: ${U64.to_str(part1(vals))}")
	Stdout.line!("Part 2: ${U64.to_str(part2(vals))}")
}
