package main

// What Auster's own address needs that the suite's tests of the program (T271, T272) cannot reach: a listener that stops
// while it serves, this Mac's real addresses by port, and the looks one by one. T271 and T272 run these.

import (
	"os"
	"os/exec"
	"strconv"
	"strings"
	"syscall"
	"testing"
	"time"
)

func TestWords(t *testing.T) {
	for line, want := range map[string]string{
		"Using interface 20": "",
		"Registering Service auster-abc234._auster._tcp.local host auster-abc234.local port 8485": "",
		"DATE: ---Wed 16 Dec 2026---":  "",
		"21:09:44.213  ...STARTING...": "",
		"21:09:44.929  Got a reply for service auster-abc234._auster._tcp.local.: Name now registered and active":     "",
		"21:09:44.929  Got a reply for service auster-abc234._auster._tcp.local.: Name in use, please choose another": "",
		"21:09:44.929  Got a reply for record auster-abc234.local: Name now registered and active":                    sayYes,
		"21:09:44.929  Got a reply for record auster-abc234.local: Name in use, please choose another":                sayInUse,
		"21:09:44.929  Got a reply for record auster-abc234.local: Error -65570":                                      sayFailed,
	} {
		if got := words(line); got != want {
			t.Errorf("%q: %q, not %q", line, got, want)
		}
	}
}

func TestLook(t *testing.T) {
	const own, other = "10.0.0.5", "10.0.0.77"
	for _, c := range []struct {
		label string
		looks [][]string
		ends  int // the look it ends at, 0 for none
	}{
		{"there", [][]string{{own}, {own}, {own}}, 0},
		{"there, beside another", [][]string{{other, own}, {own, other}, {other, own}}, 0},
		{"gone once", [][]string{{own}, {other}, {own}, {own}}, 0},
		{"gone twice, not in a row", [][]string{{other}, {own}, {other}, {own}}, 0},
		{"gone twice in a row", [][]string{{own}, {other}, {other}}, 3},
		{"gone, and nowhere to go", [][]string{{}, {}, {}, {"169.254.7.7"}, {"203.0.113.7"}}, 0},
		{"gone, then somewhere to go", [][]string{{}, {}, {}, {other}}, 4},
	} {
		f, at := follower{addr: own}, 0
		for i, l := range c.looks {
			if f.look(l) {
				at = i + 1
				break
			}
		}
		if at != c.ends {
			t.Errorf("%s: it ended at look %d, not %d", c.label, at, c.ends)
		}
	}
}

func TestAddresses(t *testing.T) {
	got, err := addresses([]string{"lo0"}, "")
	if err != nil || !contains(got, "127.0.0.1") {
		t.Errorf("lo0's addresses: %v, %v", got, err)
	}
	if got, err = addresses([]string{"en0", "en1"}, ""); err != nil || contains(got, "127.0.0.1") {
		t.Errorf("a device that is not among the ports counts: %v, %v", got, err)
	}
}

// TestFailEndsTheChild: a listener that stops ends the program, and its dns-sd with it. The program is this test, run again.
func TestFailEndsTheChild(t *testing.T) {
	if os.Getenv("AUSTER_TEST_FAIL") == "1" {
		announcing = newAnnouncer("/bin/sleep", []string{"60"}, time.Minute, time.Minute, func(string) {}, func(string, ...any) {})
		go announcing.run()
		for {
			time.Sleep(10 * time.Millisecond)
			announcing.mu.Lock()
			c := announcing.child
			announcing.mu.Unlock()
			if c != nil {
				os.Stdout.WriteString("child " + strconv.Itoa(c.Pid) + "\n")
				fail(func(string, ...any) {}, "a listener stopped")
			}
		}
	}
	c := exec.Command(os.Args[0], "-test.run=^TestFailEndsTheChild$")
	c.Env = append(os.Environ(), "AUSTER_TEST_FAIL=1")
	out, err := c.Output()
	if err == nil {
		t.Fatal("the program did not end with a fault")
	}
	_, s, _ := strings.Cut(string(out), "child ")
	pid, err := strconv.Atoi(strings.TrimSpace(s))
	if err != nil {
		t.Fatalf("no child: %q", out)
	}
	for i := 0; i < 20; i++ {
		if syscall.Kill(pid, 0) != nil {
			return
		}
		time.Sleep(100 * time.Millisecond)
	}
	syscall.Kill(pid, syscall.SIGKILL)
	t.Error("the child runs on after the program")
}
