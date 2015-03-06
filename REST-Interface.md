Syncthing exposes a REST interface over HTTP on the GUI port. This is used by the GUI code (Javascript) and can be used by other processes wishing to control syncthing. In most cases both the input and output data is in JSON format. The interface is subject to change.

## API Key

To use the POST methods, or any method when authentication is enabled, an API key must be set and used. The API key can be generated in the GUI, or set in the `configuration/gui/apikey` element in the configuration file. To use an API key, set the request header `X-API-Key` to the API key value.

## GET /rest/ping

Returns a `{"ping": "pong"}` object.

## GET /rest/version

Restuns the current syncthing version information.

```bash
$ curl -s http://localhost:8080/rest/version | json
{
  "arch": "amd64",
  "longVersion": "syncthing v0.9.17+2-gd7956dd-dirty (go1.3.1 darwin-amd64 default) jb@jborg-mbp.local 2014-09-18 10:52:45 UTC",
  "os": "darwin",
  "version": "v0.9.17+2-gd7956dd-dirty"
}
```

## GET /rest/model

Returns information about the current status of a folder.

Parameters: `folder`, the ID of a folder.

```bash
$ curl -s http://localhost:8080/rest/model?folder=lightroom | jsonpp
{
  # latest version according to cluster:
  "globalBytes": 5429128994,
  "globalDeleted": 452,
  "globalFiles": 23547,
  # what we have locally:
  "localBytes": 5428313970,
  "localDeleted": 452,
  "localFiles": 23536,
  # which part of what we have locally is the latest cluster verision:
  "inSyncBytes": 5428313970,
  "inSyncFiles": 13280,
  # which part of what we have locally should be fetched from the cluster:
  "needBytes": 815024,
  "needFiles": 10267,
  "state": "idle"  # idle, scanning, cleaning or syncing
  "invalid": "",  # non-empty if the folder is stopped due to being invalid
}
```

## GET /rest/connections

Returns the list of current connections and some metadata associated with the connection/peer.

```bash
$ curl -s http://localhost:8080/rest/connections | jsonpp
{
  "LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q": {
    "At": "2014-05-12T22:15:29.554958764-03:00",
    "InBytesTotal": 3064376,
    "OutBytesTotal": 2661387,
    "Address": "192.162.129.11:22000",
    "ClientVersion": "v0.8.5"
  }
}
```

## GET /rest/completion

Returns the completion percentage (0 to 100) for a given device and folder. Takes `device` and `folder` parameters.

```bash
$ curl -s 'http://localhost:8080/rest/completion?device=ZJCXQL7-M3NP4IC-4KQ7WFU-3NANYUX-AD74QRL-Q5LJ7BH-72KYZHK-GHTAOAK&folder=lightroom' | json
{
  "completion": 0
}
```

## GET /rest/config

Returns the current configuration.

```bash
$ curl -s http://localhost:8080/rest/config | jsonpp
{
 # etc
}
```

## GET /rest/config/sync

Returns whether the config is in sync, i.e. whether the running configuration is the same as that on disk.

```bash
$ curl -s http://localhost:8080/rest/config/sync
{"configInSync":true}
```

## GET /rest/system

Returns information about current system status and resource usage.

```bash
$ curl -s http://localhost:8080/rest/system | jsonpp
{
  "alloc": 32147752,  # allocated memory, in use
  "cpuPercent": 0.669829340548344,
  "extAnnounceOK":{"udp4://announce.syncthing.net:22026":true},  # one entry for each configured announce server, true if we are registered with the announce server, false on failure, absent if disabled
  "goroutines": 34,
  "myID": "P56IOI7MZJNU2IQGDREYDM2MGTMGL3BXNPQ6W5BTBBZ4TJXZWICQ",
  "sys": 66463976  # allocated memory, total
}
```

## GET /rest/errors

Returns the list of recent errors.

```bash
$ curl -s http://localhost:8080/rest/errors | json
{
  "errors": [
    {
      "Time": "2014-09-18T12:59:26.549953186+02:00",
      "Error": "This is an error string"
    }
  ]
}
```

## GET /rest/discovery

Returns the contents of the local discovery cache.

```bash
$ curl -s http://localhost:8080/rest/discovery | jsonpp
{
  "LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q": [
    "192.162.129.11:22000"
  ]
}
```

## GET /rest/deviceid

Verifies and formats a device ID. Accepts all currently valid formats (52 or 56 characters with or without separators, upper or lower case, with trivial substitutions). Takes one parameter, `id`, and returns either a valid device ID in modern format, or an error.

```bash
$ curl -s http://localhost:8080/rest/deviceid?id=1234 | json
{
  "error": "device ID invalid: incorrect length"
}

$ curl -s http://localhost:8080/rest/deviceid?id=p56ioi7m--zjnu2iq-gdr-eydm-2mgtmgl3bxnpq6w5btbbz4tjxzwicq | json
{
  "id": "P56IOI7-MZJNU2Y-IQGDREY-DM2MGTI-MGL3BXN-PQ6W5BM-TBBZ4TJ-XZWICQ2"
}
```

## GET /rest/upgrade

Checks for a possible upgrade and returns an object describing the newest version and upgrade possibility.

```bash
$ curl -s http://localhost:8080/rest/upgrade | json
{
  "latest": "v0.9.17",
  "newer": false,  # whether the latest released version is newer than the currently running
  "running": "v0.9.17+5-gb1a31d3"
}
```

## GET /rest/ignores

Takes one parameter, `folder`, and returns the content of the `.stignore` as the `ignore` field. A second field, `patterns`, provides a compiled version of all included ignore patterns in the form of regular expressions. Excluded items in the `patterns` field have a nonstandard `(?exclude)` marker in front of the regular expression.

```bash
$ curl -s http://localhost:8080/rest/ignores?folder=default | json_pp
{
   "ignore" : [
      "Thumbs.db",
      "#include anotherfile",
      "",
      "// Comment",
      "somefile"
   ],
   "patterns": [
    "(?i)^\\.DS_Store$",
    "(?i)^.*/\\.DS_Store$",
    "(?i)^Thumbs\\.db$",
    "(?i)^.*/Thumbs\\.db$",
    "(?exclude)(?i)^importantFile$",
    "(?exclude)(?i)^.*/importantFile$"
  ]
}
```

## GET /rest/need

Takes one parameter, `folder`, and returns lists of files which are needed by this device in order for it to become in sync. 

```bash
$ curl -s http://localhost:8080/rest/need?folder=default | json_pp
{
   # Files currently being downloaded
   "progress": [
      {
         "Name": "file1",
         "Flags": 0,
         "Modified": 123123,
         "Version": 100,
         "LocalVersion": 99,
         "NumBlocks": 999,
         "Size": 130940928
      },
      {
         "Name": "file2",
         "Flags": 0,
         "Modified": 123123,
         "Version": 100,
         "LocalVersion": 99,
         "NumBlocks": 999,
         "Size": 130940928
      }
   ],
   # Files queued to be downloaded next (as per array order)
   "queued": [
      ...   
   ],
   # Files to be downloaded after all queued files will be downloaded. 
   # This happens when we start downloading files, and new files get added while we are downloading.
   "rest": [
      ...
   ]
}
```

## GET /rest/tree

Returns the directory tree of the global model. 
Directories are always JSON objects (map/dictionary), and files are always arrays with two integers.
The first integer is the files modification time, and the second integer is the file size.

The call takes one mandatory `folder` parameter and two optional parameters.
Optional parameter `levels` defines how deep within the tree we want to dwell down (0 based, defaults to unlimited depth)
Optional parameter `prefix` defines a prefix within the tree where to start building the structure.

```bash
$ curl -s http://localhost:8080/rest/tree?folder=default | json_pp
{
   "directory": {
      "file": [123123, 130940928],
      "subdirectory": {
         "another file": [123123, 130940928]
      }
   },
   "rootfile": [123123, 130940928] 
}

$ curl -s http://localhost:8080/rest/tree?folder=default&levels=0 | json_pp
{
   "directory": {},
   "rootfile": [123123, 130940928] 
}

$ curl -s http://localhost:8080/rest/tree?folder=default&levels=1 | json_pp
{
   "directory": {
      "file": [123123, 130940928],
      "subdirectory": {}
   },
   "rootfile": [123123, 130940928]
}

$ curl -s http://localhost:8080/rest/tree?folder=default&prefix=directory/subdirectory | json_pp
{
   "another file": [123123, 130940928]
}

$ curl -s http://localhost:8080/rest/tree?folder=default&prefix=directory&levels=0 | json_pp
{
   "file": [123123, 130940928],
   "subdirectory": {}
}
```

## POST /rest/ping

Returns a `{"ping": "pong"}` object.

## POST /rest/config

Post the full contents of the configuration, in the same format as returned by the corresponding GET request. The configuration will be saved to disk and the configInSync flag set to false. Restart syncthing to activate.

## POST /rest/restart

Post with empty body to immediately restart syncthing.

## POST /rest/reset

Post with empty body to immediately *reset* syncthing. This means renaming all folder directories to temporary, unique names, wiping all indexes and restarting. This should probably not be used during normal operations...

## POST /rest/shutdown

Post with empty body to cause syncthing to exit and not restart.

## POST /rest/error

Post with an error message in the body (plain text) to register a new error. The new error will be displayed on any active GUI clients.

## POST /rest/error/clear

Post with empty to body to remove all recent errors.

## POST /rest/discovery/hint

Post with the query parameters `device` and `addr` to add entries to the discovery cache.

```bash
curl -X POST http://127.0.0.1:8080/rest/discovery/hint?device=LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q\&addr=192.162.129.11:22000
```

## POST /rest/scan

Request immediate rescan of a folder, or a specific path within a folder. Takes the mandatory parameter `folder` (folder ID) and the optional parameter `sub` (path relative to the folder root). If `sub` is omitted or empty, the entire folder is scanned for changes, otherwise only the given path (and children, in case it's a directory) is scanned.

Requesting scan of a path that no longer exists, but previously did, is valid and will result in syncthing noticing the deletion of the path in question.

Returns status 200 and no content upon success, or status 500 and a plain text error if an error occurred during scanning.

```bash
curl -X POST http://127.0.0.1:8080/rest/scan?folder=default&sub=foo/bar
```

## POST /rest/upgrade

Perform an upgrade to the newest released version and restart. Does nothing if there is no newer version than currently running.

## POST /rest/ignores

Expects a format similar to the output of `GET` call, but only containing the `ignore` field (`patterns` field should be omitted). It takes one parameter, `folder`, and either updates the content of the `.stignore` echoing it back as a response, or returns an error.

## POST /rest/bump

Moves the file to the top of the download queue.

```bash
curl -X POST http://127.0.0.1:8080/rest/bump?folder=default&file=foo/bar
```
Response contains the same output as `GET /rest/need`