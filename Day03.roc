import AoC
import Puzzle

Map : Dict((U64, U64), [Tree, Ground])

gridifier = |(x, y), arr| match arr {
	[] => []
	['\n', .. as rest] => gridifier((0, y + 1), rest)
	[elem, .. as rest] => List.append(gridifier((x + 1, y), rest), ((x, y), if (elem == '#') Tree else Ground))
}

gridify = |input| gridifier((0, 0), Str.to_utf8(input)) |> List.rev |> Dict.from_list

parser = |input| Ok(gridify(input))

has_box : (U64, U64), U64, Map -> Bool
has_box = |(x, y), n, map| {
	map.get((x + n, y)) == Ok(Tree) and map.get((x, y + n)) == Ok(Tree) and map.get((x + n, y + n)) == Ok(Tree)
}

part1 : Map -> Try(Puzzle.Answer, _)
part1 = |map| {
	max = match map.keys().map(|(x, _)| x).max() {
		Ok(m) => m
		_ => crash "fuck you"
	}
	trees = map.keep_if(|(_, n)| n == Tree) |> Dict.to_list
	ns = List.from_iter(1.U64.to(max))
	fu = List.map(trees, |t| (t, ns))
	ans = List.map(fu, |((pos, _), xs)| xs.map(|x| has_box(pos, x, map))).join().keep_if(|n| n).len()
	Ok(IntAnswer(ans))
}

part2 = |_| crash "wtf"

Day03 := {}.{
	solve! = |filter| AoC.{ parser, part1, part2 }.solve!(2026, 3, filter)
}
