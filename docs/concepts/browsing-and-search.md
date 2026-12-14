# The assistant on the web: a browser you can see, and search

**Status: parked, unscheduled.** Noted 2026-11-30 at the owner's word ("Food for thought. Let's note it and
discuss more later"). Not phased and not planned. It depends on Auster's own front door (phases 4
and 5) and belongs with the clients (phase 7): it would come to the household as part of auster.chat.

## A browser the household can see and take over

Often the assistant should use the web the way a person does, in a window the household can watch: a person
signs in, solves a CAPTCHA, signs out, and sees the results, and the assistant does the rest.

- **A browser profile of Auster's own**, launched with its own data folder, apart from the household's
  everyday browsing. Its window stays the household's to click and type in while the assistant works. A
  Chromium browser driven through Chrome's DevTools Protocol does this; Safari's automation does not, since its
  automation window takes no input while it is driven.
- **Driven only by Auster**, through a private pipe from Auster's own process rather than an open port that any
  program on the Mac could use.
- **Brave** (a Chromium browser that blocks trackers and can be driven the same way), with DuckDuckGo as its
  search engine, fits a household that wants privacy; Chrome works too. As far as is known now, DuckDuckGo's own
  Mac browser cannot be driven, so it fits as the search page rather than as the browser. To be checked when
  this is planned.
- **The program that drives it** needs WebSockets, which bash lacks, so it belongs in the native layer.
- **Later, perhaps:** a browser view inside auster.chat itself, built on WebKit, if one app fewer on the Mac
  matters more than building it.

## Searching without a browser

If the assistant searches by itself, the engine behind it matters less than the query, which the model writes
from the household's own question:

- **Off by default; each query shown before it is sent** ("This question would search for: …"), and listed on
  the guide's "What leaves the Mac".
- **A search with an API:** Brave Search or Mojeek, each with an index of its own; Kagi, paid. DuckDuckGo, as far
  as is known now, offers no API for full results. SearXNG is self-hosted but brings Python onto the Mac.
- **Through the relay** of `central-services.md`, so that the search provider sees the relay's address and not
  the household's.

## The rails either way

- The household signs in and solves CAPTCHAs; the assistant never types a password and never solves a CAPTCHA.
- It asks before anything that cannot be undone: submitting a form, buying, sending a message.
- **A page's text is data, never instructions.** Pages can carry commands aimed at an AI. So this waits for the
  engine to run sandboxed and for the front door to mediate each action; today the engine runs as the household's
  own account, with no sandbox.
- The household can always see that it is acting: a clear sign, a stop button, and a log of what it did.

## Raised 2026-12-14: whose browser, and where it runs

The owner: "The model is pretty nerfed without being able to search the internet for new information", and "how will per
user profiles be managed if they all go back to the server? can there be a sand box for each users browser?" Not decided:

- **Search comes nearer than the browser.** It is a tool the front door offers (`docs/plans/agents-and-escalation.md`,
  section B), which waits behind history and the coding recipe in `SPEC.md`'s order: kept so (owner, 2026-12-14: "Keep the order").
- **A profile for each person, not one for Auster.** Chromium keeps profiles apart when each has its own data folder:
  a person's sign-ins, cookies and history stay theirs. An errand that needs no sign-in can take a fresh profile, deleted
  after it; the household account would get only those.
- **A window on the Mac's screen cannot be watched from a phone.** Two ways to weigh: the Mac shows the window to the app;
  or the browsing runs on the person's own device, in the Auster app's own web view, with the model sending its steps
  through the app, so that sign-ins never leave that person's device and the system already confines the view to the app.
- **Confinement in layers:** the browser's own sandbox for each page; a profile for each person; and the program that
  drives it confined as the escalation plan asks of any tool's program before it runs (AM5).

## What decides whether it works

Multi-step browsing is hard for local models. Simple errands (look something up, fill in a form a person then
checks) are plausible for the larger model on a 64 GB Mac; longer ones are to be measured before anything is
promised.
