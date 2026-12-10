// The ways in that a test build has and no other: built only with AUSTER_TEST (the project's Test configuration,
// docs/plans/phone-app.md, section 11). In Documents/test/, phone/test writes `proxy` (a port on loopback, read at
// launch) and `code` (read as if the camera had seen it, then deleted); the app adds a line to `said` for each screen it
// shows: the screen, a tab, its words. `fail` (`first` or `chat`, a domain, a code) is an error as WebKit would give it. `do` is what a button does, by its
// name in the model; that the buttons are there is not told by it.
#if AUSTER_TEST
  import Network
  import WebKit

  @MainActor
  enum TestWays {
    private static let folder = URL.documentsDirectory.appending(path: "test")
    private static var last = ""
    private static func text(_ name: String) -> String? {
      (try? String(contentsOf: folder.appending(path: name), encoding: .utf8))?.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // The test Mac's name resolves nowhere: a proxy on loopback leads it there.
    static func proxy(_ store: WKWebsiteDataStore) {
      guard let p = text("proxy"), let port = NWEndpoint.Port(p) else { return }
      store.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: port))]
    }

    static func say(_ m: Model) {
      let screen = m.question == nil ? "\(m.screen)" : "question"
      let w = m.question == nil ? m.words : Model.question
      let line = "\(screen)\t\([w.title, w.text, w.more].filter { !$0.isEmpty }.joined(separator: " "))\n"
      guard line != last else { return }
      last = line
      let f = folder.appending(path: "said")
      if let h = try? FileHandle(forWritingTo: f) {
        h.seekToEndOfFile()
        h.write(Data(line.utf8))
        try? h.close()
      } else {
        try? Data(line.utf8).write(to: f)
      }
    }

    static func run(_ m: Model) async {
      say(m)
      let f = folder.appending(path: "code")
      while !Task.isCancelled {
        if let c = text("code"), !c.isEmpty {
          try? FileManager.default.removeItem(at: f)
          m.read(c)
        }
        if let d = text("do"), !d.isEmpty {
          try? FileManager.default.removeItem(at: folder.appending(path: "do"))
          switch d {
          case "scan": m.scan()
          case "goOn": m.goOn()
          case "cancel": m.cancel()
          case "backToChat": m.backToChat()
          case "cameraRefused": m.cameraRefused()
          default: break
          }
        }
        if let e = text("fail")?.split(separator: " "), e.count == 3, let code = Int(e[2]) {
          try? FileManager.default.removeItem(at: folder.appending(path: "fail"))
          let error = NSError(domain: String(e[1]), code: code)
          if e[0] == "first", let first = m.first {
            first.webView(first.web, didFailProvisionalNavigation: nil, withError: error)
          } else {
            m.chat.webView(m.chat.web, didFailProvisionalNavigation: nil, withError: error)
          }
        }
        try? await Task.sleep(for: .milliseconds(200))
      }
    }
  }
#endif
