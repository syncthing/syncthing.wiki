## Desirable properties

 - Builds from git source should describe where they came from - i.e. closest version number, commits since then, and a hash.

 - Builds from release tarballs should have the right version by default.

 - Builds of tarballs from random commits on master *should not* pretend to be a real release version.

The last one is non-negotiable. The first one is highly desirable.

## Current system

Version is decided by git tag, defaults to `unknown-dev`, can be overridden manually.

 1. `go get` and plain `go install` result in `unknown-dev`. This is desired because we have no idea what source the binary was built from.

 2. Builds from master are nicely tagged as previous-version + increasing-number so they are at a glance identifiable for what they are.

 3. Building from tarball is annoying, defaulting to `unknown-dev` so version must be provided manually.

Number three is the pain point.

## With release branch

We could keep a release branch. At each release point, we merge master into the release branch, update the version in the source, tag it, and release.

 1. Version is the correct release version when building from tarball

 2. Version is `unknown-dev` for `go get` and `go install` (because they build from master).

 3. Builds from master will have an at best meaningless version (something like `v0.10+167` for a build between `v0.10.27` an `v0.10.28`) since the relevant tags will be on the release branch instead.

Number three is the pain point, and is worse than in the current setup since it happens *all the time*.

## Two release commits

We could tag releases from master as currently. First we do a commit that updates the version in source to the release version (`v0.10.27`). This is tagged, built and released. Then we immediately have another commit that updates the version in the source to a dev version. (`v0.10.27-dev`).

 1. Version is the correct release version when building from tarball.

 2. Version is `v0.10.27-dev` for `go get` and `go install` (because they build from master).

 3. Builds from master will be tagged `v0.10.27+10` and so on like now.

It's a bunch of busywork at release time, but maybe acceptable... Scriptable, of course.
