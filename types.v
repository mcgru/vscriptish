module vscriptish

// ============================================================================
// Core Types
// ============================================================================

// StatusCode represents the exit status of a command
pub type StatusCode = int

// CommandResult holds the result of a command execution
pub struct CommandResult {
pub:
	stdout string
	stderr string
	status StatusCode
	err    string
}

// PipelineState holds the state for command execution
pub struct PipelineState {
pub:
	stdin  string
	stdout string
	stderr string
	status StatusCode
	err    string
}

// Pipeline represents a shell pipeline
pub struct Pipeline {
pub:
	state              PipelineState
	commands           []Command
	stdout_to_devnull  bool
	stderr_to_devnull  bool
	stderr_to_stdout   bool
	stdout_to_stderr   bool
	append_to_file     string
	overwrite_file     string
}

// Command represents a shell-like command
pub type Command = fn (PipelineState) CommandResult
