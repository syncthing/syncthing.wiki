The REST interface is cleaned up somewhat in the v0.11 release.

## Path Changes

The paths are have been sorted into categories and in some cases renamed to better reflect the action. The categories are;

* `/rest/db` - Database access. These calls may be expensive in terms of CPU and disk IO.
* `/rest/system` - Calls related to the operation of Syncthing itself.
* `/rest/events` - The event interface (unchanged).
* `/rest/stats` - Persistent device and folder statistics (unchanged).
* `/rest/svc` - Various other services; i.e. translating device IDs, the usage report, ...

The following table maps old paths to new.

<table>
<tr><th>Old Path (v0.10)</th><th>New Path (v0.11)</th><th>Methods</th>
<tr><td>/rest/autocomplete/directory</td> <td>/rest/system/browse</td><td>GET</td>
<tr><td>/rest/bump</td> <td>/rest/db/prio</td><td>POST</td>
<tr><td>/rest/completion</td> <td>/rest/db/completion</td><td>GET</td>
<tr><td>/rest/config/sync</td> <td>/rest/system/config/insync</td><td>GET</td>
<tr><td>/rest/config</td> <td>/rest/system/config</td><td>GET & POST</td>
<tr><td>/rest/connections</td> <td>/rest/system/connections</td><td>GET</td>
<tr><td>/rest/deviceid</td> <td>/rest/svc/deviceid</td><td>GET</td>
<tr><td>/rest/discovery</td> <td>/rest/system/discovery</td><td>GET & POST</td>
<tr><td>/rest/error/clear</td> <td>/rest/system/error/clear</td><td>POST</td>
<tr><td>/rest/errors</td> <td>/rest/system/error</td><td>GET & POST</td>
<tr><td>/rest/events</td> <td><i>unchanged</i></td><td>GET</td>
<tr><td>/rest/filestatus</td> <td>/rest/db/file</td><td>GET</td>
<tr><td>/rest/ignores</td> <td>/rest/db/ignores</td><td>GET & POST</td>
<tr><td>/rest/lang</td> <td>/rest/svc/lang</td><td>GET</td>
<tr><td>/rest/model/override</td> <td>/rest/db/override</td><td>POST</td>
<tr><td>/rest/model</td> <td>/rest/db/status</td><td>GET</td>
<tr><td>/rest/need</td> <td>/rest/db/need</td><td>GET</td>
<tr><td>/rest/ping</td> <td>/rest/system/ping</td><td>GET & POST</td>
<tr><td>/rest/report</td> <td>/rest/svc/report</td><td>GET</td>
<tr><td>/rest/reset</td> <td>/rest/system/reset</td><td>POST</td>
<tr><td>/rest/restart</td> <td>/rest/system/restart</td><td>POST</td>
<tr><td>/rest/scan</td> <td>/rest/db/scan</td><td>POST</td>
<tr><td>/rest/shutdown</td> <td>/rest/system/shutdown</td><td>POST</td>
<tr><td>/rest/stats/device</td> <td><i>unchanged</i></td><td>GET</td>
<tr><td>/rest/stats/folder</td> <td><i>unchanged</i></td><td>GET</td>
<tr><td>/rest/system</td> <td>/rest/system/status</td><td>GET</td>
<tr><td>/rest/tree</td> <td>/rest/db/browse</td><td>GET</td>
<tr><td>/rest/upgrade</td> <td>/rest/system/upgrade</td><td>GET & POST</td>
<tr><td>/rest/version</td> <td>/rest/system/version</td><td>GET</td>
</table>

## Output Changes

Keys are now consistenly `lowerCamelCase` instead of previously sometimes being `UpperCamelCase`.

The output of `/rest/system/connections` [changed](https://github.com/syncthing/syncthing/pull/1600). It moves the list of devices to a separate `connections` field. Thus the old output,

```
{  
   "SJ3BZVN":{  
      "At":"2015-03-18T21:56:46.6428785+01:00",
      "InBytesTotal":4758908,
      "OutBytesTotal":4758728,
      "Address":"192.168.79.45:54689",
      "ClientVersion":"v0.10.27"
   },
   "total":{  
      "At":"2015-03-18T21:56:46.6428785+01:00",
      "InBytesTotal":14348332,
      "OutBytesTotal":14278380,
      "Address":"",
      "ClientVersion":""
   }
}
```

has now become:

```
{  
   "connections": {  
      "SJ3BZVN": {  
         "at": "2015-03-18T21:56:46.6428785+01:00",
         "inBytesTotal": 4758908,
         "outBytesTotal": 4758728,
         "address": "192.168.79.45:54689",
         "clientVersion": "v0.11.0"
      }
   },
   "total":{  
      "at": "2015-03-18T21:56:46.6428785+01:00",
      "inBytesTotal": 14348332,
      "outBytesTotal": 14278380,
      "address": "",
      "clientVersion": ""
   }
}
```

## Version changes

Version fields, where present (`/rest/db/file` and `/rest/db/need`), are now arrays instead of plain counters. What would previously be `"version": 42` is now something along the lines of `"version": ["123456789012345678:42"]`.
