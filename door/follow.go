package main

// Auster's own address on the home network (docs/plans/own-address.md): the name announced by macOS's dns-sd, a child
// of this program, and the look at the Mac's own addresses, by which the program ends when the Mac has moved to another.

import (
	"bufio"
	"io"
	"net"
	"os"
	"os/exec"
	"strconv"
	"strings"
	"sync"
	"time"
)

// What an announcement has come to, as door/bound's `announced` line gives it.
const (
	sayNot    = "no"     // not announced, or not yet
	sayYes    = "yes"    // the name is this Mac's
	sayInUse  = "in-use" // another device answers for the name
	sayFailed = "failed" // macOS refused it, or dns-sd said nothing, ended, or is not there
)

// announcer: dns-sd, started with the network device, the name, the port and the address, its words read, started again
// when it ends.
type announcer struct {
	path  string
	args  []string
	again time.Duration // the shortest time from one end to the next start
	soon  time.Duration // the wait after a first "in use", which may be this front door's own last announcement
	mute  time.Duration // the longest from a start to the first word about the address
	tell  func(string)
	logf  func(string, ...any)

	mu    sync.Mutex
	child *os.Process
	ended bool
}

// announceArgs: -i first, since dns-sd takes it nowhere else; the service is named as the address is, so that two
// Austers in one home do not claim one name.
func announceArgs(device, name, addr string, port int) []string {
	return []string{"-i", device, "-P", strings.TrimSuffix(name, ".local"), "_auster._tcp", "local", strconv.Itoa(port),
		name, addr}
}

func newAnnouncer(path string, args []string, again, mute time.Duration, tell func(string),
	logf func(string, ...any)) *announcer {
	return &announcer{path: path, args: args, again: again, soon: min(5*time.Second, again), mute: mute, tell: tell,
		logf: logf}
}

// words: what one line of dns-sd's says of the address record; "" when it says nothing of it.
func words(line string) string {
	switch {
	case !strings.Contains(line, "Got a reply for record "):
		return ""
	case strings.Contains(line, "Name now registered and active"):
		return sayYes
	case strings.Contains(line, "Name in use"):
		return sayInUse
	case strings.Contains(line, ": Error "):
		return sayFailed
	}
	return ""
}

// once: one run of dns-sd, from its start to its end; what its last words came to, and whether the name was this Mac's
// in between.
func (a *announcer) once() (last string, had bool) {
	r, w, err := os.Pipe()
	if err != nil {
		return sayFailed, false
	}
	defer r.Close()
	c := exec.Command(a.path, a.args...)
	c.Stdout, c.Stderr = w, w
	a.mu.Lock()
	if a.ended {
		a.mu.Unlock()
		w.Close()
		return sayNot, false
	}
	err = c.Start()
	if err == nil {
		a.child = c.Process
	}
	a.mu.Unlock()
	w.Close()
	if err != nil {
		a.logf("the announcement could not be started: %v", err)
		return sayFailed, false
	}
	// Working, it is silent after its first word about the address; before it, it can be silent only so long.
	silent := time.AfterFunc(a.mute, func() {
		a.logf("dns-sd said nothing of the address in %v", a.mute)
		c.Process.Kill()
		r.Close() // the read below ends now, whoever else holds the other end
	})
	last = sayFailed
	s := bufio.NewScanner(io.LimitReader(r, 1<<20))
	for s.Scan() {
		v := words(s.Text())
		if v != "" {
			silent.Stop()
			last = v
		}
		if v == sayYes {
			had = true
			a.tell(v)
		} else if v != "" { // refused: dns-sd may run on, announcing nothing
			break
		}
	}
	silent.Stop()
	a.mu.Lock()
	c.Process.Kill()
	c.Wait()
	a.child = nil
	a.mu.Unlock()
	if last == sayYes { // registered, and then it ended by itself
		last = sayFailed
	}
	return last, had
}

// run: dns-sd kept running until end. A first "in use" is asked again soon and not told, since the name of a front
// door that has just ended may not be gone yet; a name that was this Mac's in between starts the count again.
func (a *announcer) run() {
	used := 0
	for {
		v, had := a.once()
		a.mu.Lock()
		ended := a.ended
		a.mu.Unlock()
		if ended {
			return
		}
		if had || v != sayInUse {
			used = 0
		}
		wait := a.again
		if v == sayInUse {
			if used++; used == 1 {
				wait = a.soon
				v = sayNot
			}
		}
		a.tell(v)
		time.Sleep(wait)
	}
}

// end: ends dns-sd for good, so that the name goes with this program.
func (a *announcer) end() {
	if a == nil {
		return
	}
	a.mu.Lock()
	defer a.mu.Unlock()
	a.ended = true
	if a.child != nil {
		a.child.Kill()
	}
}

// follower: the looks at the Mac's addresses in a row that did not find the listener's.
type follower struct {
	addr string
	gone int
}

// look: whether to end, given the IPv4 addresses of the Mac's Wi-Fi and wired ports: the listener's own gone at two looks
// in a row, and a private one there to move to.
func (f *follower) look(all []string) bool {
	other := false
	for _, a := range all {
		if a == f.addr {
			f.gone = 0
			return false
		}
		ip := net.ParseIP(a).To4()
		other = other || (ip != nil && ip.IsPrivate()) // as the job's own rule has it (common/auster-door, home_address)
	}
	f.gone++
	return f.gone >= 2 && other
}

// addresses: the IPv4 addresses of the ports, and of no other device of the Mac's: a tunnel, a virtual machine's bridge
// and Internet Sharing's are no place the job could serve at. Or the ones in a file, `<device> <address>` a line, which
// only the tests name.
func addresses(ports []string, file string) (all []string, err error) {
	if file != "" {
		b, err := os.ReadFile(file)
		if err != nil {
			return nil, err
		}
		for _, l := range strings.Split(string(b), "\n") {
			if d, a, ok := strings.Cut(l, " "); ok && contains(ports, d) {
				all = append(all, a)
			}
		}
		return all, nil
	}
	ifs, err := net.Interfaces()
	if err != nil {
		return nil, err
	}
	for _, i := range ifs {
		if !contains(ports, i.Name) {
			continue
		}
		as, err := i.Addrs()
		if err != nil {
			return nil, err
		}
		for _, a := range as {
			if n, ok := a.(*net.IPNet); ok && n.IP.To4() != nil {
				all = append(all, n.IP.To4().String())
			}
		}
	}
	return all, nil
}

func contains(l []string, s string) bool {
	for _, x := range l {
		if x == s {
			return true
		}
	}
	return false
}
