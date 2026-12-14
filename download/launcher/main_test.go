package main

// The launcher's own test (docs/plans/mac-download.md, section 13), run by the release gate's question 14 as `go test -C
// download/launcher ./...`: a made-up bundle whose open.sh writes down what it was given. Its two mutants (the
// environment passed whole; the exit code not passed on) are applied by hand, since tests/run.sh --mutants builds only
// door/.

import (
	"os"
	"path/filepath"
	"strings"
	"testing"
)

func TestScript(t *testing.T) {
	got := script("/Applications/Auster.app/Contents/MacOS/Auster")
	if got != "/Applications/Auster.app/Contents/Resources/open.sh" {
		t.Fatalf("the program at Contents/MacOS/Auster looks for %s", got)
	}
}

func TestRun(t *testing.T) {
	d := t.TempDir()
	res := filepath.Join(d, "Auster.app", "Contents", "Resources")
	if err := os.MkdirAll(res, 0o755); err != nil {
		t.Fatal(err)
	}
	sh := filepath.Join(res, "open.sh")
	if err := os.WriteFile(sh, []byte("/usr/bin/env > \"$TMPDIR/env\"\n/bin/cat > \"$TMPDIR/input\"\nexit 7\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	marker := filepath.Join(d, "bash-env-ran")
	if err := os.WriteFile(filepath.Join(d, "bash-env"), []byte("/usr/bin/touch '"+marker+"'\n"), 0o644); err != nil {
		t.Fatal(err)
	}
	t.Setenv("BASH_ENV", filepath.Join(d, "bash-env"))
	t.Setenv("AU_CURL", "/usr/bin/false")
	t.Setenv("TMPDIR", d)
	t.Setenv("HOME", "/the home")
	t.Setenv("PATH", "/nonexistent")

	if rc := run(sh); rc != 7 {
		t.Fatalf("open.sh exited 7, and the launcher %d", rc)
	}
	b, err := os.ReadFile(filepath.Join(d, "env"))
	if err != nil {
		t.Fatalf("open.sh did not run: %v", err)
	}
	var names []string
	for _, l := range strings.Split(strings.TrimSpace(string(b)), "\n") {
		names = append(names, strings.SplitN(l, "=", 2)[0])
		if strings.HasPrefix(l, "PATH=") && l != "PATH=/usr/bin:/bin:/usr/sbin:/sbin" {
			t.Errorf("open.sh was given %s", l)
		}
	}
	for _, n := range names {
		switch n {
		case "HOME", "TMPDIR", "PATH", "USER", "LOGNAME", "LANG", "PWD", "SHLVL", "_":
		default:
			t.Errorf("open.sh was given %s, which the launcher does not pass", n)
		}
	}
	if !strings.Contains(string(b), "HOME=/the home\n") || !strings.Contains(string(b), "TMPDIR="+d+"\n") {
		t.Errorf("open.sh was not given HOME and TMPDIR: %s", b)
	}
	if _, err := os.Stat(marker); err == nil {
		t.Error("bash read BASH_ENV")
	}
	if in, err := os.ReadFile(filepath.Join(d, "input")); err != nil || len(in) != 0 {
		t.Errorf("open.sh's input was not empty: %q, %v", in, err)
	}
}

func TestMissing(t *testing.T) {
	d := t.TempDir()
	if rc := run(filepath.Join(d, "open.sh")); rc != 1 {
		t.Fatalf("a missing open.sh: the launcher exited %d", rc)
	}
	if err := os.Mkdir(filepath.Join(d, "open.sh"), 0o755); err != nil {
		t.Fatal(err)
	}
	if rc := run(filepath.Join(d, "open.sh")); rc != 1 {
		t.Fatalf("an open.sh that is a folder: the launcher exited %d", rc)
	}
}
