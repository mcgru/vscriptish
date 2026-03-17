module vscriptish

import os

// ============================================================================
// Sinks (output content)
// ============================================================================

// to_stdout writes to os.Stdout
pub fn to_stdout() Command {
	return fn (state PipelineState) CommandResult {
		print(state.stdout)
		return CommandResult{
			status: 0
		}
	}
}

// to_stderr writes to os.Stderr
pub fn to_stderr() Command {
	return fn (state PipelineState) CommandResult {
		eprint(state.stderr)
		return CommandResult{
			status: 0
		}
	}
}

// write_to_file writes to file (overwrite)
pub fn write_to_file(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		os.write_file(path, state.stdout) or {
			return CommandResult{
				status: 1
				err:   'cannot write to file: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// append_to_file_cmd appends to file
pub fn append_to_file_cmd(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		existing := os.read_file(path) or { '' }
		os.write_file(path, existing + state.stdout) or {
			return CommandResult{
				status: 1
				err:   'cannot append to file: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// exit_with_code returns a status code (use carefully)
pub fn exit_with_code(code int) Command {
	return fn [code] (state PipelineState) CommandResult {
		return CommandResult{
			status: code
		}
	}
}

// return_code ends pipeline with status (sets err to signal pipeline stop)
pub fn return_code(code int) Command {
	return fn [code] (state PipelineState) CommandResult {
		return CommandResult{
			stdout: state.stdout
			stderr: state.stderr
			status: code
			err:    if code != 0 { 'pipeline stopped with code ${code}' } else { '' }
		}
	}
}
