# vscriptish

A Vlang library for writing shell-script-like code. Port of [go_scriptish](https://github.com/ganbarodigital/go_scriptish).

## Features

- **Pipelines**: Chain commands like in bash (`cmd1 | cmd2 | cmd3`)
- **Sources**: Create content (`cat_file`, `echo`, `exec`, `list_files`)
- **Filters**: Transform content (`grep`, `head`, `tail`, `sort`, `uniq`, `cut_fields`)
- **Sinks**: Output content (`to_stdout`, `write_to_file`, `exit`)
- **Builtins**: File operations (`mkdir`, `rm_file`, `touch`, `test_filepath_exists`)
- **Redirects**: I/O redirection (`redirect_stdout_to_devnull`, `redirect_stderr_to_stdout`)
- **Logic**: Control flow (`and`, `or`, `if_else`)

## Installation

Add to your `v.mod` dependencies or import directly:

```v
import vscriptish
```

## Usage Examples

### Basic Pipeline

```v
import vscriptish

// Count words in a file
word_count := vscriptish.pipe(
    vscriptish.cat_file('/path/to/file.txt'),
    vscriptish.count_words(),
).exec().parse_int() or { 0 }
```

### Get Git Branch

```v
current_branch := vscriptish.pipe(
    vscriptish.exec(['git', 'branch', '--no-color']),
    vscriptish.grep('^[* ]'),
    vscriptish.translate_chars('* ', ''),
).exec().trimmed_string()
```

### File Operations

```v
// Find all .raw files with matching .jpeg
result := vscriptish.pipe(
    vscriptish.list_files('/path/to/folder/*.raw'),
    vscriptish.swap_extensions('.raw', '.jpeg'),
    vscriptish.xargs_test_filepath_exists(),
).exec().strings()

// Delete files
vscriptish.pipe(
    vscriptish.list_files('/path/to/files'),
    vscriptish.xargs_rm_file(),
).exec()
```

### Error Handling

```v
// Pipelines stop on first error
result := vscriptish.pipe(
    vscriptish.cat_file('/path/to/file.txt'),
    vscriptish.count_words(),
).exec()

if !result.okay() {
    println('Error: ${result.error_msg()}')
}

// Using Or for error handling
vscriptish.exec_list(
    vscriptish.test_filepath_exists('./Dockerfile'),
    vscriptish.or(
        vscriptish.echo('cannot find Dockerfile'),
        vscriptish.exit(1),
    ),
)
```

### Redirects

```v
// Run command, discard stderr
vscriptish.pipe(
    vscriptish.exec(
        ['noisy-command'], 
        vscriptish.redirect_stderr_to_devnull(),
    ),
).exec()
```

### Logic Operations

```v
// And: execute if previous succeeded
vscriptish.exec_list(
    vscriptish.test_filepath_exists('./file.txt'),
    vscriptish.and(
        vscriptish.echo('File exists!'),
    ),
)

// Or: execute if previous failed
vscriptish.exec_list(
    vscriptish.test_filepath_exists('./missing.txt'),
    vscriptish.or(
        vscriptish.echo('File not found'),
    ),
)
```

## API Reference

### Pipeline Creation

| Function | Returns | Description |
|----------|---------|-------------|
| `pipe(...commands)` | `&Pipeline` | Create reusable pipeline |
| `exec_pipeline(...commands)` | `&Pipeline` | Create and execute throwaway pipeline |
| `exec_list(...commands)` | `&Pipeline` | Execute commands sequentially |

### Sources

| Function | Description |
|----------|-------------|
| `cat_file(path)` | Read file contents |
| `cat()` | Read from stdin |
| `echo(string)` | Write string to stdout |
| `echo_slice([]string)` | Write array lines |
| `exec([]string, ...RedirectOption)` | Run external command |
| `list_files(pattern)` | List matching files |
| `mk_temp_file(dir, pattern)` | Create temp file |
| `which(command)` | Find command in PATH |

### Filters

| Function | Description |
|----------|-------------|
| `count_lines()` | Count lines |
| `count_words()` | Count words |
| `cut_fields(spec, delimiter)` | Extract fields |
| `drop_empty_lines()` | Remove blank lines |
| `grep(regex)` | Keep matching lines |
| `grep_v(regex)` | Remove matching lines |
| `head(n)` | First N lines |
| `tail(n)` | Last N lines |
| `sort()` | Sort ascending |
| `rsort()` | Sort descending |
| `uniq()` | Remove duplicates |
| `translate_chars(old, new)` | Translate characters |
| `trim_whitespace()` | Trim line whitespace |
| `strip_extension()` | Remove file extensions |
| `swap_extensions(old, new)` | Swap file extensions |
| `basename()` | Get basename |
| `dirname()` | Get dirname |
| `run_pipeline(&Pipeline)` | Run another pipeline |

### Sinks

| Function | Description |
|----------|-------------|
| `to_stdout()` | Write to stdout |
| `to_stderr()` | Write to stderr |
| `write_to_file(path)` | Write to file (overwrite) |
| `append_to_file(path)` | Append to file |
| `exit(code)` | Terminate program |
| `return_code(code)` | End pipeline with status |

### Builtins

| Function | Description |
|----------|-------------|
| `chmod(path, mode)` | Change permissions |
| `mkdir(path, mode)` | Create directory |
| `rm_file(path)` | Delete file |
| `rm_dir(path)` | Delete empty directory |
| `touch(path)` | Create/update file |
| `truncate_file(path)` | Empty file |
| `test_filepath_exists(path)` | Check if exists |
| `test_empty(input)` | Test if empty |
| `test_not_empty(input)` | Test if not empty |
| `xargs_test_filepath_exists()` | Test files from input |
| `xargs_rm_file()` | Remove files from input |

### Redirects

| Function | Description |
|----------|-------------|
| `redirect_stdout_to_devnull()` | Discard stdout |
| `redirect_stderr_to_devnull()` | Discard stderr |
| `redirect_stderr_to_stdout()` | Redirect stderr to stdout |
| `redirect_stdout_to_stderr()` | Redirect stdout to stderr |
| `append_stdout_to_file(file)` | Append stdout to file |
| `overwrite_stdout_to_file(file)` | Overwrite file with stdout |
| `attach_os_stdin()` | Read from os.Stdin |

### Logic

| Function | Description |
|----------|-------------|
| `and(...commands)` | Execute if previous succeeded (`&&`) |
| `or(...commands)` | Execute if previous failed (`||`) |
| `if_else(expr, ...body)` | Conditional execution |

### Result Methods

| Method | Returns |
|--------|---------|
| `string()` | stdout as string |
| `trimmed_string()` | stdout as trimmed string |
| `strings()` | stdout as `[]string` |
| `parse_int()` | stdout as `?int` |
| `bytes()` | stdout as `[]byte` |
| `okay()` | `true` if status code is 0 |
| `error_msg()` | `?string` error value |
| `status_code()` | `int` status code |

## Bash to Vscriptish Translation

| Bash | Vscriptish |
|------|-----------|
| `$(...)` | `vscriptish.exec()` |
| `[[ -e $x ]]` | `vscriptish.test_filepath_exists()` |
| `> $file` | `vscriptish.write_to_file()` |
| `>> $file` | `vscriptish.append_to_file()` |
| `2>/dev/null` | `vscriptish.redirect_stderr_to_devnull()` |
| `cmd1 && cmd2` | `vscriptish.and()` |
| `cmd1 \|\| cmd2` | `vscriptish.or()` |
| `basename` | `vscriptish.basename()` |
| `wc -l` | `vscriptish.count_lines()` |
| `grep` | `vscriptish.grep()` |
| `head -n X` | `vscriptish.head(X)` |
| `sort -r` | `vscriptish.rsort()` |

## License

3-clause New BSD License
