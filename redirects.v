module vscriptish

import os

// ============================================================================
// Redirects (I/O redirection)
// ============================================================================

// with_redirect_stdout_to_devnull discards stdout
pub fn with_redirect_stdout_to_devnull(p Pipeline) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  true
		stderr_to_devnull:  p.stderr_to_devnull
		stderr_to_stdout:   p.stderr_to_stdout
		stdout_to_stderr:   p.stdout_to_stderr
		append_to_file:     p.append_to_file
		overwrite_file:     p.overwrite_file
	}
}

// with_redirect_stderr_to_devnull discards stderr
pub fn with_redirect_stderr_to_devnull(p Pipeline) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  p.stdout_to_devnull
		stderr_to_devnull:  true
		stderr_to_stdout:   p.stderr_to_stdout
		stdout_to_stderr:   p.stdout_to_stderr
		append_to_file:     p.append_to_file
		overwrite_file:     p.overwrite_file
	}
}

// with_redirect_stderr_to_stdout redirects stderr to stdout (2>&1)
pub fn with_redirect_stderr_to_stdout(p Pipeline) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  p.stdout_to_devnull
		stderr_to_devnull:  p.stderr_to_devnull
		stderr_to_stdout:   true
		stdout_to_stderr:   p.stdout_to_stderr
		append_to_file:     p.append_to_file
		overwrite_file:     p.overwrite_file
	}
}

// with_redirect_stdout_to_stderr redirects stdout to stderr (>&2)
pub fn with_redirect_stdout_to_stderr(p Pipeline) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  p.stdout_to_devnull
		stderr_to_devnull:  p.stderr_to_devnull
		stderr_to_stdout:   p.stderr_to_stdout
		stdout_to_stderr:   true
		append_to_file:     p.append_to_file
		overwrite_file:     p.overwrite_file
	}
}

// with_append_stdout_to_file appends stdout to file
pub fn with_append_stdout_to_file(p Pipeline, file string) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  p.stdout_to_devnull
		stderr_to_devnull:  p.stderr_to_devnull
		stderr_to_stdout:   p.stderr_to_stdout
		stdout_to_stderr:   p.stdout_to_stderr
		append_to_file:     file
		overwrite_file:     p.overwrite_file
	}
}

// with_overwrite_stdout_to_file overwrites file with stdout
pub fn with_overwrite_stdout_to_file(p Pipeline, file string) Pipeline {
	return Pipeline{
		state:              p.state
		commands:           p.commands
		stdout_to_devnull:  p.stdout_to_devnull
		stderr_to_devnull:  p.stderr_to_devnull
		stderr_to_stdout:   p.stderr_to_stdout
		stdout_to_stderr:   p.stdout_to_stderr
		append_to_file:     p.append_to_file
		overwrite_file:     file
	}
}

// with_redirect applies a redirect specified as a string (bash-like syntax)
// Supported formats:
//   "2>&1"  - redirect stderr to stdout
//   ">&2"   - redirect stdout to stderr  
//   ">file" - overwrite file with stdout
//   ">>file"- append to file with stdout
//   ">/dev/null" or "2>/dev/null" - discard output
pub fn with_redirect(p Pipeline, redirect_str string) Pipeline {
	mut result := p
	
	if redirect_str == '2>&1' {
		result = with_redirect_stderr_to_stdout(result)
	} else if redirect_str == '>&2' || redirect_str == '1>&2' {
		result = with_redirect_stdout_to_stderr(result)
	} else if redirect_str == '>/dev/null' || redirect_str == '1>/dev/null' {
		result = with_redirect_stdout_to_devnull(result)
	} else if redirect_str == '2>/dev/null' {
		result = with_redirect_stderr_to_devnull(result)
	} else if redirect_str.starts_with('>>') {
		file := redirect_str[2..]
		result = with_append_stdout_to_file(result, file)
	} else if redirect_str.starts_with('>') {
		file := redirect_str[1..]
		result = with_overwrite_stdout_to_file(result, file)
	}
	
	return result
}

// attach_os_stdin reads from os.Stdin
pub fn attach_os_stdin() Command {
	return fn (state PipelineState) CommandResult {
		stdin_data := os.read_file('/dev/stdin') or { '' }
		return CommandResult{
			stdout: stdin_data
			status: 0
		}
	}
}
