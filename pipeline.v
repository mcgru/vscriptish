module vscriptish

import os

// ============================================================================
// Pipeline Creation and Execution
// ============================================================================

// pipe creates a new pipeline with the given commands
pub fn pipe(commands []Command) Pipeline {
	return Pipeline{
		commands: commands
		state: PipelineState{
			stdin:    ''
			stdout:   ''
			stderr:   ''
			status:   0
			err:      ''
		}
	}
}

// exec executes all commands in the pipeline sequentially
pub fn (p Pipeline) exec() Pipeline {
	mut current_state := p.state

	for cmd in p.commands {
		// Stop on explicit errors (err set with non-zero status from return_code)
		// Continue on non-zero status without err (e.g., grep not finding matches)
		if current_state.err != '' && current_state.status != 0 {
			break
		}
		cmd_result := cmd(current_state)
		current_state = PipelineState{
			stdin:  current_state.stdin
			stdout: cmd_result.stdout
			stderr: cmd_result.stderr
			status: cmd_result.status
			err:    cmd_result.err
		}
	}

	// Apply redirects and file operations
	final_stdout := if p.stdout_to_devnull { '' } else { current_state.stdout }
	final_stderr := if p.stderr_to_devnull { '' } else { current_state.stderr }

	mut out_stdout := final_stdout
	mut out_stderr := final_stderr

	if p.stderr_to_stdout {
		out_stdout = final_stdout + final_stderr
		out_stderr = ''
	}
	if p.stdout_to_stderr {
		out_stderr = final_stderr + final_stdout
		out_stdout = ''
	}

	if p.overwrite_file != '' {
		os.write_file(p.overwrite_file, out_stdout) or {}
	}
	if p.append_to_file != '' {
		// Append to file - read existing content and write combined
		existing := os.read_file(p.append_to_file) or { '' }
		os.write_file(p.append_to_file, existing + out_stdout) or {}
	}

	return Pipeline{
		state: PipelineState{
			stdin:  current_state.stdin
			stdout: out_stdout
			stderr: out_stderr
			status: current_state.status
			err:    current_state.err
		}
		commands:          p.commands
		stdout_to_devnull: p.stdout_to_devnull
		stderr_to_devnull: p.stderr_to_devnull
		stderr_to_stdout:  p.stderr_to_stdout
		stdout_to_stderr:  p.stdout_to_stderr
		append_to_file:    p.append_to_file
		overwrite_file:    p.overwrite_file
	}
}

// exec_pipeline is a convenience function for throwaway pipelines
pub fn exec_pipeline(commands []Command) Pipeline {
	p := pipe(commands)
	return p.exec()
}

// exec_list executes commands sequentially
pub fn exec_list(commands []Command) Pipeline {
	p := Pipeline{
		commands: commands
		state: PipelineState{
			status: 0
		}
	}
	return p.exec()
}

// new_list creates a list for reuse
pub fn new_list(commands []Command) fn ([]string) Pipeline {
	return fn [commands] (args []string) Pipeline {
		p := Pipeline{
			commands: commands
			state: PipelineState{
				status: 0
			}
		}
		return p.exec()
	}
}
