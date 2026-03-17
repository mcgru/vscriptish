module vscriptish

import regex
import os

// ============================================================================
// Filters (transform content)
// ============================================================================

// count_lines counts lines
pub fn count_lines() Command {
	return fn (state PipelineState) CommandResult {
		lines := state.stdout.split('\n').filter(it != '')
		return CommandResult{
			stdout: '${lines.len}\n'
			status: 0
		}
	}
}

// count_words counts words
pub fn count_words() Command {
	return fn (state PipelineState) CommandResult {
		words := state.stdout.split_any(' \t\n').filter(it != '')
		return CommandResult{
			stdout: '${words.len}\n'
			status: 0
		}
	}
}

// cut_fields extracts fields (like cut)
pub fn cut_fields(spec string, delimiter string) Command {
	return fn [spec, delimiter] (state PipelineState) CommandResult {
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			fields := line.split(delimiter)
			// Simple spec parsing (e.g., "1", "1-3", "2-")
			idx := spec.parse_int(10, 64) or { 0 }
			if idx >= 1 {
				field_idx := idx - 1
				if field_idx >= 0 && field_idx < fields.len {
					result << fields[field_idx]
				}
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// cut_fields_tab extracts fields with tab delimiter
pub fn cut_fields_tab(spec string) Command {
	return cut_fields(spec, '\t')
}

// drop_empty_lines removes blank lines
pub fn drop_empty_lines() Command {
	return fn (state PipelineState) CommandResult {
		lines := state.stdout.split('\n').filter(it != '')
		return CommandResult{
			stdout: lines.join('\n') + '\n'
			status: 0
		}
	}
}

// grep keeps matching lines (simple substring match)
pub fn grep(pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			if line.contains(pattern) {
				result << line
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// grep_r keeps matching lines (full regex support)
pub fn grep_r(pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		re := regex.regex_opt(pattern) or {
			return CommandResult{
				status: 1
				err:   'invalid regex: ${pattern}'
			}
		}
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			match_result, _ := re.match_string(line)
			if match_result >= 0 {
				result << line
			}
		}
		unsafe { re.free() }
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// grep_v removes matching lines (simple substring match)
pub fn grep_v(pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			if !line.contains(pattern) {
				result << line
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// grep_r_v removes matching lines (full regex support)
pub fn grep_r_v(pattern string) Command {
	return fn [pattern] (state PipelineState) CommandResult {
		re := regex.regex_opt(pattern) or {
			return CommandResult{
				status: 1
				err:   'invalid regex: ${pattern}'
			}
		}
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			match_result, _ := re.match_string(line)
			if match_result < 0 {
				result << line
			}
		}
		unsafe { re.free() }
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// head returns first N lines
pub fn head(n int) Command {
	return fn [n] (state PipelineState) CommandResult {
		mut lines := state.stdout.split('\n').filter(it != '')
		mut end := n
		if end > lines.len {
			end = lines.len
		}
		lines = lines[..end].clone()
		return CommandResult{
			stdout: lines.join('\n') + '\n'
			status: 0
		}
	}
}

// tail returns last N lines
pub fn tail(n int) Command {
	return fn [n] (state PipelineState) CommandResult {
		mut lines := state.stdout.split('\n').filter(it != '')
		mut start := 0
		if n < lines.len {
			start = lines.len - n
		}
		lines = lines[start..].clone()
		return CommandResult{
			stdout: lines.join('\n') + '\n'
			status: 0
		}
	}
}

// sort sorts lines ascending
pub fn sort() Command {
	return fn (state PipelineState) CommandResult {
		mut lines := state.stdout.split('\n').filter(it != '')
		lines.sort()
		return CommandResult{
			stdout: lines.join('\n') + '\n'
			status: 0
		}
	}
}

// rsort sorts lines descending
pub fn rsort() Command {
	return fn (state PipelineState) CommandResult {
		mut lines := state.stdout.split('\n').filter(it != '')
		lines.sort()
		// Manual reverse since array.reverse() may not work in all V versions
		mut reversed := []string{cap: lines.len}
		mut i := lines.len - 1
		for i >= 0 {
			reversed << lines[i]
			i--
		}
		return CommandResult{
			stdout: reversed.join('\n') + '\n'
			status: 0
		}
	}
}

// uniq removes duplicates
pub fn uniq() Command {
	return fn (state PipelineState) CommandResult {
		mut seen := map[string]bool{}
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		for line in lines {
			if line !in seen {
				seen[line] = true
				result << line
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// translate_chars translates characters (tr-like functionality)
// Usage: translate_chars('abc', 'xyz') - translates a->x, b->y, c->z
pub fn translate_chars(old_str string, new_str string) Command {
	return fn [old_str, new_str] (state PipelineState) CommandResult {
		mut result := state.stdout
		old_chars := old_str.split('')
		new_chars := new_str.split('')
		for i, ch in old_chars {
			if i < new_chars.len {
				result = result.replace(ch, new_chars[i])
			} else {
				result = result.replace(ch, '')
			}
		}
		return CommandResult{
			stdout: result
			status: 0
		}
	}
}

// tr translates characters with variadic arguments (GNU tr-like)
// Usage: tr('a-z', 'A-Z') or tr('abc', 'xyz', '-d') for delete
pub fn tr(old_str string, new_str string, flags ...string) Command {
	return fn [old_str, new_str, flags] (state PipelineState) CommandResult {
		mut result := state.stdout
		old_chars := old_str.split('')
		new_chars := new_str.split('')
		
		// Check for delete flag
		is_delete := flags.contains('-d') || flags.contains('d')
		is_squeeze := flags.contains('-s') || flags.contains('s')
		
		if is_delete {
			// Delete characters in old_str
			for ch in old_chars {
				result = result.replace(ch, '')
			}
		} else {
			// Translate characters
			for i, ch in old_chars {
				if i < new_chars.len {
					result = result.replace(ch, new_chars[i])
				} else {
					result = result.replace(ch, '')
				}
			}
		}
		
		// Squeeze repeated characters
		if is_squeeze {
			mut squeezed := []string{}
			lines := result.split('\n')
			for line in lines {
				mut prev := ''
				mut new_line := ''
				for ch in line.split('') {
					if ch != prev {
						new_line += ch
					}
					prev = ch
				}
				squeezed << new_line
			}
			result = squeezed.join('\n')
		}
		
		return CommandResult{
			stdout: result
			status: 0
		}
	}
}

// trim_whitespace trims line whitespace
pub fn trim_whitespace() Command {
	return fn (state PipelineState) CommandResult {
		mut result := []string{}
		for line in state.stdout.split('\n') {
			result << line.trim_space()
		}
		return CommandResult{
			stdout: result.join('\n')
			status: 0
		}
	}
}

// strip_extension removes file extensions
pub fn strip_extension() Command {
	return fn (state PipelineState) CommandResult {
		mut result := []string{}
		for line in state.stdout.split('\n').filter(it != '') {
			if line.contains('.') {
				parts := line.split('.')
				if parts.len > 1 {
					result << parts[..parts.len - 1].join('.')
				} else {
					result << line
				}
			} else {
				result << line
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// swap_extensions swaps file extensions
pub fn swap_extensions(old_ext string, new_ext string) Command {
	return fn [old_ext, new_ext] (state PipelineState) CommandResult {
		mut result := []string{}
		for line in state.stdout.split('\n').filter(it != '') {
			if line.ends_with(old_ext) {
				result << line[..line.len - old_ext.len] + new_ext
			} else {
				result << line
			}
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// basename returns basename of files
pub fn basename() Command {
	return fn (state PipelineState) CommandResult {
		mut result := []string{}
		for line in state.stdout.split('\n').filter(it != '') {
			result << os.base(line)
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// dirname returns dirname of files
pub fn dirname() Command {
	return fn (state PipelineState) CommandResult {
		mut result := []string{}
		for line in state.stdout.split('\n').filter(it != '') {
			result << os.dir(line)
		}
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// run_pipeline runs another pipeline with the current stdout as input
pub fn run_pipeline(other Pipeline) Command {
	return fn [other] (state PipelineState) CommandResult {
		// Create new pipeline with stdin from previous command's stdout
		new_other := Pipeline{
			state: PipelineState{
				stdin:  state.stdout
				stdout: state.stdout  // Pass stdout as initial content
				stderr: other.state.stderr
				status: other.state.status
				err:    other.state.err
			}
			commands:          other.commands
			stdout_to_devnull: other.stdout_to_devnull
			stderr_to_devnull: other.stderr_to_devnull
			stderr_to_stdout:  other.stderr_to_stdout
			stdout_to_stderr:  other.stdout_to_stderr
			append_to_file:    other.append_to_file
			overwrite_file:    other.overwrite_file
		}
		executed := new_other.exec()
		return CommandResult{
			stdout: executed.state.stdout
			stderr: executed.state.stderr
			status: executed.state.status
			err:    executed.state.err
		}
	}
}

// run_pipeline_with_input runs another pipeline, filtering input through it
pub fn run_pipeline_with_input(other Pipeline) Command {
	return fn [other] (state PipelineState) CommandResult {
		// Split input into lines and filter through the sub-pipeline
		input_lines := state.stdout.split('\n').filter(it != '')
		mut output_lines := []string{}
		
		for line in input_lines {
			sub_pipeline := pipe(other.commands)
			sub_result := sub_pipeline.exec()
			// Filter lines that match the sub-pipeline output
			sub_lines := sub_result.state.stdout.split('\n').filter(it != '')
			for sub_line in sub_lines {
				if sub_line.contains(line) || line.contains(sub_line) {
					output_lines << sub_line
				}
			}
		}
		
		return CommandResult{
			stdout: output_lines.join('\n') + '\n'
			status: 0
		}
	}
}
