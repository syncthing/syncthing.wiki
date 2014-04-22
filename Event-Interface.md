Syncthing provides a simple long polling interface for exposing events from the core utility towards a GUI.

To receive events, perform a HTTP GET of /rest/events/<lastSeenID>, where <lastSeenID> is the ID of the last event you've already seen or zero. Syncthing returns a JSON encoded array of event objects, starting at the event just after the one with the last seen ID. There is a limit to the number of events buffered, so if the rate of events is high or the time between polling calls is long some events might be missed. This can be detected by noting a discontinuity in the event IDs.

# Event Structure

Each event is represented by an object similar to the following:

```json
{
    "id": 1,
    "timestamp": "2014-04-22T09:03:11.274499963+02:00",
    "type": "NODE_CONNECTED",
    "params": {
      "node": "LGFPDIT7SKNNJVJZA4FC7QNCRKCE753K72BW5QD2FOZ7FRFEP57Q"
    }
}
```

The top level keys `id`, `timestamp`, `type` and `params` are always present, though `params` may be `null`.

* `id` is a monotonically increasing integer. The first event generated has id `1`, the next has id `2` etc.
* `timestamp` is the time the event was generated.
* `type` indicates the type of (i.e. reason for) the event and is one of the event types below.
* `params` is an object containing optional extra information; the exact structure is determined by the event type.

# Event Types

## TIMEOUT

The timeout event is generated to terminate a long polling request after 300 seconds, if no other event has occurred during the time period. It is special in that it always has an `id` of `-1`. It has no optional parameters. The event ID is not incremented, so a new call with the same `lastSeenID` should be made to subscribe to further events.

## NODE_CONNECT

Generated each time a connection to a node has been established.

Parameters:

* `node`: The node ID of the connected node.

## NODE_DISCONNECT

Generated each time a connection to a node has been terminated.

Parameters:

* `node`: The node ID of the connected node.

## NODE_INDEX

Generated each time new index information is received from a node.

Parameters:

* `node`: The node ID of the connected node.
* `repo`: The repository ID the new index updates.
* `hasBytes`: The number of bytes in all files announced by the node that are of the latest version.
* `totalBytes`: The number of bytes in all files announced by *any* node (including ourselves) that are of the latest version.

`hasBytes` is the sum of up-to-date files on the node in question, while `totalBytes` is the sum of up-to-date files in the entire cluster. The two are equal if the node is entirely up to date ("in sync"). If `hasBytes` is a lower number than `totalBytes` the node lacks the latest version of some files and is presumably in the process of synchronizing those (or it is read-only). The opposite can't happen.

## PULL_START

Generated when syncthing begins synchronizing a file to a newer version.

Parameters:

* `repo`: The repository ID
* `file`: The file name
* `size`: The new file size, in bytes
* `modified`: The file modification timestamp, in Unix epoch seconds
* `flags`: The file mode and permission flags, as defined in the BEP protocol spec.

## PULL_COMPLETE

Generated when syncthing finishes synchronizing a file to a newer version.

Parameters:

* `repo`: The repository ID
* `file`: The file name

## PULL_ERROR

Generated when syncthing failed to synchronize a file to a newer version.

Parameters:

* `repo`: The repository ID
* `file`: The file name
* `error`: An error message describing the error
