import AoC

pattern = Str.to_utf8("roygbv")

parser = |str| Ok(Str.to_utf8(str))

next = |ins, needle| match ins {
		[head, .. as rest] if head == needle => (rest.append(head).find_first_index(|i| i == needle) ?? 0) + 1
		_ => ins.find_first_index(|i| i == needle) ?? 0
}

move : List(U8), List(U8), U64 -> U64
move = |ins, ops, n| {
	needle = match List.first(ops) {
		Ok(val) => val
		_ => return n
	}
	cnt = next(ins, needle)
	move(ins.drop_first(cnt).concat(pattern), List.drop_first(ops, 1), n + cnt)	
}

part1 = |input| {
	Ok(IntAnswer(move(pattern.concat(pattern), input, 0)))
}

move2 : List(U8), List(U8) -> Try(((U8, U64), List(U8)), _)
move2 = |ins, ops| {
	res = ops.map(|o| {
		(o, next(ins, o))
	})
	|> List.sort_by_reversed(|(_, v)| v)
	# dbg res.map(|(op, cnt)| (Str.from_utf8_lossy([op]), cnt))
	Ok((res.first()?, res.map(|(k, _)| k).drop_first(1)))
}

part2_rec = |pat, ops, n| {
	if ops.is_empty() return Ok(n)
	((_, cnt), rest) = move2(pat, ops)?
	part2_rec(pat.drop_first(cnt).concat(pattern), rest, n + cnt)
}

part2 = |input| {
	Ok(IntAnswer(part2_rec(pattern.concat(pattern), input, 0)?))
}

Day02 := {}.{
	solve! = || AoC.{ parser, part1, part2 }.solve!(2026, 2)
}
