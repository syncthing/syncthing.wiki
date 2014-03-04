# Prerequisites

* Go 1.2 and a correctly configured $GOPATH.
* Git, Mercurial and Bazaar (for fetching dependencies)
* bash (for the build script)
* zip
* embedder (to bundle the GUI files; `go get github.com/cratonica/embedder`)

Go fetches dependencies as source directly from the origin repositories, hence the need for the full monty of DVCSs.

If you're not a Go developer since before, the easiest way to get going is to download Go 1.2 as instructed in http://golang.org/doc/install and `export GOPATH=~`.

# Building

If you did `go get github.com/calmh/syncthing` and it didn't complain, you will have got all dependencies and a syncthing binary that works for your OS and architecture.

The source code should have materialized in `$GOPATH/src/github.com/calmh/syncthing`, which is likely `~/src/github.com/calmh/syncthing`. If you haven't used `go get` or want to check out the code manually, this is the place you want the code checked out. If you aren't a Go developer, you might think you want the source somewhere else, like `~/Projects/By Others/syncthing` or something, but you really don't... Inside the source directory, `go build` will produce a valid binary.

The included `build.sh` will run tests and build the syncthing binary for other architectures. There are three ways to run the build script;

* `./build.sh` -- will create a syncthing binary in the current directory (the same as `go test` + `go get` + `go build`)
* `./build.sh tar` -- will create a syncthing tar.gz dist file in the current directory
* `./build.sh all` -- will crosscompile dist files for all supported OS/architecture combinations. This requires Go set up for cross compilation. In particular, it expects [my patched golang-crosscompile](https://github.com/calmh/golang-crosscompile) checked out into `/usr/local/golang-crosscompile` and that you have built Go for all OS/architecture combinations following the instructions in [Dave Cheney's article][crosscompiling].
* `./build.sh embed` -- will embed the GUI files in the `gui/` directory into `gui.files.go`. The next build will include the updated GUI files.

If the tests fail, and you are building the `master` branch, you should be very, very suspicious.

[crosscompiling]: http://dave.cheney.net/2013/07/09/an-introduction-to-cross-compilation-with-go-1-1.

