# Changelog

One section per release, newest first. A release is a tag, `v<a>.<b>.<c>`, and a page on GitHub whose
text is its section here. Its heading is `## v<a>.<b>.<c> (YYYY-MM-DD)`, the date the tag is made, and
each change in it opens with one bold sentence saying what a household will notice. Installed Macs read
the first heading of that form to learn which version is out, so a release's commit begins with its own
section; `tools/release-gate` checks both before a tag is pushed (`docs/release.md`). What `main` holds
and no release names yet is under "Unreleased", which a release's commit turns into its own heading.

## Unreleased

## v0.1.0 (2026-12-02)

**The first alpha, with one recipe: the household assistant.** It is in use in one home for now, and not yet
ready for others. Fixes come as v0.1.1 and up, through the built-in update.

- **Pasting one line into Terminal installs the assistant.** Everyone in the home can use it from their phones
  and iPads, and the questions stay in the home. The installer first checks that the Mac can run it: Apple
  Silicon, 32 GB of memory or more, macOS 27 or later, and room on the disk. A Mac that cannot is refused
  before the large download, and nothing is left behind.
- **It picks the model that fits the Mac.** Mistral Small 4 (a 44.4 GB download) on a Mac with 64 GB of memory
  or more, and Magistral Small (14.3 GB) on the rest. Each file comes from its publisher (the engine,
  llama.cpp's `llama-server` b12359, from GitHub; the model from Hugging Face) and is checked against a fixed
  sha256 before it is used.
- **Each phone or iPad gets its own key, shown as a QR code to scan.** The key is written beneath it too, for
  a camera that cannot copy it (`auster key add`; `auster key revoke` takes one away).
- **An app named Auster opens the chat page on the Mac itself.** It has Auster's icon, and the install puts it
  in the Applications folder of your home folder, as its question says. `auster key copy` puts a key on this
  Mac's clipboard for its browser, never your other devices', and clears it when you press Return.
- **The assistant starts on its own when you log in.** It serves only on the home network it was installed on,
  and Auster checks that it refuses any request without a key: after a start or an update it stops a server
  that does not, and its regular check tells you.
- **Auster tells you when an update is waiting.** `auster update` runs it in a Terminal window that shows every
  step. A new model is tested on this Mac before it serves, and `auster rollback` goes back to the one before.
- **`auster status` says what is serving and anything that needs you.** `auster remove` takes Auster off the
  Mac.
- **Time Machine leaves out the model and the engine.** They can be fetched again, so they do not fill the
  backup disk.
