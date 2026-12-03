import Puzzle
import Solution
import pf.Stdout
import pf.Utc

AoC(input, parse_err, puzzle_err) := { parser : Str -> Try(input, parse_err), part1 : input -> Try(Puzzle.Answer, puzzle_err), part2 : input -> Try(Puzzle.Answer, puzzle_err) }.{
	solution = |self, year, day| Solution.{
		run!: |filter| match run!(self, year, day, filter) {
			Ok({}) => Ok({})
			Err(e) => Err(Str.inspect(e))
		},
	}
}

run! = |{ parser, part1, part2 }, year, day, filter| {
	_ = Stdout.line!("Answer for ${U64.to_str(year)}, day ${U8.to_str(day)}")
	puzzles = Puzzle.read!(year, day)?
	selected = match filter {
		All => puzzles
		Single(n) => match puzzles.get(n - 1) {
			Ok(puzzle) => [puzzle]
			_ => []
		}
	}
	for puzzle in selected {
		parsed = parser(puzzle.input)?
		_ = print_part!(puzzle.name, puzzle.p1, parsed, part1, 1)
		_ = print_part!(puzzle.name, puzzle.p2, parsed, part2, 2)
	}
	Ok({})
}

get_answer = |ans| match ans {
	IntAnswer(val) => val
	_ => 0
}

print_part! = |name, answer, parsed, part, p| {
	if (answer == Unanswered) return Ok({})
	_ = Stdout.write!("> ${name ?? ""}, part ${U8.to_str(p)} ")
	match solve_part!(answer, parsed, part)? {
		(Correct(ans), dur) => Stdout.line!("correct: ${U64.to_str(ans)} (took ${I128.to_str(dur)}ms)")
		(Wrong(wrong), _) => Stdout.line!("failed: expected ${U64.to_str(get_answer(answer))} but got ${U64.to_str(wrong)}")
		(NilAnswer(ans), _) => Stdout.line!("has `nil` as answer but got ${U64.to_str(ans)}")
		(Unanswered, _) => Stdout.line!("")
	}
}

solve_part! = |answer, input, part| {
	start = Utc.now!()
	attempt = part(input)?
	found = match (attempt, answer) {
		(IntAnswer(a), IntAnswer(b)) if a == b => Correct(a)
		(IntAnswer(a), IntAnswer(b)) if a != b => Wrong(a)
		(IntAnswer(a), NilAnswer) => NilAnswer(a)
		_ => Unanswered
	}
	end = Utc.now!()

	dur = end.to_millis_since_epoch() - start.to_millis_since_epoch()
	Ok((found, dur))
}
