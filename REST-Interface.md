Syncthing exposes a REST interface over HTTP on the GUI port. This is used by the GUI code (Javascript) and can be used by other processes wishing to control syncthing. In most cases both the input and output data is in JSON format. The interface is subject to change.

## API Key

To use the POST methods, or any method when authentication is enabled, an API key must be set and used. The API key can be generated in the GUI, or set in the `configuration/gui/apikey` element in the configuration file. To use an API key, set the request header `X-API-Key` to the API key value.

## GET /rest/ping

Returns a `{"ping": "pong"}` object.

```bash
$ curl -s http://localhost:8384/rest/ping | json
{
  "ping": "pong"
}
```

## GET /rest/version

Returns the current syncthing version information.

```bash
$ curl -s http://localhost:8384/rest/version | json
{
  "arch": "amd64",
  "longVersion": "syncthing v0.10.27+3-gea8c3de (go1.4 darwin-amd64 default) jb@syno 2015-03-16 11:01:29 UTC",
  "os": "darwin",
  "version": "v0.10.27+3-gea8c3de"
}
```

## GET /rest/model

Returns information about the current status of a folder.

Parameters: `folder`, the ID of a folder.

```bash
$ curl -s http://localhost:8384/rest/model?folder=lightroom | json
{
  # latest version according to cluster:
  "globalBytes": 13173473780,
  "globalDeleted": 1847,
  "globalFiles": 42106,
  # what we have locally:
  "localBytes": 13173473780,
  "localDeleted": 1847,
  "localFiles": 42106,
  # which part of what we have locally is the latest cluster verision:
  "inSyncBytes": 13173473780,
  "inSyncFiles": 42106,
  # which part of what we have locally should be fetched from the cluster:
  "needBytes": 0,
  "needFiles": 0,
  # various other metadata
  "ignorePatterns": true,
  "invalid": "",
  "state": "idle",
  "stateChanged": "2015-03-16T21:47:28.750853241+01:00",
  "version": 71989
}
```

## GET /rest/connections

Returns the list of current connections and some metadata associated with the connection/peer.

```bash
$ curl -s http://localhost:8384/rest/connections | json
{
  "connections": {
    "SMAHWLH-AP74FAB-QWLDYGV-Q65ASPL-GAAR2TB-KEF5FLB-DRLZCPN-DJBFZAG": {
      "address": "172.21.20.78:22000",
      "at": "2015-03-16T21:51:38.672758819+01:00",
      "clientVersion": "v0.10.27",
      "inBytesTotal": 415980,
      "outBytesTotal": 396300
    }
  },
  "total": {
    "address": "",
    "at": "2015-03-16T21:51:38.672868814+01:00",
    "clientVersion": "",
    "inBytesTotal": 415980,
    "outBytesTotal": 396300
  }
}
```

## GET /rest/completion

Returns the completion percentage (0 to 100) for a given device and folder. Takes `device` and `folder` parameters.

```bash
$ curl -s 'http://localhost:8384/rest/completion?device=ZJCXQL7-M3NP4IC-4KQ7WFU-3NANYUX-AD74QRL-Q5LJ7BH-72KYZHK-GHTAOAK&folder=lightroom' | json
{
  "completion": 0
}
```

## GET /rest/config

Returns the current configuration.

```bash
$ curl -s http://localhost:8384/rest/config | json
{
 # etc
}
```

## GET /rest/config/sync

Returns whether the config is in sync, i.e. whether the running configuration is the same as that on disk.

```bash
$ curl -s http://localhost:8384/rest/config/sync | json
{
  "configInSync": true
}
```

## GET /rest/system

Returns information about current system status and resource usage.

```bash
$ curl -s http://localhost:8384/rest/system | json
{
  "alloc": 30618136,
  "cpuPercent": 0.006944836512046966,
  "extAnnounceOK": {
    "udp4://announce.syncthing.net:22026": true,
    "udp6://announce-v6.syncthing.net:22026": true
  },
  "goroutines": 49,
  "myID": "P56IOI7-MZJNU2Y-IQGDREY-DM2MGTI-MGL3BXN-PQ6W5BM-TBBZ4TJ-XZWICQ2",
  "pathSeparator": "/",
  "sys": 42092792,
  "tilde": "/Users/jb"
}
```

## GET /rest/errors

Returns the list of recent errors.

```bash
$ curl -s http://localhost:8384/rest/errors | json
{
  "errors": [
    {
      "time": "2014-09-18T12:59:26.549953186+02:00",
      "error": "This is an error string"
    }
  ]
}
```

## GET /rest/discovery

Returns the contents of the local discovery cache.

```bash
$ curl -s http://localhost:8384/rest/discovery | jsonpp
{
  "LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q": [
    "192.162.129.11:22000"
  ]
}
```

## GET /rest/deviceid

Verifies and formats a device ID. Accepts all currently valid formats (52 or 56 characters with or without separators, upper or lower case, with trivial substitutions). Takes one parameter, `id`, and returns either a valid device ID in modern format, or an error.

```bash
$ curl -s http://localhost:8384/rest/deviceid?id=1234 | json
{
  "error": "device ID invalid: incorrect length"
}

$ curl -s http://localhost:8384/rest/deviceid?id=p56ioi7m--zjnu2iq-gdr-eydm-2mgtmgl3bxnpq6w5btbbz4tjxzwicq | json
{
  "id": "P56IOI7-MZJNU2Y-IQGDREY-DM2MGTI-MGL3BXN-PQ6W5BM-TBBZ4TJ-XZWICQ2"
}
```

## GET /rest/upgrade

Checks for a possible upgrade and returns an object describing the newest version and upgrade possibility.

```bash
$ curl -s http://localhost:8384/rest/upgrade | json
{
  "latest": "v0.10.27",
  "newer": false,
  "running": "v0.10.27+5-g36c93b7"
}
```

## GET /rest/ignores

Takes one parameter, `folder`, and returns the content of the `.stignore` as the `ignore` field. A second field, `patterns`, provides a compiled version of all included ignore patterns in the form of regular expressions. Excluded items in the `patterns` field have a nonstandard `(?exclude)` marker in front of the regular expression.

```bash
$ curl -s http://localhost:8384/rest/ignores?folder=lightroom | json
{
  "ignore": [
    "/Backups"
  ],
  "patterns": [
    "(?i)^Backups$",
    "(?i)^Backups/.*$"
  ]
}
```

## GET /rest/need

Takes one parameter, `folder`, and returns lists of files which are needed by this device in order for it to become in sync. 

```bash
$ curl -s http://localhost:8384/rest/need?folder=default | json_pp
{
   # Files currently being downloaded
   "progress": [
      {
         "name": "file1",
         "flags": 0,
         "modified": 123123,
         "version": 100,
         "localVersion": 99,
         "numBlocks": 999,
         "size": 130940928
      },
      {
         "name": "file2",
         "flags": 0,
         "modified": 123123,
         "version": 100,
         "localVersion": 99,
         "numBlocks": 999,
         "size": 130940928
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

## GET /rest/report

Returns the data sent in the anonymous usage report.

```bash
$ curl -s http://localhost:8384/rest/report | json
{
  "folderMaxFiles": 42106,
  "folderMaxMiB": 12563,
  "longVersion": "syncthing v0.10.27+5-g36c93b7 (go1.4 darwin-amd64 default) jb@syno 2015-03-16 20:43:34 UTC",
  "memorySize": 16384,
  "memoryUsageMiB": 41,
  "numDevices": 10,
  "numFolders": 4,
  "platform": "darwin-amd64",
  "sha256Perf": 122.38,
  "totFiles": 45180,
  "totMiB": 18151,
  "uniqueID": "6vulmdGw",
  "version": "v0.10.27+5-g36c93b7"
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
$ curl -s http://localhost:8384/rest/tree?folder=default | json_pp
{
   "directory": {
      "file": [123123, 130940928],
      "subdirectory": {
         "another file": [123123, 130940928]
      }
   },
   "rootfile": [123123, 130940928] 
}

$ curl -s http://localhost:8384/rest/tree?folder=default&levels=0 | json_pp
{
   "directory": {},
   "rootfile": [123123, 130940928] 
}

$ curl -s http://localhost:8384/rest/tree?folder=default&levels=1 | json_pp
{
   "directory": {
      "file": [123123, 130940928],
      "subdirectory": {}
   },
   "rootfile": [123123, 130940928]
}

$ curl -s http://localhost:8384/rest/tree?folder=default&prefix=directory/subdirectory | json_pp
{
   "another file": [123123, 130940928]
}

$ curl -s http://localhost:8384/rest/tree?folder=default&prefix=directory&levels=0 | json_pp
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
curl -X POST http://127.0.0.1:8384/rest/discovery/hint?device=LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q\&addr=192.162.129.11:22000
# Or with the X-API-Key header:
curl -X POST --header "X-API-Key: TcE28kVPdtJ8COws1JdM0b2nodj77WeQ" http://127.0.0.1:8384/rest/discovery/hint?device=LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q\&addr=192.162.129.11:22000
```

## POST /rest/scan

Request immediate rescan of a folder, or a specific path within a folder. Takes the mandatory parameter `folder` (folder ID) and the optional parameter `sub` (path relative to the folder root). If `sub` is omitted or empty, the entire folder is scanned for changes, otherwise only the given path (and children, in case it's a directory) is scanned.

Requesting scan of a path that no longer exists, but previously did, is valid and will result in syncthing noticing the deletion of the path in question.

Returns status 200 and no content upon success, or status 500 and a plain text error if an error occurred during scanning.

```bash
curl -X POST http://127.0.0.1:8384/rest/scan?folder=default&sub=foo/bar
```

## POST /rest/upgrade

Perform an upgrade to the newest released version and restart. Does nothing if there is no newer version than currently running.

## POST /rest/ignores

Expects a format similar to the output of `GET` call, but only containing the `ignore` field (`patterns` field should be omitted). It takes one parameter, `folder`, and either updates the content of the `.stignore` echoing it back as a response, or returns an error.

## POST /rest/bump

Moves the file to the top of the download queue.

```bash
curl -X POST http://127.0.0.1:8384/rest/bump?folder=default&file=foo/bar
```
Response contains the same output as `GET /rest/need`
