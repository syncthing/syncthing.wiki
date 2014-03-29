Any and all contributions are welcome. These are just some notes on areas where I know work is necessary and I haven't gotten there myself. Some are probably larger chunks of work than others. Some have open issues describing the need or bug, others don't. For those that don't, it might be a good idea to open an issue to announce that you're working on it and to collect any relevant discussion.

* Vet the [protocol spec](https://github.com/calmh/syncthing/blob/master/protocol/PROTOCOL.md). This is the single most important artefact in the project and it's *essential* that it makes sense and is ambiguous. More eyes are always welcome.

* Improve the GUI. It could use some sprucing up graphically as well as reorganization and rethinking with actual UX in mind. (issues [#87](/calmh/syncthing/issues/87), [#89](/calmh/syncthing/issues/89), [#90](/calmh/syncthing/issues/90), [#95](/calmh/syncthing/issues/95))

* Standardize and clean up the local discovery protocol. This should probably use mDNS / DNS-SD.

* Implement NAT port mapping / UPnP. Something that "just works" together with global discovery to get nodes talking to each other. (issue [#79](/calmh/syncthing/issues/79))

* Make the [web site](http://syncthing.net) nicer.

* Make Windows a first class citizen. As it is things are slightly broken, mostly just due to lack of testing and TLC. (issues [#94](/calmh/syncthing/issues/94), [#95](/calmh/syncthing/issues/95))
