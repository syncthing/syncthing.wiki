Welcome to the syncthing wiki!

Your first stop should probably be the [[Getting Started]] guide. See the [[Release Schedule]] about when to expect new versions. Look at the [[Case Study]] for an overview of how syncthing can be used.

If you want to start hacking, you should probably read about [[Building]] syncthing. Take a look at the [[Contributions Needed]] page to get ideas for areas to work on.

# Features

> To request features and file bugs, see [the issue tracker][issues].

The following features are _currently implemented and working_:

 * The formation of a cluster of nodes, certificate authenticated and
   communicating over TLS over TCP.

 * Synchronization of a single directory among the cluster nodes.

 * Change detection by periodic scanning of the local repository.

 * Static configuration of cluster nodes.

 * Automatic discovery of cluster nodes. See [discover.go][discover.go]
   for the protocol specification. Discovery on the LAN is performed by
   broadcasts, Internet wide discovery is performed with the assistance
   of a global server.

 * Handling of deleted files. Deletes can be propagated or ignored per
   client.

 * Synchronizing multiple unrelated directory trees by following
   symlinks directly below the repository level.

 * HTTP GUI.

 * Syncing multiple directories from the same syncthing instance.

The following features are _not yet implemented but planned_:

 * Change detection by listening to file system notifications instead of
   periodic scanning.

The following features are _not implemented but may be implemented_ in
the future:

 * Automatic NAT handling via UPNP.

 * Conflict resolution. Currently whichever file has the newest
   modification time "wins". The correct behavior in the face of
   conflicts is open for discussion.

[discover.go]: https://github.com/calmh/syncthing/blob/master/discover/discover.go
[issues]: https://github.com/calmh/syncthing/issues

# Supported OS/architectures

```
      | Mac OS X    Linux     FreeBSD    Solaris   Windows
      |----------------------------------------------------
 i386 | Untested   Untested   Untested      -      Broken[2]
AMD64 |   Yes        Yes      Untested  Broken[1]  Broken[2]
ARMv5 |    -       Untested      -          -         -
ARMv6 |    -       Untested      -          -         -
ARMv7 |    -       Untested      -          -         -
```

("Yes" - I build and test on this; "Untested" - It compiles, I guess it ought to work.)

[1] - There are issues with the Go runtime on Solaris, causing segfaults.

[2] - Unknown breakage. Issue #94 and issue #95.

# Further Reading

See the [[Security]] page for the thinking behind the security mechanisms in syncthing.
