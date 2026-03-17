func MkDir(dir string, perm os.FileMode) Pipe {
	return func(s *State) error {
		return os.Mkdir(s.Path(dir), perm)
	}
}

// This implements a trivial echo-like function:

func Echo(str string) Pipe {
        return TaskFunc(func(s *State) error {
                _, err := s.Stdout.Write([]byte(str))
                return err
        })
}
