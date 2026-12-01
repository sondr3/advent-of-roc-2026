import Puzzle
import pf.Stdout
import pf.Utc

AoC(input, parse_err, puzzle_err) := {
	parser : Str -> Try(input, parse_err)
	part1 : input -> Try(Puzzle.Answer, puzzle_err)
	part2 : input -> Try(Puzzle.Answer, puzzle_err)
}.{
	solve! = |{ parser, part1, part2 }, year, day| {
		_ = Stdout.line!("Answers for ${U64.to_str(year)}, day ${U8.to_str(day)}")
		puzzles = Puzzle.read!(year, day)?
		for puzzle in puzzles {
			parsed = parser(puzzle.input)?

			p1 = "  Part 1 in ${puzzle.name ?? ""}"
			_ = match solve_part!(puzzle.p1, parsed, part1)? {
				(Correct, dur) => Stdout.line!("${p1} is CORRECT :D (took ${I128.to_str(dur)}ms)")
				(Wrong, _) => Stdout.line!("${p1} is wrong :(")
				(Unanswered, _) => Stdout.line!("${p1} is as of yet unanswered")
			}

			p2 = "  Part 2 in ${puzzle.name ?? ""}"
			_ = match solve_part!(puzzle.p2, parsed, part2)? {
				(Correct, dur) => Stdout.line!("${p2} is CORRECT :D (took ${I128.to_str(dur)}ms)")
				(Wrong, _) => Stdout.line!("${p2} is wrong :(")
				(Unanswered, _) => Stdout.line!("${p2} is as of yet unanswered")
			}
		}
		Ok({})
	}
}

solve_part! = |answer, input, part| {
	start = Utc.now!()
	found = match answer {
		Unanswered => Unanswered
		NilAnswer => Unanswered
		val => if part(input)? == val Correct else Wrong
	}
	end = Utc.now!()

	dur = end.to_millis_since_epoch() - start.to_millis_since_epoch()
	Ok((found, dur))
}