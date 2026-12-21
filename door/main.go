// The front door of Auster (docs/plans/front-door.md): pairing, TLS and accounts in front of llama.cpp's
// llama-server, which listens on 127.0.0.1 alone. Go's standard library only. Started by the door job
// (common/auster-door, launchd's local.auster.door) with its listeners:
//
//		frontdoor --data <data root> --name <name>.local --https <address>:<port> --trust <address>:<port>|none
//		  --loopback <port> --engine 127.0.0.1:<port> --recipe <recipe id> --bound <file>
//		  [--boot <this boot's session>] [--mac <the name the household gave the Mac>]
//		  [--announcer <dns-sd> --device <network device> --again <seconds> --silence <seconds>]
//		  [--look <seconds> --ports <device,device>] [--addresses <file, the tests'>]
//
//	  - HTTPS at the home address: the chat page, the API and pairing, for paired devices, with the certificate the
//	    Mac's own authority signed (door/tls/server.crt); plain HTTP on its port gets a redirect or a refusal.
//	  - The trust listener, plain HTTP at the old port on the recorded home address: the trust step and nothing of
//	    the API; none away from home.
//	  - The loopback listener, 127.0.0.1 at the old port: the Mac's own browser, by `auster open`.
//
// Each listener is bound to its own address, never every address, and answers only to its own names. Ports may be
// 0 (the tests), and the ports bound are written to --bound as a record, with what the announcement has come to.
// While it runs, its child, --announcer, announces the name at the HTTPS listener's address, on that address's network
// device alone, and is started again --again seconds after it ends; with no word about the address --silence seconds
// after its start it has failed. Every --look seconds the program looks for its address among those of the Mac's --ports,
// and it ends when the address has gone and a port has another, so that the job finds the new one (follow.go).
// It logs to the data root's logs/door.log,
// capped, never a question, an answer, a code or a credential, and nothing of a conversation kept on the Mac: no id,
// name or text, and no path of its file, which is named by it (docs/plans/history.md, section 6).
package main

import (
	"crypto/tls"
	"encoding/pem"
	"errors"
	"flag"
	"fmt"
	"io"
	"log"
	"net"
	"net/http"
	"os"
	"os/signal"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"sync"
	"syscall"
	"time"
)

const (
	logCap   = 1 << 20 // logs/door.log stops here; the door job sets it aside at its start
	connsMax = 256     // connections open at once, each listener
)

// capWriter: appends to the log until it reaches its cap, then drops what comes.
type capWriter struct {
	mu   sync.Mutex
	f    *os.File
	size int64
}

func (c *capWriter) Write(b []byte) (int, error) {
	c.mu.Lock()
	defer c.mu.Unlock()
	if c.f == nil || c.size+int64(len(b)) > logCap {
		return len(b), nil
	}
	n, err := c.f.Write(b)
	c.size += int64(n)
	return n, err
}

func openLog(path string) *capWriter {
	f, err := os.OpenFile(path, os.O_WRONLY|os.O_APPEND|os.O_CREATE, 0o600)
	if err != nil {
		return &capWriter{}
	}
	fi, _ := f.Stat()
	return &capWriter{f: f, size: fi.Size()}
}

var announcing *announcer // ended with the program, however it ends

func fail(logf func(string, ...any), format string, a ...any) {
	logf(format, a...)
	fmt.Fprintf(os.Stderr, "frontdoor: "+format+"\n", a...)
	announcing.end()
	os.Exit(1)
}

func splitAddr(s string) (string, int, error) {
	h, p, err := net.SplitHostPort(s)
	if err != nil {
		return "", 0, err
	}
	n, err := strconv.Atoi(p)
	if err != nil || n < 0 || n > 65535 || net.ParseIP(h) == nil {
		return "", 0, errors.New("not an address and a port: " + s)
	}
	return h, n, nil
}

func main() {
	data := flag.String("data", "", "the data root")
	name := flag.String("name", "", "the Mac's .local name")
	httpsAt := flag.String("https", "", "the HTTPS listener's address and port")
	trustAt := flag.String("trust", "", "the trust listener's address and port, or none")
	loopPort := flag.Int("loopback", -1, "the loopback listener's port on 127.0.0.1")
	engineAt := flag.String("engine", "", "the engine's address and port")
	recipe := flag.String("recipe", "", "the serving recipe's id")
	bound := flag.String("bound", "", "the file where the ports bound are written")
	boot := flag.String("boot", "", "this boot's session, as the engine's start record gives it")
	mac := flag.String("mac", "", "the Mac's name in its System Settings")
	announce := flag.String("announcer", "", "macOS's dns-sd, which announces the name; none when not given")
	device := flag.String("device", "", "the network device the name is announced on, the HTTPS listener's")
	again := flag.Int("again", 60, "the seconds from the announcer's end to its next start")
	silence := flag.Int("silence", 30, "the seconds the announcer may take to its first word about the address")
	every := flag.Int("look", 0, "the seconds between looks at the Mac's addresses; 0 for none")
	portList := flag.String("ports", "", "the Mac's Wi-Fi and wired ports, by device, a comma between")
	addrFile := flag.String("addresses", "", "a file of addresses in place of the Mac's own (the tests)")
	testLimits := flag.String("history-test-limits", "",
		"the history store's limits and days, for the tests only (docs/plans/history.md, section 8)")
	flag.Parse()

	stderr := func(format string, a ...any) { fmt.Fprintf(os.Stderr, "frontdoor: "+format+"\n", a...) }
	if *data == "" || *bound == "" || !regexp.MustCompile(`^r[a-z2-7]{12}$`).MatchString(*recipe) ||
		!regexp.MustCompile(`^[A-Za-z0-9-]{1,63}\.local$`).MatchString(*name) || *loopPort < 0 || *loopPort > 65535 ||
		*again < 1 || *silence < 1 || *every < 0 ||
		(*announce != "" && !regexp.MustCompile(`^[a-z][a-z0-9]{0,15}$`).MatchString(*device)) {
		stderr("usage: frontdoor --data DIR --name NAME.local --https ADDR:PORT --trust ADDR:PORT|none " +
			"--loopback PORT --engine ADDR:PORT --recipe ID --bound FILE [--boot SESSION] [--mac NAME] " +
			"[--announcer PATH --device DEVICE --again SECONDS --silence SECONDS] [--look SECONDS --ports DEVICE,DEVICE]")
		os.Exit(2)
	}
	lw := openLog(filepath.Join(*data, "logs", "door.log"))
	logger := log.New(lw, "", 0)
	logf := func(format string, a ...any) {
		logger.Printf("%s frontdoor: %s", time.Now().UTC().Format("2006-01-02T15:04:05Z"), fmt.Sprintf(format, a...))
	}
	st := store{door: filepath.Join(*data, "door")}

	httpsAddr, httpsPort, err := splitAddr(*httpsAt)
	if err != nil {
		fail(logf, "--https: %v", err)
	}
	trustAddr, trustPort := "", 0
	if *trustAt != "none" {
		if trustAddr, trustPort, err = splitAddr(*trustAt); err != nil {
			fail(logf, "--trust: %v", err)
		}
	}
	if _, _, err := splitAddr(*engineAt); err != nil {
		fail(logf, "--engine: %v", err)
	}
	keys, err := os.ReadFile(st.path("engine.keys"))
	key, _, _ := strings.Cut(string(keys), "\n")
	if err != nil || !reHex32.MatchString(key) {
		fail(logf, "door/engine.keys holds no key on its first line")
	}
	cert, err := tls.LoadX509KeyPair(st.path("tls", "server.crt"), st.path("tls", "server.key"))
	if err != nil {
		fail(logf, "the certificate cannot be read: %v", err)
	}
	rootPEM, err := os.ReadFile(st.path("tls", "root.crt"))
	blk, _ := pem.Decode(rootPEM)
	if err != nil || blk == nil || blk.Type != "CERTIFICATE" {
		fail(logf, "door/tls/root.crt holds no certificate")
	}

	lname := strings.ToLower(*name)
	d := &door{st: st, name: lname, mac: macName(*mac), rootDER: blk.Bytes, logf: logf, now: time.Now,
		pairLimit: newLimiter(10, 6*time.Second), trustedLimit: newLimiter(30, time.Second)}
	lim, err := parseLimits(*testLimits)
	if err != nil {
		fail(logf, "--history-test-limits: %v", err)
	}
	d.hist = newHistory(filepath.Join(*data, "history"), st, lim, time.Now, logf)
	go d.hist.run()
	d.eng = newEngine(*engineAt, key, *recipe, st, logf)
	d.eng.start, d.eng.boot = filepath.Join(*data, "builds", *recipe, "start"), *boot
	d.eng.judge = d.hist.judge

	listen := func(addr string, port int) net.Listener {
		l, err := net.Listen("tcp", net.JoinHostPort(addr, strconv.Itoa(port)))
		if err != nil {
			fail(logf, "cannot listen at %s port %d: %v", addr, port, err)
		}
		return l
	}
	portOf := func(l net.Listener) int { return l.Addr().(*net.TCPAddr).Port }
	server := func(h http.Handler) *http.Server {
		return &http.Server{Handler: h, ReadHeaderTimeout: 10 * time.Second, IdleTimeout: 120 * time.Second,
			MaxHeaderBytes: 16 << 10, ErrorLog: log.New(io.Discard, "", 0)}
	}
	errs := make(chan error, 3)

	hl := listen(httpsAddr, httpsPort)
	d.httpsPort = portOf(hl)
	hostHTTPS := fmt.Sprintf("%s:%d", lname, d.httpsPort)
	var tl net.Listener
	if trustAddr != "" {
		tl = listen(trustAddr, trustPort)
		d.trustPrt = portOf(tl)
	}
	ll := listen("127.0.0.1", *loopPort)
	loop := portOf(ll)

	hs := server(&listener{d: d, kind: kindHTTPS, hosts: []string{hostHTTPS},
		origins: []string{"https://" + hostHTTPS}, cookie: "__Host-auster"})
	hs.TLSConfig = &tls.Config{MinVersion: tls.VersionTLS12, Certificates: []tls.Certificate{cert}}
	go func() {
		errs <- hs.ServeTLS(sortPlain(capListener(hl, connsMax), hostHTTPS, "https://"+hostHTTPS, logf), "", "")
	}()
	if tl != nil {
		names := []string{fmt.Sprintf("%s:%d", trustAddr, d.trustPrt), fmt.Sprintf("%s:%d", lname, d.trustPrt)}
		ts := server(&listener{d: d, kind: kindTrust, hosts: names,
			origins: []string{"http://" + names[0], "http://" + names[1]}})
		go func() { errs <- ts.Serve(capListener(tl, connsMax)) }()
	}
	hostLoop := fmt.Sprintf("127.0.0.1:%d", loop)
	ls := server(&listener{d: d, kind: kindLoopback, hosts: []string{hostLoop},
		origins: []string{"http://" + hostLoop}, cookie: "auster-local"})
	go func() { errs <- ls.Serve(capListener(ll, connsMax)) }()

	trustRec := "-"
	if tl != nil {
		trustRec = strconv.Itoa(d.trustPrt)
	}
	record := func(announced string) error {
		return writeRecord(*bound, "https", strconv.Itoa(d.httpsPort), "trust", trustRec, "loopback",
			strconv.Itoa(loop), "pid", strconv.Itoa(os.Getpid()), "announced", announced)
	}
	if err := record(sayNot); err != nil {
		fail(logf, "cannot write %s: %v", *bound, err)
	}
	logf("listening: HTTPS at %s port %d, trust page at %s, loopback port %d; the engine at %s",
		httpsAddr, d.httpsPort, map[bool]string{true: trustAddr + " port " + trustRec, false: "nowhere"}[tl != nil],
		loop, *engineAt)

	if *announce != "" {
		last := sayNot
		announcing = newAnnouncer(*announce, announceArgs(*device, lname, httpsAddr, d.httpsPort),
			time.Duration(*again)*time.Second, time.Duration(*silence)*time.Second, func(state string) {
				if state != last {
					last = state
					logf("the announcement of %s at %s: %s", lname, httpsAddr, state)
					if err := record(state); err != nil { // it serves all the same
						logf("cannot write %s: %v", *bound, err)
					}
				}
			}, logf)
	}
	stop := make(chan os.Signal, 1)
	signal.Notify(stop, syscall.SIGTERM, syscall.SIGINT, syscall.SIGHUP)
	go func() {
		<-stop
		announcing.end()
		os.Exit(0)
	}()
	if announcing != nil {
		go announcing.run()
	}
	if *every > 0 {
		go func() {
			f := follower{addr: httpsAddr}
			for {
				time.Sleep(time.Duration(*every) * time.Second)
				all, err := addresses(strings.Split(*portList, ","), *addrFile)
				if err != nil {
					continue
				}
				was := f.gone
				end := f.look(all)
				if f.gone > 0 {
					logf("%s is not among this Mac's addresses: look %d", httpsAddr, f.gone)
				} else if was > 0 {
					logf("%s is among this Mac's addresses again", httpsAddr)
				}
				if end {
					logf("this Mac has another address: ending, for the job to start at it")
					announcing.end()
					os.Exit(0)
				}
			}
		}()
	}
	go func() {
		for {
			st.sweepCodes(time.Now())
			time.Sleep(time.Minute)
		}
	}()
	err = <-errs
	fail(logf, "a listener stopped: %v", err)
}
