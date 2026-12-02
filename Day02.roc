import AoC

pattern = Str.to_utf8("roygbv")

parser = |str| Ok(Str.to_utf8(str))

part1_rec : List(U8), List(U8), U64 -> U64
part1_rec = |ins, ops, n| {
	needle = match List.first(ops) {
		Ok(val) => val
		_ => return n
	}
	cnt = match ins {
		[head, .. as rest] if head == needle => (rest.append(head).find_first_index(|i| i == needle) ?? 0) + 1
		_ => ins.find_first_index(|i| i == needle) ?? 0
}
	part1_rec(ins.drop_first(cnt).concat(pattern), List.drop_first(ops, 1), n + cnt)	
}

part1 = |input| {
	Ok(IntAnswer(part1_rec(pattern.concat(pattern), input, 0)))
}

part2 = |_| crash "part 2"

Day02 := {}.{
	solve! = || AoC.{ parser, part1, part2 }.solve!(2026, 2)
}
