module vscriptish

// ============================================================================
// sed - stream editor (based on GNU sed implementation)
// ============================================================================

// SedOperation represents a sed operation type
pub enum SedOp {
	substitute
	delete
	print
	quit
	next
}

// SedCommand represents a parsed sed command
pub struct SedCommand {
	op      SedOp
	pattern string
	repl    string
	flags   string
	address string
}

// sed_parse parses a sed expression into commands
fn sed_parse(expr string) []SedCommand {
	mut commands := []SedCommand{}
	
	// Simple parser for common sed expressions
	// Format: [address]command[args]
	
	// Handle substitute command: s/pattern/replacement/flags
	if expr.starts_with('s') || expr.starts_with('substitute') {
		parts := expr.split('/')
		if parts.len >= 4 {
			cmd := SedCommand{
				op:      SedOp.substitute
				pattern: parts[1]
				repl:    parts[2]
				flags:   if parts.len > 3 { parts[3] } else { '' }
			}
			commands << cmd
		}
	}
	
	// Handle delete command: d or /pattern/d
	if expr.ends_with('d') && !expr.starts_with('s') {
		cmd := SedCommand{
			op:      SedOp.delete
			pattern: expr.trim_right('d')
		}
		commands << cmd
	}
	
	// Handle print command: p or /pattern/p
	if expr.ends_with('p') && !expr.starts_with('s') {
		cmd := SedCommand{
			op:      SedOp.print
			pattern: expr.trim_right('p')
		}
		commands << cmd
	}
	
	return commands
}

// sed_apply applies sed commands to a line
fn sed_apply(line string, commands []SedCommand) string {
	mut result := line
	
	for cmd in commands {
		if cmd.op == SedOp.substitute {
			// Handle global flag - replace all occurrences
			if cmd.flags.contains('g') {
				// Simple replace all using string replace
				mut new_result := result
				mut found := true
				for found {
					pos := new_result.index(cmd.pattern) or {
						found = false
						continue
					}
					new_result = new_result[..pos] + cmd.repl + new_result[pos + cmd.pattern.len..]
				}
				result = new_result
			} else {
				// Replace first occurrence only
				pos := result.index(cmd.pattern) or { continue }
				result = result[..pos] + cmd.repl + result[pos + cmd.pattern.len..]
			}
		} else if cmd.op == SedOp.delete {
			if cmd.pattern == '' || result.contains(cmd.pattern) {
				result = ''
			}
		}
		// SedOp.print is handled by the caller
	}
	
	return result
}

// sed applies sed-like transformations
// Usage: sed('s/old/new/g', 's/foo/bar/')
pub fn sed(expressions ...string) Command {
	return fn [expressions] (state PipelineState) CommandResult {
		mut commands := []SedCommand{}
		
		// Parse all expressions
		for expr in expressions {
			cmds := sed_parse(expr)
			for cmd in cmds {
				commands << cmd
			}
		}
		
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		
		for line in lines {
			transformed := sed_apply(line, commands)
			if transformed != '' {
				result << transformed
			}
		}
		
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}

// sed_with_options applies sed with additional options
// Supports: -n (quiet), -e (expression), -f (file)
pub fn sed_with_options(quiet bool, expressions ...string) Command {
	return fn [quiet, expressions] (state PipelineState) CommandResult {
		mut commands := []SedCommand{}
		
		// Parse all expressions
		for expr in expressions {
			cmds := sed_parse(expr)
			for cmd in cmds {
				commands << cmd
			}
		}
		
		mut result := []string{}
		lines := state.stdout.split('\n').filter(it != '')
		
		for line in lines {
			transformed := sed_apply(line, commands)
			
			if quiet {
				// In quiet mode, only print explicitly requested
				for cmd in commands {
					if cmd.op == SedOp.print && (cmd.pattern == '' || line.contains(cmd.pattern)) {
						result << transformed
						break
					}
				}
			} else {
				if transformed != '' {
					result << transformed
				}
			}
		}
		
		return CommandResult{
			stdout: result.join('\n') + '\n'
			status: 0
		}
	}
}
