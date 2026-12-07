package main

// What stands between a connection and the handlers: plain HTTP on the HTTPS port, the connection cap, and the
// limits by address (section 12).

import (
	"bufio"
	"fmt"
	"io"
	"net"
	"net/http"
	"strings"
	"sync"
	"time"
)

// capped: a listener that holds at most n connections open, as golang.org/x/net/netutil's LimitListener does.
type capped struct {
	net.Listener
	slots chan struct{}
}

func capListener(l net.Listener, n int) net.Listener { return &capped{l, make(chan struct{}, n)} }

func (c *capped) Accept() (net.Conn, error) {
	c.slots <- struct{}{}
	conn, err := c.Listener.Accept()
	if err != nil {
		<-c.slots
		return nil, err
	}
	return &cappedConn{Conn: conn, release: func() { <-c.slots }}, nil
}

type cappedConn struct {
	net.Conn
	once    sync.Once
	release func()
}

func (c *cappedConn) Close() error {
	err := c.Conn.Close()
	c.once.Do(c.release)
	return err
}

// plainOrTLS: the HTTPS listener's connections, each sorted by its first byte (0x16 begins a TLS handshake). A plain
// HTTP request (the .local name typed without https://, M3) gets a 308 to the listener's own name and port when it
// is a GET or HEAD for one of the listener's names and carries no Authorization; anything else is refused, and
// nothing in plain HTTP reaches the API (section 11).
type plainOrTLS struct {
	net.Listener
	host, base string // the listener's own Host, and https://<name>:<port>
	logf       func(string, ...any)
	conns      chan net.Conn
	err        chan error
}

type peeked struct {
	net.Conn
	r *bufio.Reader
}

func (c peeked) Read(b []byte) (int, error) { return c.r.Read(b) }

func sortPlain(l net.Listener, host, base string, logf func(string, ...any)) net.Listener {
	t := &plainOrTLS{Listener: l, host: host, base: base, logf: logf, conns: make(chan net.Conn),
		err: make(chan error, 1)}
	go func() {
		for {
			c, err := l.Accept()
			if err != nil {
				t.err <- err
				return
			}
			go t.sort(c)
		}
	}()
	return t
}

func (t *plainOrTLS) Accept() (net.Conn, error) {
	select {
	case c := <-t.conns:
		return c, nil
	case err := <-t.err:
		t.err <- err
		return nil, err
	}
}

func (t *plainOrTLS) sort(c net.Conn) {
	r := bufio.NewReader(c)
	c.SetReadDeadline(time.Now().Add(10 * time.Second))
	first, err := r.Peek(1)
	if err != nil {
		c.Close()
		return
	}
	if first[0] == 0x16 {
		// the read deadline stays: the HTTP server sets its own for the handshake once it takes the connection
		t.conns <- peeked{c, r}
		return
	}
	defer c.Close()
	req, err := http.ReadRequest(bufio.NewReader(io.LimitReader(r, 16<<10)))
	if err != nil {
		return
	}
	status, location, words := 400, "", wordsUseHTTPS
	switch {
	case !strings.EqualFold(req.Host, t.host):
		words = "Refused."
	case (req.Method == http.MethodGet || req.Method == http.MethodHead) && req.Header.Get("Authorization") == "":
		status, location = 308, t.base+req.URL.RequestURI()
	}
	head := fmt.Sprintf("HTTP/1.1 %d %s\r\nConnection: close\r\nCache-Control: no-store\r\n", status,
		http.StatusText(status))
	if location != "" {
		fmt.Fprintf(c, "%sLocation: %s\r\nContent-Length: 0\r\n\r\n", head, location)
	} else {
		fmt.Fprintf(c, "%sContent-Type: text/plain; charset=utf-8\r\nContent-Length: %d\r\n\r\n%s\n", head,
			len(words)+1, words)
	}
	t.logf("https-plain %s %s %d", req.Method, req.URL.Path, status)
}

// limiter: requests allowed per address, a bucket each, refilled at a steady rate; an address that has spent its
// bucket waits, and no other address does (section 12).
type limiter struct {
	mu    sync.Mutex
	burst float64
	every time.Duration
	seen  map[string]*bucket
}

type bucket struct {
	tokens float64
	at     time.Time
}

func newLimiter(burst int, every time.Duration) *limiter {
	return &limiter{burst: float64(burst), every: every, seen: map[string]*bucket{}}
}

func (l *limiter) allow(addr string, now time.Time) bool {
	l.mu.Lock()
	defer l.mu.Unlock()
	b := l.seen[addr]
	if b == nil {
		if len(l.seen) > 4096 { // forget addresses whose buckets are full again
			for a, o := range l.seen {
				if now.Sub(o.at) > time.Duration(l.burst)*l.every {
					delete(l.seen, a)
				}
			}
		}
		b = &bucket{tokens: l.burst, at: now}
		l.seen[addr] = b
	}
	b.tokens += float64(now.Sub(b.at)) / float64(l.every)
	if b.tokens > l.burst {
		b.tokens = l.burst
	}
	b.at = now
	if b.tokens < 1 {
		return false
	}
	b.tokens--
	return true
}

func remoteIP(r *http.Request) string {
	h, _, err := net.SplitHostPort(r.RemoteAddr)
	if err != nil {
		return r.RemoteAddr
	}
	return h
}
