## General

### What is Syncthing?

Syncthing is an application that lets you synchronize your files across multiple devices. This means the creation, modification or deletion of files on one machine will automatically be replicated to your other devices. We believe your data is your data alone and you deserve to choose where it is stored. Therefore Syncthing does not upload your data to the cloud but exchanges your data across your machines as soon as they are online at the same time.

### Is it "syncthing", "Syncthing" or "SyncThing"?

It's **Syncthing**, although the command and source repository is spelled `syncthing` so it may be referred to in that way as well. It's definitely not ~~SyncThing~~, even though the abbreviation `st` is used in some circumstances and file names.

### How does Syncthing differ from BitTorrent Sync?

The two are different and not related. Syncthing and BitTorrent Sync accomplish some of the same things, namely syncing files between two or more computers.

BitTorrent Sync by BitTorrent, Inc is a proprietary peer-to-peer file synchronization tool available for Windows, Mac, Linux, Android, iOS, Windows Phone, Amazon Kindle Fire and BSD. [1] Syncthing is an open source file synchronization tool.

Syncthing uses an open and documented protocol, and likewise the security mechanisms in use are well defined and visible in the source code. BitTorrent Sync uses an undocumented, closed protocol with unknown security properties.

[1]: http://en.wikipedia.org/wiki/BitTorrent_Sync

## Usage

### What things are synced?

The following is *always* synchronized;

* File Contents
* File Modification Times

The following is synchronized or not, depending;

* File Permissions (When supported by file system. On Windows, only the read only bit is synchronized)
* Symbolic Links (When supported by the OS. On Windows Vista and up, requires administrator privileges. Links are synced as is and are not followed.)

The following is *not* synchronized;

* File or Directory Owners and Groups (not preserved) 
* Directory Modification Times (not preserved) 
* Hard Links (followed, not preserved) 
* Extended Attributes, Resource Forks (not preserved) 
* Windows, POSIX or NFS ACLs (not preserved) 
* Devices, FIFOs, and Other Specials (ignored)

### Is synchronization fast?

Syncthing segments files into pieces, called blocks, to transfer data from one device to another. Therefore, multiple devices can share the synchronization load, in a similar way as the torrent protocol. The more devices you have online (and synchronized), the faster an additional device will receive the data because small blocks will be fetched from all devices in parallel.

Syncthing handles renaming files and updating their metadata in an efficient manner. This means that renaming a large file will not cause a retransmission of that file. Additionally, appending data to existing large files should be handled efficiently as well.

### Should I keep my device IDs secret?

No. The IDs are not sensitive. Given a device ID it's possible to find
the IP address for that node, if global discovery is enabled on it.
Knowing the device ID doesn't help you actually establish a connection
to that node or get a list of files, etc.

For a connection to be established, both nodes need to know about the
other's device ID. It's not possible (in practice) to forge a device ID.
(To forge a device ID you need to create a TLS certificate with that
specific SHA-256 hash. If you can do that, you can spoof any TLS
certificate. The world is your oyster!)

See also [Device IDs](https://github.com/syncthing/syncthing/wiki/Device-IDs).

### What if there is a conflict?

Syncthing does not recognize conflicts. When a file has been modified on two devices simultaneously, it is not deterministic which file will get synced by peer devices. Also, different peers might end up with a different version of the file (different side of the conflict). To be more specific, this is usually only the case when two different online peers modify the same file differently within the rescan interval. Given two different peers one of which is offline, all the remaining online peers will get the version of the file which the online peer has modified. When the offline peers comes back online, all other peers will think that the previously online peer is in sync, though the file content might actually be different. As a way around lack of conflict handling, versioning can be used to retain old data. See [Issue 220](https://github.com/syncthing/syncthing/issues/220)

### How to configure multiple users on a single machine?

Each user should run their own Syncthing instance. Be aware that you might need to configure ports such that they do not overlap (see the config.xml).

### Is Syncthing my ideal backup application?

No, Syncthing is not a backup application because all changes to your files (modification, deletion, etc) will be propagated to all your devices. You can enable versioning, but we (highly) encourage the use of other tools to keep your data safe from your (or our) mistakes.

### Synchronization does not complete when using multiple Android devices

Android does not support modification times (mtime) of arbitrary files. Therefore Syncthing cannot know which file has been updated last causing endless synchronization efforts. However, you can sync multiple android devices without trouble if you place all your folders under `Android/data/com.nutomic.syncthingandroid`. 

See [#831](https://github.com/syncthing/syncthing/issues/831) for details and discussion.

### Why is there no iOS client?

Alternative implementation Syncthing (using the Syncthing protocol) are being developed at this point in time to enable iOS support. Additionally, it seems that the next version of Go will support the darwin-arm architecture such that we can compile the mainstream code for the iOS platform.

### Why does it use so much CPU?

1. When new or changed files are detected, or Syncthing starts for the
   first time, your files are hashed using SHA-256.

2. Data that is sent over the network is first compressed and then
   encrypted using AES-128. When receiving data, it must be decrypted
   and decompressed.

Hashing, compression and encryption cost CPU time. Also, using the GUI causes a certain amount of CPU usage. Note however that once things are *in sync* CPU usage should be negligible.

### How can I exclude files with brackets (`[]`) in the name?

The patterns in .stignore are glob patterns, where brackets are used to
denote character ranges. That is, the pattern `q[abc]x` will match the
files `qax`, `qbx` and `qcx`.

To match an actual file *called* `q[abc]x` the pattern needs to "escape" the brackets, like so: `q\[abc\]x`.

### Why is the setup more complicated than BTSync?

Security over convenience. In Syncthing you have to setup both sides to
connect two nodes. An attacker can't do much with a stolen node ID,
because you have to add the node on the other side too. You have better
control where your files are transferred.

### How do I access the web GUI from another computer?

The default listening address is 127.0.0.1:8384, so you can only access
the GUI from the same machine. Change the `GUI listen address` through 
the web UI from `127.0.0.1:8384` to `0.0.0.0:8384` or change the 
config.xml:

```xml
<gui enabled="true" tls="false">
  <address>127.0.0.1:8384</address>
```

to

```xml
<gui enabled="true" tls="false">
  <address>0.0.0.0:8384</address>
```

Then the GUI is accessible from everywhere. You should most likely set a
password and enable HTTPS now. You can do this from inside the GUI.

If both your computers are Unixy (Linux, Mac, etc) You can also leave the GUI settings at default and use an ssh port forward to access it. For example,

```bash
$ ssh -L 9090:127.0.0.1:8384 user@othercomputer.example.com
```

will log you into othercomputer.example.com, and present the *remote* Syncthing GUI on http://localhost:9090 on your *local* computer.
You should not open more than one Syncthing GUI in a single browser due to conflicting X-CSRFTokens. Any modification will be rejected. See [Issue 720](https://github.com/syncthing/syncthing/issues/720#issuecomment-58159631) to work around this limitation.

The CSRF tokens are stored using cookies. Therefore, if you get the message `Syncthing seems to be experiencing a problem processing your request`, you should verify the cookie settings of your browser.

### Why do I see syncthing twice in task manager?

One process manages the other, to capture logs and manage restarts. This makes it easier to handle upgrades from within Syncthing itself, and also ensures that we get a nice log file to help us narrow down the cause for crashes and other bugs.

## Development

### Why are you being so hard on my pull request?

This isn't actually a frequently asked question as such, but I've
*thought* it enough times myself when contributing to other projects
that I think it's worth answering.

The things is, a pull request looks a little bit different depending on
whether you're on the "contributor" or "maintainer" side. From a
*contributor* point of view, this is what I might feel when I write and
submit a pull request:

> I fixed a bug (implemented a new feature) in your project for you!

But here's what I see instead from the *maintainer* point of view:

> I wrote some code. I'd like you to test, support, document and
> maintain it for me forever!

With that in mind, the maintainer will want to make sure that the code
is something we feel comfortable taking that responsibility for. That
means well tested, clear implementation, fits into the overall
architecture, etc.

But perhaps the existing code doesn't fulfill this to start with; is it
then fair to expect it from a change in a pull request? For example
asking for a test, where there is no test before. Well, the existing
code has some advantage just by being legacy;

 * Perhaps there isn't a test, but we know this code works because it's
   been running in production for a long time without complaints. Then
   it's fair to expect tests from code replacing it.

 * Perhaps there isn't a test, and your code fixes a bug with the code.
   That just highlights that there *should have been* a test to start
   with, and this is the optimal time to add one.

 * Perhaps how the code works (or what exactly it does) isn't obviously
   clear to the reviewer. A test will clarify and lock this down, and
   also prevent us from *inadvertently breaking the code later*.

Another thing that the maintainer might be hard about is whether the
code actually solves the *entire* problem, or at least enough of it to
stand on it's own. This will be more relevant to new features than
bugfixes and includes questions like;

 * Is the feature general enough to be used by other users? If not, do
   we really need it or can it be implemented as part of something more
   general?

 * Is the feature completely implemented? That is, if a new feature is
   added it should be available in the GUI, emit relevant trace
   information to enable debugging, be correctly saved in the
   configuration, etc. If components of this are missing, that's work
   the maintainer will have to do after accepting the pull request.

All in all, a great pull request creates less work for the maintainer,
not more. If the pull request seems like it would add significantly to
the maintainer workload, there will probably be some resistance to
accepting it. ;)

### Why is it written in Go?

Here's a non exhaustive list of the advantages I see in Go. Note that
these are by no means exclusive to Go - there are other languages that
are equally good or better each of these things. However, the
combination is winning.

* The language is modern, small, simple and quite strict. There's a
  minimalism here that I like - what you see is what you get. Some
  things that wouldn't even merit a warning in other languages (like
  unused variables) are errors in Go - your code won't even compile. I
  like the tidiness this promotes.

* Awesome concurrency. Go's concept of goroutines and channels is
  simple, beautiful and works well. This is essential for something like
  Syncthing where there's a lot of stuff going on in parallel.

* Simple deployment. Go compiles to a single statically linked binary
  that you just need to copy to the target system and run. It's trivial
  to cross compile from one os/architecture into all others supported by
  the Go compiler.

* Modern standard library, "some batteries included". This includes an
  HTTP server, a clean (non-OpenSSL) crypto and TLS implementation, JSON
  and XML serializers, etc.

* Good enough performance. The Go compiler doesn't generate as fast code
  as the best C or C++ compilers out there, but it's still faster than
  interpreted languages.

* Tooling and community. Go does things somewhat differently than many
  other languages and this can be a bit of an acquired taste... But for
  example the existence and adoption of "go fmt" means there is no
  discussion about formatting or indenting - there is only one standard.
  "Go get" simplifies fetching and building, plus results in a
  standardized repo layout. Etc.

* I think it's a really nifty language to work with.

If you came here by asking "Why didn't you write Syncthing in
$my_favourite_language", the last point above is really all you need. Of
course you *could* write something like Syncthing in Java, C++ or PHP
for that matter, but I wouldn't want to.
