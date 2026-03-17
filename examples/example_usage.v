module main

import vscriptish

fn main() {
	// Example 1: Count words in a file
	println('=== Example 1: Count lines in /etc/hosts ===')
	line_count := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.count_lines(),
	]).exec().parse_int() or { 0 }
	println('Line count: ${line_count}')

	// Example 2: Get lines from a file
	println('\n=== Example 2: First 5 lines of /etc/hosts ===')
	result := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.head(5),
	]).exec().string()
	println(result)

	// Example 3: Grep and count
	println('=== Example 3: Count lines containing "localhost" ===')
	count := vscriptish.pipe([
		vscriptish.cat_file('/etc/hosts'),
		vscriptish.grep('localhost'),
		vscriptish.count_lines(),
	]).exec().parse_int() or { 0 }
	println('Lines with localhost: ${count}')

	// Example 4: List files and filter
	println('\n=== Example 4: List /etc files ===')
	files := vscriptish.pipe([
		vscriptish.list_files('/etc'),
		vscriptish.head(10),
	]).exec().strings()
	for file in files {
		println('  ${file}')
	}

	// Example 5: Echo and transform
	println('\n=== Example 5: Echo and transform ===')
	transformed := vscriptish.pipe([
		vscriptish.echo('  hello   world  \n  foo   bar  \n'),
		vscriptish.trim_whitespace(),
		vscriptish.drop_empty_lines(),
	]).exec().string()
	println('Transformed:\n${transformed}')

	// Example 6: File exists test
	println('=== Example 6: Test file exists ===')
	result_pipeline := vscriptish.exec_pipeline([
		vscriptish.test_filepath_exists('/etc/hosts'),
	])
	if result_pipeline.okay() {
		println('/etc/hosts exists!')
	} else {
		println('/etc/hosts does not exist!')
	}

	// Example 7: Sort and uniq
	println('\n=== Example 7: Sort and uniq ===')
	sorted := vscriptish.pipe([
		vscriptish.echo_slice(['banana', 'apple', 'banana', 'cherry', 'apple']),
		vscriptish.sort(),
		vscriptish.uniq(),
	]).exec().strings()
	println('Unique sorted: ${sorted}')

	// Example 8: Reverse sort
	println('\n=== Example 8: Reverse sort ===')
	rsorted := vscriptish.pipe([
		vscriptish.echo_slice(['3', '1', '5', '2', '4']),
		vscriptish.rsort(),
	]).exec().strings()
	println('Reverse sorted: ${rsorted}')

	// Example 9: Using Or for error handling
	println('\n=== Example 9: Using Or for error handling ===')
	vscriptish.exec_list([
		vscriptish.test_filepath_exists('/nonexistent/file'),
		vscriptish.or([
			vscriptish.echo('File not found, continuing...'),
		]),
	])

	// Example 10: Strip extension
	println('\n=== Example 10: Strip extensions ===')
	stripped := vscriptish.pipe([
		vscriptish.echo_slice(['file.txt', 'image.png', 'doc.pdf']),
		vscriptish.strip_extension(),
	]).exec().strings()
	println('Stripped: ${stripped}')

	// Example 11: Swap extensions
	println('\n=== Example 11: Swap extensions ===')
	swapped := vscriptish.pipe([
		vscriptish.echo_slice(['file.txt', 'image.txt', 'doc.txt']),
		vscriptish.swap_extensions('.txt', '.md'),
	]).exec().strings()
	println('Swapped: ${swapped}')

	// Example 12: Basename
	println('\n=== Example 12: Basename ===')
	names := vscriptish.pipe([
		vscriptish.echo_slice(['/usr/bin/bash', '/home/user/file.txt', '/etc/hosts']),
		vscriptish.basename(),
	]).exec().strings()
	println('Basenames: ${names}')

	// Example 13: Dirname
	println('\n=== Example 13: Dirname ===')
	dirs := vscriptish.pipe([
		vscriptish.echo_slice(['/usr/bin/bash', '/home/user/file.txt', '/etc/hosts']),
		vscriptish.dirname(),
	]).exec().strings()
	println('Dirnames: ${dirs}')

	// Example 14: Translate characters
	println('\n=== Example 14: Translate characters ===')
	translated := vscriptish.pipe([
		vscriptish.echo('hello world'),
		vscriptish.translate_chars('o', '0'),
	]).exec().string()
	println('Translated: ${translated}')

	// Example 15: Cut fields
	println('\n=== Example 15: Cut fields ===')
	fields := vscriptish.pipe([
		vscriptish.echo('a\tb\tc\nd\te\tf'),
		vscriptish.cut_fields_tab('2'),
	]).exec().strings()
	println('Field 2: ${fields}')

	// Example 16: Using And
	println('\n=== Example 16: Using And ===')
	vscriptish.exec_list([
		vscriptish.test_filepath_exists('/etc/hosts'),
		vscriptish.and([
			vscriptish.echo('File exists!'),
		]),
	])

	// Example 17: Exec external command
	println('\n=== Example 17: Exec external command ===')
	uname := vscriptish.pipe([
		vscriptish.exec_cmd('uname -s'),
	]).exec().trimmed_string()
	println('OS: ${uname}')

	println('\n=== All examples completed ===')
}
