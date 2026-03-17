module vscriptish

import os

// ============================================================================
// Sources (create content)
// ============================================================================

// cat_file reads file contents
pub fn cat_file(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		content := os.read_file(path) or {
			return CommandResult{
				status: 1
				err:   'cannot read file: ${path}'
			}
		}
		return CommandResult{
			stdout: content
			status: 0
		}
	}
}

// cat reads from stdin
pub fn cat() Command {
	return fn (state PipelineState) CommandResult {
		return CommandResult{
			stdout: state.stdin
			status: 0
		}
	}
}

// echo writes string to stdout
pub fn echo(text string) Command {
	return fn [text] (state PipelineState) CommandResult {
		return CommandResult{
			stdout: text
			status: 0
		}
	}
}

// echo_slice writes array lines to stdout
pub fn echo_slice(lines []string) Command {
	return fn [lines] (state PipelineState) CommandResult {
		return CommandResult{
			stdout: lines.join('\n') + '\n'
			status: 0
		}
	}
}

// exec_cmd runs external command
pub fn exec_cmd(cmdline string) Command {
	return fn [cmdline] (state PipelineState) CommandResult {
		result := os.execute(cmdline)

		return CommandResult{
			stdout: result.output
			stderr: ''
			status: result.exit_code
		}
	}
}

// list_files lists matching files
pub fn list_files(pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		files := os.ls(pattern) or {
			return CommandResult{
				status: 1
				err:   'cannot list files: ${pattern}'
			}
		}
		return CommandResult{
			stdout: files.join('\n') + '\n'
			status: 0
		}
	}
}

// mk_temp_file creates a temp file
pub fn mk_temp_file(dir string, pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		temp_dir := os.temp_dir()
		path := '${temp_dir}/${pattern}'
		// Create empty file
		os.write_file(path, '') or {
			return CommandResult{
				status: 1
				err:   'cannot create temp file'
			}
		}
		return CommandResult{
			stdout: path
			status: 0
		}
	}
}

// which finds command in PATH
pub fn which(command string) Command {
	return fn [command] (state PipelineState) CommandResult {
		paths := os.getenv('PATH').split(':')
		for path in paths {
			full_path := '${path}/${command}'
			if os.is_executable(full_path) {
				return CommandResult{
					stdout: full_path
					status: 0
				}
			}
		}
		return CommandResult{
			status: 1
			err:   'command not found: ${command}'
		}
	}
}
