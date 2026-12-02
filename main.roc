app [main!] { parser: "https://github.com/lukewilliamboswell/roc-parser/releases/download/7.0.0/AQYo9jyEyvvZDqbburZzjF2v1H2Ei1PSsipXYeQypWyh.tar.zst", pf: platform "https://github.com/roc-lang/basic-cli/releases/download/0.28.1/7brgwR8YUqfeGrkdfF1V4GPPN7DnP7ftqub9KcrTEZtr.tar.zst" }

import pf.OsStr
import pf.Stdout
import Day01
import Day02

solutions = [Day01.solve!, Day02.solve!]

main! : List(OsStr) => Try({}, _)
main! = |args| {
	match args.map(OsStr.display) {
		["all"] => {
			for day in solutions {
				day()?
			}
			Ok({})
		}
		["2026", num] => {
			match solutions.get(U64.from_str(num)? - 1) {
				Ok(day) => day()
				_ => Ok({})
			}
		}
		_ => Ok({})
	}
}
