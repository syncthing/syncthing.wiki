Jenkins will test pull requests from recognized authors. If the pull request is not from a recognized author, an *admin* needs to tell Jenkins to perform the tests, after giving the patch a manual look over to prevent shenanigans.

To enable testing for this pull request only:

```
@st-jenkins ok to test
```

To enable testing for this pull request, and all future pull requests from the same author:

```
@st-jenkins add to whitelist
```

For pull requests where Jenkins has already run it's tests, but should run them again:

```
@st-jenkins retest this please
```

This is not necessary when new commits are pushed, but if something has changed server side for example.
