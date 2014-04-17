# Prerequisites

* Go 1.2 and a correctly configured $GOPATH.
* godep (`go get github.com/tools/godep`)
* Git, Mercurial and Bazaar (for fetching dependencies, only Git necessary if `godep` is available)
* bash (for the build script)

If you're not a Go developer since before, the easiest way to get going is to download Go 1.2 as instructed in http://golang.org/doc/install and `export GOPATH=~`.

# Building

Syncthing it "go-gettable" on the path github.com/calmh/syncthing/cmd/syncthing so the easiest way to get a working binary is: `go get github.com/calmh/syncthing/cmd/syncthing`. This also gets you the source code and build scripts to do "proper" builds.

The source code should have materialized in `$GOPATH/src/github.com/calmh/syncthing`, which is likely `~/src/github.com/calmh/syncthing`. If you haven't used `go get` or want to check out the code manually, this is the place you want the code checked out. (If you aren't a Go developer, you might think you want the source somewhere else, like `~/Projects/By Others/syncthing` or something, but you really don't...)

The included `build.sh` will run tests and build the syncthing binary for the local OS/architecture and others, plus tag it with a build version. There are three ways to run the build script;

* `./build.sh` -- create a syncthing binary in the current directory
* `./build.sh tar` -- create a syncthing tar.gz dist file in the current directory
* `./build.sh all` -- create distribution files for all supported OS/architecture combinations. This requires Go set up for cross compilation.
* `./build.sh test` -- run the tests
* `./build.sh assets` -- rebuild the compiled-in GUI assets
* `./build.sh deps` -- update the in-repo dependencies

There is a special build mode for GUI development. `./build.sh "" -tags guidev` builds a binary without compiled in assets, instead loading them from the "gui" directory. Use this to be able to edit and reload the GUI stuff without recompiling all the time.

If the tests fail and you are building the `master` branch you should be very, very suspicious.

