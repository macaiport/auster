// Phase 4 of Auster, by hand (docs/plans/front-door.md, section 4, M6): a front door of about fifty lines, to
// measure what a proxy most often gets wrong before the real one is built. It passes every request to the engine
// with the engine's key added, and logs each one's listener, method, path, status, bytes and time (never a header
// or a query). It listens over HTTPS with a test certificate and in plain HTTP on the loopback address, as the
// plan's front door does. Go's standard library only. Not Auster's front door, which is built in door/.
//
//	proto -engine <URL> -key <file> [-http <addr>] [-https <addr> -cert <file> -tlskey <file>]
package main

import (
	"flag"
	"log"
	"net/http"
	"net/http/httputil"
	"net/url"
	"os"
	"strings"
	"time"
)

type recorder struct {
	http.ResponseWriter
	status, bytes int
}

func (r *recorder) WriteHeader(s int) { r.status = s; r.ResponseWriter.WriteHeader(s) }
func (r *recorder) Write(b []byte) (int, error) {
	n, err := r.ResponseWriter.Write(b)
	r.bytes += n
	return n, err
}
func (r *recorder) Unwrap() http.ResponseWriter { return r.ResponseWriter }

func main() {
	engine := flag.String("engine", "", "the engine's base URL")
	keyFile := flag.String("key", "", "a file whose first line is the engine's key")
	httpAddr := flag.String("http", "", "a plain HTTP address to listen at")
	httpsAddr := flag.String("https", "", "an HTTPS address to listen at")
	cert := flag.String("cert", "", "the HTTPS listener's certificate")
	tlsKey := flag.String("tlskey", "", "the HTTPS listener's key")
	flag.Parse()
	target, err := url.Parse(*engine)
	if err != nil {
		log.Fatal(err)
	}
	k, err := os.ReadFile(*keyFile)
	if err != nil {
		log.Fatal(err)
	}
	key := strings.TrimSpace(strings.SplitN(string(k), "\n", 2)[0])
	proxy := &httputil.ReverseProxy{Rewrite: func(r *httputil.ProxyRequest) {
		r.SetURL(target)
		r.Out.Header.Set("Authorization", "Bearer "+key)
	}}
	h := http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		t0, via := time.Now(), "http"
		if r.TLS != nil {
			via = "https"
		}
		rec := &recorder{ResponseWriter: w, status: http.StatusOK}
		proxy.ServeHTTP(rec, r)
		log.Printf("%s %s %s %d %d %.3f", via, r.Method, r.URL.Path, rec.status, rec.bytes, time.Since(t0).Seconds())
	})
	errs := make(chan error)
	if *httpAddr != "" {
		go func() { errs <- http.ListenAndServe(*httpAddr, h) }()
	}
	if *httpsAddr != "" {
		go func() { errs <- http.ListenAndServeTLS(*httpsAddr, *cert, *tlsKey, h) }()
	}
	log.Fatal(<-errs)
}
