// The downloaded app's program, Contents/MacOS/Auster (docs/plans/mac-download.md, section 3): it finds its own
// bundle, runs /bin/bash on the bundle's Contents/Resources/open.sh as its child, with standard input from /dev/null
// and a fixed environment, and exits with its code; a missing open.sh exits 1. The hardened runtime closes injection
// into this program, and the fixed environment closes it one layer down: only HOME, USER, LOGNAME, TMPDIR and LANG
// are passed from its own, with PATH=/usr/bin:/bin:/usr/sbin:/sbin, so that BASH_ENV, AU_* and anything set with
// `launchctl setenv` never reach bash. Go's standard library only; built by tools/build-download, arm64 only.
package main

import (
	"errors"
	"os"
	"os/exec"
	"path/filepath"
)

// passed: what reaches open.sh from this program's own environment, beside the fixed PATH
var passed = []string{"HOME", "USER", "LOGNAME", "TMPDIR", "LANG"}

func main() {
	exe, err := os.Executable()
	if err != nil {
		os.Exit(1)
	}
	os.Exit(run(script(exe)))
}

// script: the bundle's open.sh, for the program at exe, <bundle>/Contents/MacOS/Auster
func script(exe string) string {
	return filepath.Join(filepath.Dir(exe), "..", "Resources", "open.sh")
}

// run: open.sh run by /bin/bash, and the code this program exits with
func run(sh string) int {
	if fi, err := os.Lstat(sh); err != nil || !fi.Mode().IsRegular() {
		return 1
	}
	env := []string{"PATH=/usr/bin:/bin:/usr/sbin:/sbin"}
	for _, k := range passed {
		if v, ok := os.LookupEnv(k); ok {
			env = append(env, k+"="+v)
		}
	}
	cmd := exec.Command("/bin/bash", sh)
	cmd.Env = env
	cmd.Stdout, cmd.Stderr = os.Stdout, os.Stderr // standard input stays nil: /dev/null
	err := cmd.Run()
	var ee *exec.ExitError
	if err == nil {
		return 0
	}
	if errors.As(err, &ee) && ee.ExitCode() > 0 {
		return ee.ExitCode()
	}
	return 1
}
