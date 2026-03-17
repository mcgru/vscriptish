module vscriptish

// ============================================================================
// Logic (control flow)
// ============================================================================

// and_fn executes commands if previous succeeded (named _fn to avoid keyword conflict)
pub fn and_fn(commands ...Command) Command {
	return fn [commands] (state PipelineState) CommandResult {
		if state.status == 0 {
			mut current_state := state
			for cmd in commands {
				result := cmd(current_state)
				current_state = PipelineState{
					stdin:  current_state.stdin
					stdout: result.stdout
					stderr: result.stderr
					status: result.status
					err:    result.err
				}
				if current_state.status != 0 {
					break
				}
			}
			return CommandResult{
				stdout: current_state.stdout
				stderr: current_state.stderr
				status: current_state.status
				err:    current_state.err
			}
		}
		// Return original state when skipping
		return CommandResult{
			stdout: state.stdout
			stderr: state.stderr
			status: state.status
			err:    state.err
		}
	}
}

// or_fn executes commands if previous failed (named _fn to avoid keyword conflict)
pub fn or_fn(commands ...Command) Command {
	return fn [commands] (state PipelineState) CommandResult {
		if state.status != 0 {
			mut current_state := state
			for cmd in commands {
				result := cmd(current_state)
				current_state = PipelineState{
					stdin:  current_state.stdin
					stdout: result.stdout
					stderr: result.stderr
					status: result.status
					err:    result.err
				}
				if current_state.status == 0 {
					break
				}
			}
			return CommandResult{
				stdout: current_state.stdout
				stderr: current_state.stderr
				status: current_state.status
				err:    current_state.err
			}
		}
		// Return original state when skipping (preserve stdout)
		return CommandResult{
			stdout: state.stdout
			stderr: state.stderr
			status: state.status
			err:    state.err
		}
	}
}

// and executes commands if previous succeeded (alias for and_fn)
pub fn and(commands ...Command) Command {
	return and_fn(commands)
}

// or executes commands if previous failed (alias for or_fn)
pub fn or(commands ...Command) Command {
	return or_fn(commands)
}

// if_else executes body if expression is true
pub fn if_else(expr Command, body ...Command) Command {
	return fn [expr, body] (state PipelineState) CommandResult {
		result := expr(state)
		if result.status == 0 {
			mut current_state := state
			mut last_result := result
			for cmd in body {
				last_result = cmd(current_state)
				current_state = PipelineState{
					stdin:  current_state.stdin
					stdout: last_result.stdout
					stderr: last_result.stderr
					status: last_result.status
					err:    last_result.err
				}
				if last_result.status != 0 {
					break
				}
			}
			return last_result
		}
		return result
	}
}
