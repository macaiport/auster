package main

// The front door's records under the data root's door/ (docs/plans/front-door.md, section 9a). Bash and this program
// each make or delete whole files, by rename or by unlinking, and never change a file the other writes. Every record
// is `auster-record 1`, then lines of a key, a tab and a value; a record in a newer format, a link, a folder or a
// file too long is read as absent.

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
	"errors"
	"fmt"
	"io/fs"
	"os"
	"path/filepath"
	"regexp"
	"strconv"
	"strings"
	"time"
)

const recordMax = 4096

var (
	reDevice  = regexp.MustCompile(`^d[a-z2-7]{12}$`)
	reAccount = regexp.MustCompile(`^a[a-z2-7]{12}$`)
	reSession = regexp.MustCompile(`^[A-Za-z0-9_-]{11}$`)
	reHex64   = regexp.MustCompile(`^[0-9a-f]{64}$`)
	reHex32   = regexp.MustCompile(`^[0-9a-f]{32}$`)
	// AU_RE_LABEL in common/auster: every label written or printed (section 8)
	reLabel = regexp.MustCompile(`^[A-Za-z0-9][A-Za-z0-9 ,:'.-]{0,39}$`)
)

type store struct{ door string } // the data root's door/

func (s store) path(parts ...string) string {
	return filepath.Join(append([]string{s.door}, parts...)...)
}

// readRecord: the record at path as its keys and values, or nil when it is absent or not a record of format 1.
func readRecord(path string) map[string]string {
	fi, err := os.Lstat(path)
	if err != nil || !fi.Mode().IsRegular() || fi.Size() > recordMax {
		return nil
	}
	b, err := os.ReadFile(path)
	if err != nil || len(b) == 0 || b[len(b)-1] != '\n' {
		return nil
	}
	lines := strings.Split(string(b[:len(b)-1]), "\n")
	if lines[0] != "auster-record 1" {
		return nil
	}
	rec := map[string]string{}
	for _, l := range lines[1:] {
		k, v, ok := strings.Cut(l, "\t")
		if !ok || k == "" {
			return nil
		}
		rec[k] = v
	}
	return rec
}

// writeRecord: the record by a temporary file in the same folder and a rename, mode 0600.
func writeRecord(path string, kv ...string) error {
	var b strings.Builder
	b.WriteString("auster-record 1\n")
	for i := 0; i+1 < len(kv); i += 2 {
		b.WriteString(kv[i] + "\t" + kv[i+1] + "\n")
	}
	tmp := filepath.Join(filepath.Dir(path), fmt.Sprintf(".%s.new.%d", filepath.Base(path), os.Getpid()))
	if err := os.WriteFile(tmp, []byte(b.String()), 0o600); err != nil {
		return err
	}
	if err := os.Rename(tmp, path); err != nil {
		os.Remove(tmp)
		return err
	}
	return nil
}

func isFile(path string) bool {
	fi, err := os.Lstat(path)
	return err == nil && fi.Mode().IsRegular()
}

func hashHex(s string) string {
	h := sha256.Sum256([]byte(s))
	return hex.EncodeToString(h[:])
}

func randomBytes(n int) []byte {
	b := make([]byte, n)
	if _, err := rand.Read(b); err != nil {
		panic(err) // crypto/rand does not fail on macOS
	}
	return b
}

// mint: an id as tools/mint-id makes one, the kind's letter and 12 characters of lowercase base32 from 60 bits.
func mint(kind byte) string {
	b := randomBytes(8)
	var v uint64
	for _, c := range b {
		v = v<<8 | uint64(c)
	}
	v >>= 4
	const alphabet = "abcdefghijklmnopqrstuvwxyz234567"
	id := []byte{kind}
	for i := 11; i >= 0; i-- {
		id = append(id, alphabet[(v>>(5*uint(i)))&31])
	}
	return string(id)
}

// device: what a good credential names.
type device struct {
	hash, id, account, kind string
	probe                   bool
	network                 bool // `reach network`: good on every listener; anything else, the loopback listener alone
}

// lookup: the device a credential names while its record and its account's both exist (section 9a), or nil. The
// credential is 64 hex characters; anything else names nothing. Its account is accountOf's.
func (s store) lookup(cred string) *device {
	if !reHex64.MatchString(cred) {
		return nil
	}
	h := hashHex(cred)
	rec := readRecord(s.path("devices", h))
	if rec == nil || !reDevice.MatchString(rec["id"]) || !reAccount.MatchString(rec["account"]) {
		return nil
	}
	account := s.accountOf(rec["id"], rec["account"])
	if account == "" || !isFile(s.path("accounts", account)) {
		return nil
	}
	return &device{hash: h, id: rec["id"], account: account, kind: rec["kind"], probe: rec["probe"] == "1",
		network: rec["reach"] == "network"}
}

// accountOf: a device's account (docs/plans/history.md, section 6): the one door/moved/<its id> names when there is
// that file, and no other, so that a moved device whose person's account is gone is refused and never falls back to
// the household's; else its record's. "" when a moved file is there and names no account.
func (s store) accountOf(id, recorded string) string {
	p := s.path("moved", id)
	if _, err := os.Lstat(p); err != nil {
		return recorded
	}
	if rec := readRecord(p); rec != nil && reAccount.MatchString(rec["account"]) {
		return rec["account"]
	}
	return ""
}

// kindWord: an account's kind as POST /pair's `from` and `to` say it: person, or household for any other.
func (s store) kindWord(account string) string {
	if rec := readRecord(s.path("accounts", account)); rec != nil && rec["kind"] == "person" {
		return "person"
	}
	return "household"
}

// good: whether the device's record and its account's still exist.
func (s store) good(d *device) bool {
	return isFile(s.path("devices", d.hash)) && isFile(s.path("accounts", d.account))
}

func (s store) label(id string) string {
	if rec := readRecord(s.path("names", id)); rec != nil && reLabel.MatchString(rec["label"]) {
		return rec["label"]
	}
	return ""
}

// seen: writes door/seen/<device> when it is missing or an hour old, and says whether it did, which is when the
// cookie is set again (FD5).
func (s store) seen(d *device, now time.Time) bool {
	p := s.path("seen", d.id)
	if fi, err := os.Lstat(p); err == nil && fi.Mode().IsRegular() && now.Sub(fi.ModTime()) < time.Hour {
		return false
	}
	return writeRecord(p, "day", now.UTC().Format("2006-01-02")) == nil
}

// code: a pairing code's record.
type code struct {
	account, label, session string
	end                     int64
}

func parseCode(rec map[string]string) *code {
	if rec == nil || !reAccount.MatchString(rec["account"]) {
		return nil
	}
	end, err := strconv.ParseInt(rec["end"], 10, 64)
	if err != nil {
		return nil
	}
	c := &code{account: rec["account"], label: rec["label"], session: rec["session"], end: end}
	if c.label != "-" && !reLabel.MatchString(c.label) {
		c.label = "-"
	}
	if c.session != "-" && !reSession.MatchString(c.session) {
		c.session = "-"
	}
	return c
}

var errUsed = errors.New("used")

// peekCode: a code's record, read and not taken, while it lives; errUsed when it was taken and is still within its
// life; fs.ErrNotExist when it is unknown, expired or after `auster pair` deleted it.
func (s store) peekCode(hash string, now time.Time) (*code, error) {
	if c := parseCode(readRecord(s.path("codes", hash))); c != nil && now.Unix() < c.end {
		return c, nil
	}
	if c := parseCode(readRecord(s.path("codes", hash+".used"))); c != nil && now.Unix() < c.end {
		return nil, errUsed
	}
	return nil, fs.ErrNotExist
}

// takeCode: takes the code by renaming its record, so that one device alone can (section 9a), then reads what it
// took. A code past its end is refused as unknown.
func (s store) takeCode(hash string, now time.Time) (*code, error) {
	from, to := s.path("codes", hash), s.path("codes", hash+".used")
	if err := os.Rename(from, to); err != nil {
		if c := parseCode(readRecord(to)); c != nil && now.Unix() < c.end {
			return nil, errUsed
		}
		return nil, fs.ErrNotExist
	}
	c := parseCode(readRecord(to))
	if c == nil || now.Unix() >= c.end {
		return nil, fs.ErrNotExist
	}
	return c, nil
}

// dropCode: a code that dies unused, for a browser already paired to its account (section 7).
func (s store) dropCode(hash string) { os.Remove(s.path("codes", hash)) }

// sweepCodes: deletes the codes past their end, taken or not, once a minute (section 9a).
func (s store) sweepCodes(now time.Time) {
	ents, err := os.ReadDir(s.path("codes"))
	if err != nil {
		return
	}
	for _, e := range ents {
		n := strings.TrimSuffix(e.Name(), ".used")
		if !reHex64.MatchString(n) {
			continue
		}
		p := s.path("codes", e.Name())
		if c := parseCode(readRecord(p)); c != nil && now.Unix() >= c.end {
			os.Remove(p)
		}
	}
}

// mark: <session>.trusted or <session>.paired beside a session that `auster pair` made, never a file a request
// names otherwise.
func (s store) mark(session, kind string, kv ...string) {
	if !reSession.MatchString(session) || !isFile(s.path("sessions", session)) {
		return
	}
	p := s.path("sessions", session+"."+kind)
	if kind == "trusted" && isFile(p) {
		return
	}
	writeRecord(p, kv...)
}

// newDevice: a device's credential and its records: its label, then the device itself, so that a good credential
// always has a label.
func (s store) newDevice(account, kind, label string, network bool, now time.Time) (cred string, d *device, err error) {
	cred = hex.EncodeToString(randomBytes(32))
	reach := "loopback"
	if network {
		reach = "network"
	}
	d = &device{hash: hashHex(cred), id: mint('d'), account: account, kind: kind}
	if err = writeRecord(s.path("names", d.id), "label", label); err != nil {
		return "", nil, err
	}
	err = writeRecord(s.path("devices", d.hash), "id", d.id, "account", account, "kind", kind,
		"paired", now.UTC().Format("2006-01-02"), "probe", "0", "reach", reach)
	if err != nil {
		os.Remove(s.path("names", d.id))
		return "", nil, err
	}
	return cred, d, nil
}

// forget: a device replaced at pairing (section 7): its record first, then its label and its last use, the files of
// docs/plans/history.md, section 6, named by its id, and its last use in its account's history.
func (s store) forget(d *device) {
	os.Remove(s.path("devices", d.hash))
	os.Remove(s.path("names", d.id))
	os.Remove(s.path("seen", d.id))
	for _, f := range []string{"confirmed", "declined", "moves", "moved", "pins"} {
		os.Remove(s.path(f, d.id))
	}
	os.Remove(filepath.Join(filepath.Dir(s.door), "history", d.account, "seen", d.id))
}
