// The ways in that a test build has and no other: built only with AUSTER_TEST (the project's Test configuration,
// docs/plans/phone-app.md, section 11). In Documents/test/, phone/test writes `proxy` (a port on loopback, read at
// launch) and `code` (read as if the camera had seen it, then deleted); the app adds a line to `said` for each screen it
// shows: the screen, a tab, its words. Lines that begin with sheet, profile, open, mail or asked tell of the Settings
// sheet, the addresses handed to the device, and `ask`. `fail` (`first` or `chat`, a domain, a code) is an error as WebKit
// would give it, and `open` in it is a device with nothing to open an address with; `answer` (a path, then JSON) is what the
// Mac says to the app's own question for that path. `do` is what a button does, by its name in the model, or an element of
// the page to click, by its id; that the buttons are there is told by AusterUITests. `ask` is a question for the model.
// `js` is the body of an async function, run in the chat page; its result is added to `js.out`.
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

    // No test touches the screen, so what a touch would end ends here (Chat.init). By exit, since a crash puts macOS's
    // "quit unexpectedly" on the Mac's screen.
    static func appRuns() { if (UIApplication.self as AnyObject).value(forKey: "sharedApplication") == nil { exit(1) } }

    // The test Mac's name resolves nowhere: a proxy on loopback leads it there.
    static func proxy(_ store: WKWebsiteDataStore) {
      guard let p = text("proxy"), let port = NWEndpoint.Port(p) else { return }
      store.proxyConfigurations = [ProxyConfiguration(httpCONNECTProxy: .hostPort(host: "127.0.0.1", port: port))]
    }

    static func say(_ m: Model) {
      var (screen, w) = ("\(m.screen)", m.words)
      if m.question != nil { (screen, w) = ("question", Model.question) }
      if let text = m.alert { (screen, w) = ("alert", Words(text: text)) }
      if let file = m.export { (screen, w) = ("export", Words(text: file.path())) }
      let line = "\(screen)\t\([w.title, w.text, w.address, w.then, w.more].filter { !$0.isEmpty }.joined(separator: " "))\n"
      guard line != last else { return }
      last = line
      write(line)
    }

    // The sheet's lines are beside the screen's, which it leaves as it is: `sheet`, its sections or `closed`; `profile`,
    // the account, the device, its kind, the Mac and the words where no name can be shown, with | between them; `mail`,
    // the address, once nothing opened it.
    static func say(_ s: Settings?, was: Settings?, _ m: Model) {
      if s?.sections != was?.sections { write("sheet\t\(s?.sections.map(\.rawValue).joined(separator: ", ") ?? "closed")\n") }
      if let s, s.profile != was?.profile, s.sections.contains(.profile) {
        let mac = m.name(of: m.kept) ?? ""
        switch s.profile {
        case .asking: break
        case .known(let w): write("profile\t\(w.account)|\(w.device)|\(w.kind)|\(mac)|\n")
        case .silent: write("profile\t|||\(mac)|\(m.silence)\n")
        }
      }
      if let s, s.noMail, was?.noMail == false { write("mail\t\(Model.support)\n") }
    }

    private static func write(_ line: String, to name: String = "said") {
      let f = folder.appending(path: name)
      if let h = try? FileHandle(forWritingTo: f) {
        h.seekToEndOfFile()
        h.write(Data(line.utf8))
        try? h.close()
      } else {
        try? Data(line.utf8).write(to: f)
      }
    }

    // What the app would open is said, `open` and the address, and opened only when it is the test's own page; `fail`
    // (`open`) is a device on which nothing opens it.
    static func open(_ u: URL) -> Bool? {
      write("open\t\(u.absoluteString)\n")
      if u.host() == "127.0.0.1" { return nil }
      return take("fail", "open") == nil
    }

    // `answer`: whoami and the JSON the Mac would have answered, once.
    static func answer(_ path: String) -> Any? {
      take("answer", path).flatMap { try? JSONSerialization.jsonObject(with: Data($0.utf8)) }
    }

    // `ask`: a question typed into the engine's page and sent, as a person would; `asked` says `done` once the answer is
    // whole and on the page, and otherwise what went wrong (the store's pictures, phone/store).
    private static func ask(_ q: String, _ web: WKWebView) async {
      let js = #"""
        const wait = (ms) => new Promise((r) => setTimeout(r, ms));
        const name = (b) => (b.getAttribute('aria-label') ?? b.innerText).trim(), all = () => [...document.querySelectorAll('button')].map(name);
        const box = () => [...document.querySelectorAll('.cm-content')].pop();
        for (let i = 0; !box(); i++) { if (i > 120) throw new Error('no message box in a minute'); await wait(500); }   // the page still loading
        box().focus();
        document.execCommand('insertText', false, q);
        await wait(500);
        [...document.querySelectorAll('button')].filter((b) => name(b) === 'Send').pop().click();
        await wait(2000);
        while (all().some((n) => n.startsWith('Stop')) || !all().includes('Send')) await wait(500);
        document.activeElement?.blur();
        const after = document.body.innerText.split(q);
        return after.length < 2 ? 'the question is not on the page' : after.pop().length < 100 ? 'no answer under the question' : 'done';
        """#
      do {
        let said = try await web.callAsyncJavaScript(js, arguments: ["q": q], contentWorld: .page) as? String
        write("asked\t\(said ?? "nothing")\n")
      } catch {
        let why = (error as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? error.localizedDescription
        write("asked\t\(why.replacingOccurrences(of: "\n", with: " "))\n")
      }
    }

    // `js`: run in the page, in its own world, as the body of an async function. Its result, as JSON on one line, is added
    // to `js.out` after `ok`, or what went wrong after `error`: so a test reads what the page holds, its store among it.
    private static func js(_ body: String, _ web: WKWebView) async {
      let line: String
      do {
        let r = try await web.callAsyncJavaScript(
          "return JSON.stringify(await (async () => {\n" + body + "\n})()) ?? null", arguments: [:], contentWorld: .page)
        line = "ok\t\((r as? String) ?? "null")"
      } catch {
        let why = (error as NSError).userInfo["WKJavaScriptExceptionMessage"] as? String ?? error.localizedDescription
        line = "error\t\(why.replacingOccurrences(of: "\n", with: " "))"
      }
      write(line + "\n", to: "js.out")
    }

    private static func take(_ file: String, _ key: String) -> String? {
      guard let t = text(file), t == key || t.hasPrefix(key + " ") else { return nil }
      try? FileManager.default.removeItem(at: folder.appending(path: file))
      return String(t.dropFirst(key.count + 1))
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
          case "icon": m.scanFromIcon()
          case "alertRead": m.alertRead()
          case "exportDone": m.exportDone()
          case "settings": m.openSettings()
          case "done": m.closeSettings()
          case "scanNew": m.scanNew()
          case "email": m.email()
          case "help": m.help()
          case "privacy": m.privacy()
          case "copyAddress": m.copyAddress()
          case "copyBlocked": m.copyBlocked()
          case "tryAgain": m.tryAgain()
          default: _ = try? await m.chat.web.evaluateJavaScript("document.getElementById('\(d)').click()")  // to WebKit, a person's
          }
        }
        if let q = text("ask"), !q.isEmpty {
          try? FileManager.default.removeItem(at: folder.appending(path: "ask"))
          await ask(q, m.chat.web)
        }
        if let j = text("js"), !j.isEmpty {
          try? FileManager.default.removeItem(at: folder.appending(path: "js"))
          await js(j, m.chat.web)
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
