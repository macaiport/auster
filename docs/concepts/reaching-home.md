# Concept: reaching the home's Auster from anywhere

> Parked, for later discussion: not phased, in no plan. From the owner, 2026-12-09: "what if you want to access your home AI
> while at work but don't want to use your home device, you just want a broker to connnect you?", as "what might be a low
> cost service to add to the system". Nothing here is measured.

**The idea.** A small service of the project's that connects a browser anywhere to the household's own Mac. The Mac opens the
connection outward, so nothing is opened on the home's router. The model, the conversations and the work stay at home; the
service only passes bytes along, which is why it could cost little to run.

**A form worth trying first: a broker that can't read.**
- Each Mac gets a name that says nothing about it, under a domain of the project's, and a certificate every browser trusts,
  whose key is made on the Mac and stays there. The broker passes the encrypted connection through whole.
- Home Assistant's paid cloud is a precedent: its maker says the connection is encrypted from the browser to the home and that
  it can't view the data ([how it works](https://support.nabucasa.com/hc/en-us/articles/25619268678557)).
- **The phone is the key.** The computer at work shows a code; the Auster app, already paired, reads it and says yes, for the
  day or until signed out. No password, and the access ends from the phone or the Mac. The front door's accounts and revoking
  already do the rest.

**Could the phone prove that nothing was stored along the way?** (The owner, the same evening.) Not that: a signature shows who
sent something and that nobody changed it, and no check from outside shows that a machine kept no copy. What can be had is that
a copy is of no use:
- The two ends alone hold the keys, the browser at work and the Mac at home, and new ones are made for each connection. What the
  broker recorded could not be read, then or later.
- The phone makes sure of the two ends. The code on the work computer's screen carries a secret that only that browser made; the
  phone hands it to the Mac over the connection it already trusts, so browser and Mac can each prove themselves to the other, and
  a broker that stood between them would be found out. The phone says yes once and does not carry the conversation: iOS does not
  let an app in the background stay connected.
- What is left to trust: the page's own code, so it should come from the Mac and not from the broker; and the work computer, whose
  owner may see or keep what is on its screen. Nothing on the phone can check that.

**What it would change.**
- Auster would, for a household that turns it on, depend on a service the project keeps running. It stays an extra: off until
  asked for, and everything at home works without it. `front-door.md`, section 6, way B, was turned down for depending on one.
- The broker sees which Mac is reached, when, from what address and how much, though not what is said. Whoever controls the
  domain could have a false certificate made; public certificate logs would show it.
- The front door would face the internet, which it was not built for: limits on tries, sleeping Macs, updates that can't wait.
- A workplace may read its computers' browsers, or forbid this. The page should say so.

**Cheaper, and possible sooner:** a household's own VPN home, which many routers offer, with the app on the phone. It needs no
service, and does not serve a computer that isn't the household's.

**To settle first:** whether households want it enough to pay; what running it costs for each; who answers when it is down;
whether it belongs with [central services](central-services.md), which carries requests the other way, out to data centers.
