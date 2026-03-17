module vscriptish

// ============================================================================
// Captures (result capture methods)
// ============================================================================

// string returns stdout as string
pub fn (p Pipeline) string() string {
	return p.state.stdout
}

// trimmed_string returns stdout as trimmed string
pub fn (p Pipeline) trimmed_string() string {
	return p.state.stdout.trim_space()
}

// strings returns stdout split into lines
pub fn (p Pipeline) strings() []string {
	if p.state.stdout == '' {
		return []string{}
	}
	return p.state.stdout.split('\n').filter(it != '')
}

// parse_int returns stdout as integer
pub fn (p Pipeline) parse_int() ?int {
	s := p.state.stdout.trim_space()
	v := s.parse_int(10, 64) or { return none }
	return ?int(v)
}

// bytes returns stdout as byte slice
pub fn (p Pipeline) bytes() []u8 {
	return p.state.stdout.bytes()
}

// okay returns true if status code is 0
pub fn (p Pipeline) okay() bool {
	return p.state.status == 0
}

// error_msg returns the error value
pub fn (p Pipeline) error_msg() string {
	return p.state.err
}

// status_code returns the status code
pub fn (p Pipeline) status_code() StatusCode {
	return p.state.status
}
