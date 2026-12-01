app [main!] { pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import "input.txt" as input : Str

import pf.OsStr
import pf.Stdout

main! : List(OsStr) => Try({}, _)
main! = |_| {
	vals = List.map_try(input.trim().split_on("\n"), |n| U64.from_str(n))?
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

	part1 =
		vals.sort_by_reversed(|(_, v)| v)
			|> List.map(|(k, _)| k)
			|> List.take_first(3)
			.fold(1, U64.times)

	part2 = vals.sort_by(|(_, v)| v)
			|> List.map(|(k, _)| k)
			|> List.take_first(3)
			.fold(1, U64.times)

	_ = Stdout.line!("Part 1: ${U64.to_str(part1)}")
	Stdout.line!("Part 2: ${U64.to_str(part2)}")
}
