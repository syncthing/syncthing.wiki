We don't really have a *roadmap* as such; in principle we follow the
cURL roadmap:

![cURL Roadmap](curl-roadmap.png)

However, this is my opinion and best guess on what major (breaking)
functionality changes we should integrate and roughly in what order.
Subject to change...

## v0.12

- Connection Relaying
- Revamped Discovery Protocol (carries URL:s, supports relaying)

## Near Future

- Decoupling folder ID from label
- Selective Sync (easier and better ignores)
- DST (UDP based protocol)
- Delta Indexes (faster connection startup with lower overhead)

## Undecided, When Ready

- Encrypted Devices
- Alternate database backend
