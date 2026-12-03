import AoC

parser = |str| List.map_try(str.trim().split_on("\n"), |n| U64.from_str(n))?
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

part1 = |vals| Ok(IntAnswer(part(vals, List.sort_by_reversed)))

part2 = |vals| Ok(IntAnswer(part(vals, List.sort_by)))

Day01 := {}.{
	solve! = |filter| AoC.{ parser, part1, part2 }.solve!(2026, 1, filter)
}
