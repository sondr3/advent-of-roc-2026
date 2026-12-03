app [main!] { parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/7.0.0/AQYo9jyEyvvZDqbburZzjF2v1H2Ei1PSsipXYeQypWyh.tar.zst", pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.OsStr
import pf.Stdout
import Day01
import Day02
import Day03

solutions = [Day01.solution, Day02.solution, Day03.solution]

main! : List(OsStr) => Try({}, _)
main! = |args| {
	match args.map(OsStr.display) {
		["all"] => {
			for day in solutions {
				day().solve!(All)?
			}
			Ok({})
		}
		["2026", num] => {
			match solutions.get(U64.from_str(num)? - 1) {
				Ok(day) => day().solve!(All)
				_ => Ok({})
			}
		}
		["2026", num, puzzle] => {
			match solutions.get(U64.from_str(num)? - 1) {
				Ok(day) => day().solve!(Single(U64.from_str(puzzle)?))
				_ => Ok({})
			}
		}
		_ => Ok({})
	}
}
