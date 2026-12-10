// The codes `auster pair` shows (docs/api.md, sections 3 and 4), the Mac they name, and the Mac's key
// (docs/plans/phone-app.md, section 6).
import CryptoKit
import Foundation
import Security

struct Mac: Codable, Equatable {
  let host: String  // <name>.local, lower case: WebKit lower-cases it, and the code does not
  let port: Int
  let fingerprint: String
  var home: URL { URL(string: "https://\(host):\(port)/")! }
}

enum Code: Equatable {
  case trust(URL, fingerprint: String)
  case pair(URL, Mac)

  init?(_ s: String) {
    if let m = s.wholeMatch(
      of: #/http:\/\/([0-9]{1,3}(?:\.[0-9]{1,3}){3}):([0-9]{4,5})\/start#[A-Za-z0-9_-]{11}\.([A-Za-z0-9_-]{43})/#),
      let port = Int(m.2), port <= 65535, isHome(String(m.1)), let u = URL(string: s)
    {
      self = .trust(u, fingerprint: String(m.3))
    } else if let m = s.wholeMatch(
      of: #/https:\/\/([A-Za-z0-9-]{1,63}\.local):([0-9]{4,5})(\/pair#[0-9a-f]{32}\.)([A-Za-z0-9_-]{43})/#),
      let port = Int(m.2), port <= 65535
    {
      let mac = Mac(host: m.1.lowercased(), port: port, fingerprint: String(m.4))
      guard let u = URL(string: "https://\(mac.host):\(port)\(m.3)\(m.4)") else { return nil }
      self = .pair(u, mac)
    } else {
      return nil
    }
  }
}

// An address of a home network: 10/8, 172.16/12 or 192.168/16, as common/auster has it. Only as it is usually written:
// 010 is 10 to Int and 8 to WebKit.
private func isHome(_ address: String) -> Bool {
  let n = address.split(separator: ".").compactMap { Int($0) }
  guard n.count == 4, n.allSatisfy({ $0 <= 255 }), n.map({ "\($0)" }).joined(separator: ".") == address
  else { return false }
  #if AUSTER_TEST
    if n == [127, 0, 0, 1] { return true }
  #endif
  return n[0] == 10 || (n[0] == 172 && (16...31).contains(n[1])) || (n[0] == 192 && n[1] == 168)
}

// The base64url SHA-256 of the certificate's public key as its DER SubjectPublicKeyInfo, for a P-256 key, the only
// kind the front door has: Security gives the bare point, so the fixed 26 bytes in front of it are put back.
private func keyFingerprint(_ certificate: SecCertificate) -> String? {
  guard let key = SecCertificateCopyKey(certificate),
    let point = SecKeyCopyExternalRepresentation(key, nil) as Data?, point.count == 65, point.first == 4
  else { return nil }
  let header: [UInt8] = [
    0x30, 0x59, 0x30, 0x13, 0x06, 0x07, 0x2a, 0x86, 0x48, 0xce, 0x3d, 0x02, 0x01, 0x06, 0x08, 0x2a, 0x86, 0x48, 0xce,
    0x3d, 0x03, 0x01, 0x07, 0x03, 0x42, 0x00,
  ]
  return Data(SHA256.hash(data: Data(header) + point)).base64EncodedString()
    .replacingOccurrences(of: "+", with: "-").replacingOccurrences(of: "/", with: "_")
    .replacingOccurrences(of: "=", with: "")
}

// The answer to every certificate question of both web views: the one key, by its fingerprint. Any other key is
// rejected, not cancelled: a cancelled one fails as a page replaced by the next does (-999), a rejected one as -1202.
func answer(_ challenge: URLAuthenticationChallenge, fingerprint: String?) -> (
  URLSession.AuthChallengeDisposition, URLCredential?
) {
  let space = challenge.protectionSpace
  guard space.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = space.serverTrust,
    let leaf = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first, let fingerprint,
    keyFingerprint(leaf) == fingerprint
  else { return (.rejectProtectionSpace, nil) }
  return (.useCredential, URLCredential(trust: trust))
}

// What a page that did not load means for the person.
enum Failure: Equatable {
  case blocked, otherKey, unreachable

  // nil: nothing to say. 102 follows an answer the app itself cancelled, -999 a page that the next one replaced.
  init?(_ error: Error, keyRefused: Bool) {
    let e = error as NSError
    switch (e.domain, e.code) {
    case ("WebKitErrorDomain", 102), (NSURLErrorDomain, NSURLErrorCancelled): return nil
    case ("WebKitErrorDomain", 105), ("WebKitErrorDomain", 106): self = .blocked
    case (NSURLErrorDomain, NSURLErrorServerCertificateUntrusted) where keyRefused: self = .otherKey
    default: self = .unreachable
    }
  }
}
