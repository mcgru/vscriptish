module vscriptish

import os

// ============================================================================
// Builtins (file operations)
// ============================================================================

// chmod_cmd changes permissions
pub fn chmod_cmd(path string, mode string) Command {
	return fn [path, mode] (state PipelineState) CommandResult {
		result := os.execute('chmod ${mode} ${path}')
		return CommandResult{
			status: result.exit_code
		}
	}
}

// mkdir_cmd creates directory
pub fn mkdir_cmd(path string, mode string) Command {
	return fn [path] (state PipelineState) CommandResult {
		os.mkdir_all(path) or {
			return CommandResult{
				status: 1
				err:   'mkdir failed: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// mkdir_default creates directory with default mode
pub fn mkdir_default(path string) Command {
	return mkdir_cmd(path, '0755')
}

// rm_file deletes file
pub fn rm_file(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		os.rm(path) or {
			return CommandResult{
				status: 1
				err:   'rm failed: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// rm_dir deletes empty directory
pub fn rm_dir(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		os.rmdir(path) or {
			return CommandResult{
				status: 1
				err:   'rmdir failed: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// touch creates/updates file
pub fn touch(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		// Create empty file or update timestamp
		os.write_file(path, '') or {
			return CommandResult{
				status: 1
				err:   'touch failed: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// truncate_file empties file
pub fn truncate_file(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		os.write_file(path, '') or {
			return CommandResult{
				status: 1
				err:   'truncate failed: ${path}'
			}
		}
		return CommandResult{
			status: 0
		}
	}
}

// test_filepath_exists checks if exists (returns status code, no err)
pub fn test_filepath_exists(path string) Command {
	return fn [path] (state PipelineState) CommandResult {
		if os.exists(path) {
			return CommandResult{
				stdout: path + '\n'
				status: 0
				err:    ''
			}
		}
		return CommandResult{
			stdout: ''
			status: 1
			err:    ''  // Don't set err - allow or/and to handle it
		}
	}
}

// test_empty tests if empty
pub fn test_empty(input string) Command {
	return fn [input] (state PipelineState) CommandResult {
		if input == '' || state.stdout.trim_space() == '' {
			return CommandResult{
				status: 0
			}
		}
		return CommandResult{
			status: 1
		}
	}
}

// test_not_empty tests if not empty
pub fn test_not_empty(input string) Command {
	return fn [input] (state PipelineState) CommandResult {
		if input != '' && state.stdout.trim_space() != '' {
			return CommandResult{
				status: 0
			}
		}
		return CommandResult{
			status: 1
		}
	}
}

// xargs_test_filepath_exists tests if files exist from input
pub fn xargs_test_filepath_exists() Command {
	return fn (state PipelineState) CommandResult {
		mut result := []string{}
		for path in state.stdout.split('\n').filter(it != '') {
			if os.exists(path) {
				result << path
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// xargs_rm_file removes files from input
pub fn xargs_rm_file() Command {
	return fn (state PipelineState) CommandResult {
		for path in state.stdout.split('\n').filter(it != '') {
			os.rm(path) or {
				return CommandResult{
					status: 1
					err:   'rm failed: ${path}'
				}
			}
		}
		return CommandResult{
			status: 0
		}
	}
}
