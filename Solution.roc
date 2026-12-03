Solution := { run! : [All, Single(U64)] => Try({}, Str) }.{
	solve! = |self, filter| match (self.run!)(filter) {
		Ok({}) => Ok({})
		Err(err) => Err(SolveFailed(err))
	}
}
