import AoC

pattern = Str.to_utf8("roygbv")

parser = |str| Ok(Str.to_utf8(str))

next = |ins, needle| match ins {
	[head, .. as rest] if head == needle => (rest.append(head).find_first_index(|i| i == needle) ?? 0) + 1
	_ => ins.find_first_index(|i| i == needle) ?? 0
}

move = |ins, ops, n, order| match order(ins, ops) {
	[] => n
	[needle, .. as rest] => {
		cnt = next(ins, needle)
		move(ins.drop_first(cnt).concat(pattern), rest, n + cnt, order)
	}
}

solve = |input, order| Ok(IntAnswer(move(pattern.concat(pattern), input, 0, order)))

part1 = |input| solve(input, |_, ops| ops)

part2 = |input| solve(input, |ins, ops| ops.sort_by_reversed(|o| next(ins, o)))

Day02 := {}.{
	solve! = |filter| AoC.{ parser, part1, part2 }.solve!(2026, 2, filter)
}
