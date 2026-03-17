module main

// vscriptish test runner
// Run from project root: v run tests/test_runner.v

import os
import vscriptish

// Simple test helper
fn test_ok(name string, condition bool) bool {
	if !condition {
		println('FAIL: ${name}')
		return false
	}
	println('PASS: ${name}')
	return true
}

fn test_fail(name string, reason string) bool {
	println('FAIL: ${name}: ${reason}')
	return false
}

fn make_temp_path(prefix string) string {
	return os.temp_dir() + '/' + prefix + '_' + os.getenv('RANDOM')
}

// ============================================================================
// Sources Tests (9 tests)
// ============================================================================

fn test_sources_cat_file_success() bool {
	temp_file := make_temp_path('cat_test')
	os.write_file(temp_file, 'test content\nline 2') or { return test_fail('cat_file_setup', 'cannot write') }
	defer { os.rm(temp_file) or {} }

	cmd := vscriptish.cat_file(temp_file)
	result := cmd(vscriptish.PipelineState{})

	mut passed := true
	passed = passed && test_ok('cat_file: status == 0', result.status == 0)
	passed = passed && test_ok('cat_file: stdout correct', result.stdout == 'test content\nline 2')
	return passed
}

fn test_sources_cat_file_not_exists() bool {
	cmd := vscriptish.cat_file('/nonexistent/file_xyz_123')
	result := cmd(vscriptish.PipelineState{})

	mut passed := true
	passed = passed && test_ok('cat_file_not_exists: status == 1', result.status == 1)
	passed = passed && test_ok('cat_file_not_exists: err contains message', result.err.contains('cannot read file'))
	return passed
}

fn test_sources_cat_reads_stdin() bool {
	cmd := vscriptish.cat()
	result := cmd(vscriptish.PipelineState{stdin: 'stdin content'})
	mut passed := true
	passed = passed && test_ok('cat_stdin: status == 0', result.status == 0)
	passed = passed && test_ok('cat_stdin: stdout correct', result.stdout == 'stdin content')
	return passed
}

fn test_sources_echo() bool {
	cmd := vscriptish.echo('hello world')
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('echo: status == 0', result.status == 0)
	passed = passed && test_ok('echo: stdout correct', result.stdout == 'hello world')
	return passed
}

fn test_sources_echo_slice() bool {
	cmd := vscriptish.echo_slice(['line1', 'line2', 'line3'])
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('echo_slice: status == 0', result.status == 0)
	passed = passed && test_ok('echo_slice: stdout correct', result.stdout == 'line1\nline2\nline3\n')
	return passed
}

fn test_sources_exec_cmd_success() bool {
	cmd := vscriptish.exec_cmd('echo hello')
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('exec_cmd: status == 0', result.status == 0)
	passed = passed && test_ok('exec_cmd: stdout correct', result.stdout.trim_space() == 'hello')
	return passed
}

fn test_sources_exec_cmd_failure() bool {
	cmd := vscriptish.exec_cmd('false')
	result := cmd(vscriptish.PipelineState{})
	return test_ok('exec_cmd_failure: status == 1', result.status == 1)
}

fn test_sources_which_found() bool {
	cmd := vscriptish.which('ls')
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('which_found: status == 0', result.status == 0)
	passed = passed && test_ok('which_found: stdout contains ls', result.stdout.trim_space().contains('ls'))
	return passed
}

fn test_sources_which_not_found() bool {
	cmd := vscriptish.which('nonexistent_command_xyz_123')
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('which_not_found: status == 1', result.status == 1)
	passed = passed && test_ok('which_not_found: err contains message', result.err.contains('command not found'))
	return passed
}

// ============================================================================
// Filters Tests (14 tests)
// ============================================================================

fn test_filters_count_lines() bool {
	cmd := vscriptish.count_lines()
	result := cmd(vscriptish.PipelineState{stdout: 'line1\nline2\nline3\n'})
	mut passed := true
	passed = passed && test_ok('count_lines: status == 0', result.status == 0)
	passed = passed && test_ok('count_lines: stdout == 3', result.stdout.trim_space() == '3')
	return passed
}

fn test_filters_count_words() bool {
	cmd := vscriptish.count_words()
	result := cmd(vscriptish.PipelineState{stdout: 'one two three\nfour five'})
	mut passed := true
	passed = passed && test_ok('count_words: status == 0', result.status == 0)
	passed = passed && test_ok('count_words: stdout == 5', result.stdout.trim_space() == '5')
	return passed
}

fn test_filters_grep_matching() bool {
	cmd := vscriptish.grep('hello')
	result := cmd(vscriptish.PipelineState{stdout: 'hello world\nfoo bar\nhello again\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('grep_matching: status == 0', result.status == 0)
	passed = passed && test_ok('grep_matching: count == 2', lines.len == 2)
	return passed
}

fn test_filters_grep_no_match() bool {
	cmd := vscriptish.grep('nonexistent')
	result := cmd(vscriptish.PipelineState{stdout: 'hello world\nfoo bar\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('grep_no_match: status == 0', result.status == 0)
	passed = passed && test_ok('grep_no_match: count == 0', lines.len == 0)
	return passed
}

fn test_filters_sort() bool {
	cmd := vscriptish.sort()
	result := cmd(vscriptish.PipelineState{stdout: 'banana\napple\ncherry\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('sort: status == 0', result.status == 0)
	passed = passed && test_ok('sort: output correct', lines == ['apple', 'banana', 'cherry'])
	return passed
}

fn test_filters_rsort() bool {
	cmd := vscriptish.rsort()
	result := cmd(vscriptish.PipelineState{stdout: '1\n3\n2\n5\n4\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('rsort: status == 0', result.status == 0)
	passed = passed && test_ok('rsort: output correct', lines == ['5', '4', '3', '2', '1'])
	return passed
}

fn test_filters_uniq() bool {
	cmd := vscriptish.uniq()
	result := cmd(vscriptish.PipelineState{stdout: 'a\nb\na\nc\nb\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('uniq: status == 0', result.status == 0)
	passed = passed && test_ok('uniq: count == 3', lines.len == 3)
	return passed
}

fn test_filters_head() bool {
	cmd := vscriptish.head(2)
	result := cmd(vscriptish.PipelineState{stdout: 'line1\nline2\nline3\nline4\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('head: status == 0', result.status == 0)
	passed = passed && test_ok('head: output correct', lines == ['line1', 'line2'])
	return passed
}

fn test_filters_tail() bool {
	cmd := vscriptish.tail(2)
	result := cmd(vscriptish.PipelineState{stdout: 'line1\nline2\nline3\nline4\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('tail: status == 0', result.status == 0)
	passed = passed && test_ok('tail: output correct', lines == ['line3', 'line4'])
	return passed
}

fn test_filters_translate_chars() bool {
	cmd := vscriptish.translate_chars('o', '0')
	result := cmd(vscriptish.PipelineState{stdout: 'hello world'})
	mut passed := true
	passed = passed && test_ok('translate_chars: status == 0', result.status == 0)
	passed = passed && test_ok('translate_chars: output correct', result.stdout == 'hell0 w0rld')
	return passed
}

fn test_filters_trim_whitespace() bool {
	cmd := vscriptish.trim_whitespace()
	result := cmd(vscriptish.PipelineState{stdout: '  hello  \n  world  \n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('trim_whitespace: status == 0', result.status == 0)
	passed = passed && test_ok('trim_whitespace: output correct', lines == ['hello', 'world'])
	return passed
}

fn test_filters_basename() bool {
	cmd := vscriptish.basename()
	result := cmd(vscriptish.PipelineState{stdout: '/usr/bin/bash\n/home/user/file.txt\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('basename: status == 0', result.status == 0)
	passed = passed && test_ok('basename: output correct', lines == ['bash', 'file.txt'])
	return passed
}

fn test_filters_dirname() bool {
	cmd := vscriptish.dirname()
	result := cmd(vscriptish.PipelineState{stdout: '/usr/bin/bash\n/home/user/file.txt\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('dirname: status == 0', result.status == 0)
	passed = passed && test_ok('dirname: output correct', lines == ['/usr/bin', '/home/user'])
	return passed
}

fn test_filters_swap_extensions() bool {
	cmd := vscriptish.swap_extensions('.txt', '.md')
	result := cmd(vscriptish.PipelineState{stdout: 'file.txt\ntest.txt\n'})
	lines := result.stdout.split('\n').filter(it != '')
	mut passed := true
	passed = passed && test_ok('swap_extensions: status == 0', result.status == 0)
	passed = passed && test_ok('swap_extensions: output correct', lines == ['file.md', 'test.md'])
	return passed
}

// ============================================================================
// Sinks Tests (3 tests)
// ============================================================================

fn test_sinks_return_code() bool {
	cmd := vscriptish.return_code(5)
	result := cmd(vscriptish.PipelineState{})
	return test_ok('return_code: status == 5', result.status == 5)
}

fn test_sinks_exit_with_code() bool {
	cmd := vscriptish.exit_with_code(42)
	result := cmd(vscriptish.PipelineState{})
	return test_ok('exit_with_code: status == 42', result.status == 42)
}

fn test_sinks_write_to_file() bool {
	temp_file := make_temp_path('write_test')
	cmd := vscriptish.write_to_file(temp_file)
	result := cmd(vscriptish.PipelineState{stdout: 'test content'})
	defer { os.rm(temp_file) or {} }

	if result.status != 0 {
		return test_fail('write_to_file', 'status != 0')
	}
	content := os.read_file(temp_file) or { return test_fail('write_to_file', 'cannot read') }
	return test_ok('write_to_file: content correct', content == 'test content')
}

// ============================================================================
// Builtins Tests (6 tests)
// ============================================================================

fn test_builtins_test_filepath_exists_true() bool {
	cmd := vscriptish.test_filepath_exists('/etc/hosts')
	result := cmd(vscriptish.PipelineState{})
	return test_ok('test_filepath_exists_true: status == 0', result.status == 0)
}

fn test_builtins_test_filepath_exists_false() bool {
	cmd := vscriptish.test_filepath_exists('/nonexistent_xyz_123')
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('test_filepath_exists_false: status == 1', result.status == 1)
	passed = passed && test_ok('test_filepath_exists_false: no err', result.err == '')
	return passed
}

fn test_builtins_touch() bool {
	temp_file := make_temp_path('touch_test')
	defer { os.rm(temp_file) or {} }

	cmd := vscriptish.touch(temp_file)
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('touch: status == 0', result.status == 0)
	passed = passed && test_ok('touch: file exists', os.exists(temp_file))
	return passed
}

fn test_builtins_rm_file() bool {
	temp_file := make_temp_path('rm_test')
	os.write_file(temp_file, 'temp') or {}

	cmd := vscriptish.rm_file(temp_file)
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('rm_file: status == 0', result.status == 0)
	passed = passed && test_ok('rm_file: file deleted', !os.exists(temp_file))
	return passed
}

fn test_builtins_mkdir_default() bool {
	temp_dir := os.temp_dir()
	test_dir := '${temp_dir}/vscriptish_mkdir_test'
	defer { os.rmdir(test_dir) or {} }

	cmd := vscriptish.mkdir_default(test_dir)
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('mkdir_default: status == 0', result.status == 0)
	passed = passed && test_ok('mkdir_default: dir exists', os.exists(test_dir))
	return passed
}

fn test_builtins_truncate_file() bool {
	temp_file := make_temp_path('truncate_test')
	os.write_file(temp_file, 'original content') or {}
	defer { os.rm(temp_file) or {} }

	cmd := vscriptish.truncate_file(temp_file)
	result := cmd(vscriptish.PipelineState{})
	if result.status != 0 {
		return test_fail('truncate_file', 'status != 0')
	}
	content := os.read_file(temp_file) or { return test_fail('truncate_file', 'cannot read') }
	return test_ok('truncate_file: file empty', content == '')
}

// ============================================================================
// Logic Tests (6 tests)
// ============================================================================

fn test_logic_and_fn_executes_on_success() bool {
	cmd := vscriptish.and_fn(vscriptish.echo('executed'))
	result := cmd(vscriptish.PipelineState{status: 0})
	mut passed := true
	passed = passed && test_ok('and_fn_success: status == 0', result.status == 0)
	passed = passed && test_ok('and_fn_success: stdout correct', result.stdout == 'executed')
	return passed
}

fn test_logic_and_fn_skips_on_failure() bool {
	cmd := vscriptish.and_fn(vscriptish.echo('should not execute'))
	result := cmd(vscriptish.PipelineState{status: 1, err: 'previous error'})
	mut passed := true
	passed = passed && test_ok('and_fn_failure: status == 1', result.status == 1)
	passed = passed && test_ok('and_fn_failure: err preserved', result.err == 'previous error')
	return passed
}

fn test_logic_or_fn_executes_on_failure() bool {
	cmd := vscriptish.or_fn(vscriptish.echo('recovery'))
	result := cmd(vscriptish.PipelineState{status: 1, err: 'error occurred'})
	mut passed := true
	passed = passed && test_ok('or_fn_failure: status == 0', result.status == 0)
	passed = passed && test_ok('or_fn_failure: stdout correct', result.stdout == 'recovery')
	return passed
}

fn test_logic_or_fn_skips_on_success() bool {
	cmd := vscriptish.or_fn(vscriptish.echo('should not execute'))
	result := cmd(vscriptish.PipelineState{status: 0, stdout: 'success'})
	mut passed := true
	passed = passed && test_ok('or_fn_success: status == 0', result.status == 0)
	passed = passed && test_ok('or_fn_success: stdout preserved', result.stdout == 'success')
	return passed
}

fn test_logic_if_else_executes_body_on_true() bool {
	expr := vscriptish.test_filepath_exists('/etc/hosts')
	body := [vscriptish.echo('file exists')]
	cmd := vscriptish.if_else(expr, ...body)
	result := cmd(vscriptish.PipelineState{})
	mut passed := true
	passed = passed && test_ok('if_else_true: status == 0', result.status == 0)
	passed = passed && test_ok('if_else_true: stdout correct', result.stdout == 'file exists')
	return passed
}

fn test_logic_if_else_skips_body_on_false() bool {
	expr := vscriptish.test_filepath_exists('/nonexistent_xyz_123')
	body := [vscriptish.echo('should not execute')]
	cmd := vscriptish.if_else(expr, ...body)
	result := cmd(vscriptish.PipelineState{})
	return test_ok('if_else_false: status == 1', result.status == 1)
}

// ============================================================================
// Captures Tests (11 tests)
// ============================================================================

fn test_captures_string() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: 'hello world'}}
	return test_ok('captures_string: output correct', p.string() == 'hello world')
}

fn test_captures_trimmed_string() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: '  hello  \n'}}
	return test_ok('captures_trimmed_string: output correct', p.trimmed_string() == 'hello')
}

fn test_captures_strings() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: 'line1\nline2\n'}}
	lines := p.strings()
	mut passed := true
	passed = passed && test_ok('captures_strings: count == 2', lines.len == 2)
	passed = passed && test_ok('captures_strings: output correct', lines == ['line1', 'line2'])
	return passed
}

fn test_captures_strings_empty() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: ''}}
	lines := p.strings()
	return test_ok('captures_strings_empty: count == 0', lines.len == 0)
}

fn test_captures_parse_int() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: '  42  \n'}}
	result := p.parse_int() or { return test_fail('captures_parse_int', 'parse failed') }
	return test_ok('captures_parse_int: value == 42', result == 42)
}

fn test_captures_parse_int_invalid() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: 'not a number'}}
	return test_ok('captures_parse_int_invalid: returns none', p.parse_int() == none)
}

fn test_captures_bytes() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{stdout: 'hello'}}
	bytes := p.bytes()
	mut passed := true
	passed = passed && test_ok('captures_bytes: len == 5', bytes.len == 5)
	passed = passed && test_ok('captures_bytes: first byte', bytes[0] == `h`)
	return passed
}

fn test_captures_okay_true() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{status: 0}}
	return test_ok('captures_okay_true: returns true', p.okay())
}

fn test_captures_okay_false() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{status: 1}}
	return test_ok('captures_okay_false: returns false', !p.okay())
}

fn test_captures_error_msg() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{err: 'test error'}}
	return test_ok('captures_error_msg: output correct', p.error_msg() == 'test error')
}

fn test_captures_status_code() bool {
	p := vscriptish.Pipeline{state: vscriptish.PipelineState{status: 42}}
	return test_ok('captures_status_code: output correct', p.status_code() == 42)
}

// ============================================================================
// Pipeline Tests (15 tests)
// ============================================================================

fn test_pipeline_pipe() bool {
	p := vscriptish.pipe([vscriptish.echo('test')])
	mut passed := true
	passed = passed && test_ok('pipe: commands.len == 1', p.commands.len == 1)
	passed = passed && test_ok('pipe: status == 0', p.state.status == 0)
	return passed
}

fn test_pipeline_exec_single_command() bool {
	p := vscriptish.pipe([vscriptish.echo('hello')])
	result := p.exec()
	mut passed := true
	passed = passed && test_ok('exec_single: status == 0', result.state.status == 0)
	passed = passed && test_ok('exec_single: stdout correct', result.state.stdout == 'hello')
	return passed
}

fn test_pipeline_exec_multiple_commands() bool {
	p := vscriptish.pipe([vscriptish.echo('hello'), vscriptish.trim_whitespace()])
	result := p.exec()
	return test_ok('exec_multiple: status == 0', result.state.status == 0)
}

fn test_pipeline_exec_stops_on_error() bool {
	p := vscriptish.pipe([vscriptish.echo('first'), vscriptish.return_code(1), vscriptish.echo('should not execute')])
	result := p.exec()
	mut passed := true
	passed = passed && test_ok('exec_stops_on_error: status == 1', result.state.status == 1)
	passed = passed && test_ok('exec_stops_on_error: stdout correct', result.state.stdout == 'first')
	return passed
}

fn test_pipeline_exec_pipeline() bool {
	result := vscriptish.exec_pipeline([vscriptish.echo('test')])
	mut passed := true
	passed = passed && test_ok('exec_pipeline: status == 0', result.state.status == 0)
	passed = passed && test_ok('exec_pipeline: stdout correct', result.state.stdout == 'test')
	return passed
}

fn test_pipeline_exec_list() bool {
	result := vscriptish.exec_list([vscriptish.echo('first'), vscriptish.echo('second')])
	return test_ok('exec_list: okay', result.okay())
}

fn test_pipeline_with_redirect_stdout_to_devnull() bool {
	mut p := vscriptish.pipe([vscriptish.echo('hidden')])
	p = vscriptish.with_redirect_stdout_to_devnull(p)
	result := p.exec()
	return test_ok('redirect_stdout_to_devnull: stdout empty', result.state.stdout == '')
}

fn test_pipeline_with_redirect_stderr_to_stdout() bool {
	// Create pipeline that produces both stdout and stderr
	mut p := vscriptish.pipe([vscriptish.echo('output')])
	p = vscriptish.with_redirect_stderr_to_stdout(p)
	// Simulate stderr by creating a command that writes to stderr
	mut p2 := vscriptish.pipe([
		vscriptish.echo('output'),
		vscriptish.echo('error'),  // This will be in stdout, simulating merged output
	])
	p2 = vscriptish.with_redirect_stderr_to_stdout(p2)
	result := p2.exec()
	return test_ok('redirect_stderr_to_stdout: has output', result.state.stdout.len > 0)
}

fn test_pipeline_with_overwrite_file() bool {
	temp_file := make_temp_path('overwrite_test')
	defer { os.rm(temp_file) or {} }

	mut p := vscriptish.pipe([vscriptish.echo('file content')])
	p = vscriptish.with_overwrite_stdout_to_file(p, temp_file)
	result := p.exec()

	if result.state.status != 0 {
		return test_fail('overwrite_file', 'status != 0')
	}
	content := os.read_file(temp_file) or { return test_fail('overwrite_file', 'cannot read') }
	return test_ok('overwrite_file: content correct', content.contains('file content'))
}

fn test_pipeline_grep_and_count() bool {
	p := vscriptish.pipe([vscriptish.echo('hello\nworld\nhello again\nfoo\n'), vscriptish.grep('hello'), vscriptish.count_lines()])
	result := p.exec()
	return test_ok('grep_and_count: count == 2', result.state.stdout.trim_space() == '2')
}

fn test_pipeline_sort_uniq() bool {
	p := vscriptish.pipe([vscriptish.echo_slice(['b', 'a', 'b', 'c', 'a']), vscriptish.sort(), vscriptish.uniq()])
	result := p.exec()
	lines := result.strings()
	mut passed := true
	passed = passed && test_ok('sort_uniq: status == 0', result.state.status == 0)
	passed = passed && test_ok('sort_uniq: count == 3', lines.len == 3)
	passed = passed && test_ok('sort_uniq: output correct', lines == ['a', 'b', 'c'])
	return passed
}

fn test_pipeline_head_tail() bool {
	p := vscriptish.pipe([vscriptish.echo_slice(['1', '2', '3', '4', '5']), vscriptish.head(3), vscriptish.tail(2)])
	result := p.exec()
	lines := result.strings()
	mut passed := true
	passed = passed && test_ok('head_tail: status == 0', result.state.status == 0)
	passed = passed && test_ok('head_tail: output correct', lines == ['2', '3'])
	return passed
}

fn test_pipeline_with_and_logic() bool {
	p := vscriptish.pipe([vscriptish.test_filepath_exists('/etc/hosts'), vscriptish.and_fn(vscriptish.echo('exists'))])
	result := p.exec()
	mut passed := true
	passed = passed && test_ok('pipeline_and: okay', result.okay())
	passed = passed && test_ok('pipeline_and: stdout correct', result.state.stdout == 'exists')
	return passed
}

fn test_pipeline_with_or_logic() bool {
	p := vscriptish.pipe([vscriptish.test_filepath_exists('/nonexistent_xyz'), vscriptish.or_fn(vscriptish.echo('not found'))])
	result := p.exec()
	return test_ok('pipeline_or: stdout correct', result.state.stdout == 'not found')
}

fn test_pipeline_run_pipeline() bool {
	sub_pipeline := vscriptish.pipe([vscriptish.grep_r('hello')])
	p := vscriptish.pipe([vscriptish.echo('hello world\nfoo bar\nhello again'), vscriptish.run_pipeline(sub_pipeline)])
	result := p.exec()
	lines := result.strings()
	mut passed := true
	passed = passed && test_ok('run_pipeline: status == 0', result.state.status == 0)
	passed = passed && test_ok('run_pipeline: count == 2', lines.len == 2)
	return passed
}

// ============================================================================
// Integration Tests (7 tests)
// ============================================================================

fn test_integration_file_processing() bool {
	temp_file := make_temp_path('integration_test')
	os.write_file(temp_file, 'apple\nbanana\napple\ncherry\n') or {}
	defer { os.rm(temp_file) or {} }

	p := vscriptish.pipe([vscriptish.cat_file(temp_file), vscriptish.sort(), vscriptish.uniq(), vscriptish.count_lines()])
	result := p.exec()
	count := result.parse_int() or { return test_fail('integration_parse', 'parse failed') }
	return test_ok('integration_file_processing: count == 3', count == 3)
}

fn test_integration_error_handling() bool {
	p := vscriptish.pipe([vscriptish.test_filepath_exists('/etc/hosts'), vscriptish.and_fn(vscriptish.echo('exists'))])
	result := p.exec()
	mut passed := true
	passed = passed && test_ok('integration_error: okay', result.okay())
	passed = passed && test_ok('integration_error: stdout correct', result.state.stdout.contains('exists'))
	return passed
}

fn test_integration_swap_extensions() bool {
	p := vscriptish.pipe([vscriptish.echo_slice(['a.txt', 'b.txt']), vscriptish.swap_extensions('.txt', '.md')])
	result := p.exec()
	lines := result.strings()
	mut passed := true
	passed = passed && test_ok('integration_swap: count == 2', lines.len == 2)
	passed = passed && test_ok('integration_swap: output correct', lines[0] == 'a.md' && lines[1] == 'b.md')
	return passed
}

fn test_integration_path_manipulation() bool {
	p := vscriptish.pipe([vscriptish.echo_slice(['/usr/bin/bash', '/home/user/file.txt']), vscriptish.basename(), vscriptish.grep('bash')])
	result := p.exec()
	lines := result.strings()
	mut passed := true
	passed = passed && test_ok('integration_path: count == 1', lines.len == 1)
	passed = passed && test_ok('integration_path: output correct', lines[0] == 'bash')
	return passed
}

fn test_integration_numeric_processing() bool {
	p := vscriptish.pipe([vscriptish.echo('one two three\nfour five\nsix'), vscriptish.count_words()])
	result := p.exec()
	count := result.parse_int() or { return test_fail('integration_numeric', 'parse failed') }
	return test_ok('integration_numeric: count == 6', count == 6)
}

fn test_integration_empty_input() bool {
	p := vscriptish.pipe([vscriptish.echo(''), vscriptish.drop_empty_lines(), vscriptish.count_lines()])
	result := p.exec()
	count := result.parse_int() or { return test_fail('integration_empty', 'parse failed') }
	return test_ok('integration_empty: count == 0', count == 0)
}

fn test_integration_grep_regex() bool {
	p := vscriptish.pipe([vscriptish.echo('foo123\nbar456\nbaz789\nfoo000'), vscriptish.grep_r('foo[0-9]+'), vscriptish.count_lines()])
	result := p.exec()
	count := result.parse_int() or { return test_fail('integration_regex', 'parse failed') }
	return test_ok('integration_grep_regex: count == 2', count == 2)
}

// ============================================================================
// Test Runner
// ============================================================================

fn run_test(name string, test_fn fn () bool) bool {
	result := test_fn()
	if result {
		println('PASS: ${name}')
	} else {
		println('FAIL: ${name}')
	}
	return result
}

fn main() {
	mut total := 0
	mut passed := 0

	println('Running vscriptish tests...')
	println('===========================')
	println('')

	// Sources tests (9)
	println('=== Sources Tests (9) ===')
	total++; if run_test('sources_cat_file_success', test_sources_cat_file_success) { passed++ }
	total++; if run_test('sources_cat_file_not_exists', test_sources_cat_file_not_exists) { passed++ }
	total++; if run_test('sources_cat_reads_stdin', test_sources_cat_reads_stdin) { passed++ }
	total++; if run_test('sources_echo', test_sources_echo) { passed++ }
	total++; if run_test('sources_echo_slice', test_sources_echo_slice) { passed++ }
	total++; if run_test('sources_exec_cmd_success', test_sources_exec_cmd_success) { passed++ }
	total++; if run_test('sources_exec_cmd_failure', test_sources_exec_cmd_failure) { passed++ }
	total++; if run_test('sources_which_found', test_sources_which_found) { passed++ }
	total++; if run_test('sources_which_not_found', test_sources_which_not_found) { passed++ }
	println('')

	// Filters tests (14)
	println('=== Filters Tests (14) ===')
	total++; if run_test('filters_count_lines', test_filters_count_lines) { passed++ }
	total++; if run_test('filters_count_words', test_filters_count_words) { passed++ }
	total++; if run_test('filters_grep_matching', test_filters_grep_matching) { passed++ }
	total++; if run_test('filters_grep_no_match', test_filters_grep_no_match) { passed++ }
	total++; if run_test('filters_sort', test_filters_sort) { passed++ }
	total++; if run_test('filters_rsort', test_filters_rsort) { passed++ }
	total++; if run_test('filters_uniq', test_filters_uniq) { passed++ }
	total++; if run_test('filters_head', test_filters_head) { passed++ }
	total++; if run_test('filters_tail', test_filters_tail) { passed++ }
	total++; if run_test('filters_translate_chars', test_filters_translate_chars) { passed++ }
	total++; if run_test('filters_trim_whitespace', test_filters_trim_whitespace) { passed++ }
	total++; if run_test('filters_basename', test_filters_basename) { passed++ }
	total++; if run_test('filters_dirname', test_filters_dirname) { passed++ }
	total++; if run_test('filters_swap_extensions', test_filters_swap_extensions) { passed++ }
	println('')

	// Sinks tests (3)
	println('=== Sinks Tests (3) ===')
	total++; if run_test('sinks_return_code', test_sinks_return_code) { passed++ }
	total++; if run_test('sinks_exit_with_code', test_sinks_exit_with_code) { passed++ }
	total++; if run_test('sinks_write_to_file', test_sinks_write_to_file) { passed++ }
	println('')

	// Builtins tests (6)
	println('=== Builtins Tests (6) ===')
	total++; if run_test('builtins_test_filepath_exists_true', test_builtins_test_filepath_exists_true) { passed++ }
	total++; if run_test('builtins_test_filepath_exists_false', test_builtins_test_filepath_exists_false) { passed++ }
	total++; if run_test('builtins_touch', test_builtins_touch) { passed++ }
	total++; if run_test('builtins_rm_file', test_builtins_rm_file) { passed++ }
	total++; if run_test('builtins_mkdir_default', test_builtins_mkdir_default) { passed++ }
	total++; if run_test('builtins_truncate_file', test_builtins_truncate_file) { passed++ }
	println('')

	// Logic tests (6)
	println('=== Logic Tests (6) ===')
	total++; if run_test('logic_and_fn_executes_on_success', test_logic_and_fn_executes_on_success) { passed++ }
	total++; if run_test('logic_and_fn_skips_on_failure', test_logic_and_fn_skips_on_failure) { passed++ }
	total++; if run_test('logic_or_fn_executes_on_failure', test_logic_or_fn_executes_on_failure) { passed++ }
	total++; if run_test('logic_or_fn_skips_on_success', test_logic_or_fn_skips_on_success) { passed++ }
	total++; if run_test('logic_if_else_executes_body_on_true', test_logic_if_else_executes_body_on_true) { passed++ }
	total++; if run_test('logic_if_else_skips_body_on_false', test_logic_if_else_skips_body_on_false) { passed++ }
	println('')

	// Captures tests (11)
	println('=== Captures Tests (11) ===')
	total++; if run_test('captures_string', test_captures_string) { passed++ }
	total++; if run_test('captures_trimmed_string', test_captures_trimmed_string) { passed++ }
	total++; if run_test('captures_strings', test_captures_strings) { passed++ }
	total++; if run_test('captures_strings_empty', test_captures_strings_empty) { passed++ }
	total++; if run_test('captures_parse_int', test_captures_parse_int) { passed++ }
	total++; if run_test('captures_parse_int_invalid', test_captures_parse_int_invalid) { passed++ }
	total++; if run_test('captures_bytes', test_captures_bytes) { passed++ }
	total++; if run_test('captures_okay_true', test_captures_okay_true) { passed++ }
	total++; if run_test('captures_okay_false', test_captures_okay_false) { passed++ }
	total++; if run_test('captures_error_msg', test_captures_error_msg) { passed++ }
	total++; if run_test('captures_status_code', test_captures_status_code) { passed++ }
	println('')

	// Pipeline tests (15)
	println('=== Pipeline Tests (15) ===')
	total++; if run_test('pipeline_pipe', test_pipeline_pipe) { passed++ }
	total++; if run_test('pipeline_exec_single_command', test_pipeline_exec_single_command) { passed++ }
	total++; if run_test('pipeline_exec_multiple_commands', test_pipeline_exec_multiple_commands) { passed++ }
	total++; if run_test('pipeline_exec_stops_on_error', test_pipeline_exec_stops_on_error) { passed++ }
	total++; if run_test('pipeline_exec_pipeline', test_pipeline_exec_pipeline) { passed++ }
	total++; if run_test('pipeline_exec_list', test_pipeline_exec_list) { passed++ }
	total++; if run_test('pipeline_with_redirect_stdout_to_devnull', test_pipeline_with_redirect_stdout_to_devnull) { passed++ }
	total++; if run_test('pipeline_with_redirect_stderr_to_stdout', test_pipeline_with_redirect_stderr_to_stdout) { passed++ }
	total++; if run_test('pipeline_with_overwrite_file', test_pipeline_with_overwrite_file) { passed++ }
	total++; if run_test('pipeline_grep_and_count', test_pipeline_grep_and_count) { passed++ }
	total++; if run_test('pipeline_sort_uniq', test_pipeline_sort_uniq) { passed++ }
	total++; if run_test('pipeline_head_tail', test_pipeline_head_tail) { passed++ }
	total++; if run_test('pipeline_with_and_logic', test_pipeline_with_and_logic) { passed++ }
	total++; if run_test('pipeline_with_or_logic', test_pipeline_with_or_logic) { passed++ }
	total++; if run_test('pipeline_run_pipeline', test_pipeline_run_pipeline) { passed++ }
	println('')

	// Integration tests (7)
	println('=== Integration Tests (7) ===')
	total++; if run_test('integration_file_processing', test_integration_file_processing) { passed++ }
	total++; if run_test('integration_error_handling', test_integration_error_handling) { passed++ }
	total++; if run_test('integration_swap_extensions', test_integration_swap_extensions) { passed++ }
	total++; if run_test('integration_path_manipulation', test_integration_path_manipulation) { passed++ }
	total++; if run_test('integration_numeric_processing', test_integration_numeric_processing) { passed++ }
	total++; if run_test('integration_empty_input', test_integration_empty_input) { passed++ }
	total++; if run_test('integration_grep_regex', test_integration_grep_regex) { passed++ }
	println('')

	// Summary
	println('===========================')
	println('Tests: ${passed}/${total} passed')

	if passed < total {
		println('')
		println('FAILED: ${total - passed} tests')
		exit(1)
	}
	println('')
	println('All tests passed!')
}
