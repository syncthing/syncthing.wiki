There's a lot that happens behind the covers, and syncthing is generally quite silent about it. A number of environment variables can be used to set the logging to verbose for various parts of the program, and to enable profiling.

## STTRACE

The environment variable `STTRACE` can be set to a comma separated list of "facilities", to enable extra debugging information for said facility. A facility generally maps to a Go package, although there are a few extra that map to parts of the `main` package. Currently, the following facilities are supported (an up to date list is always printed by `syncthing --help`):

```
               - "beacon"   (the beacon package)
               - "discover" (the discover package)
               - "files"    (the files package)
               - "net"      (the main package; connections & network messages)
               - "model"    (the model package)
               - "scanner"  (the scanner package)
               - "upnp"     (the upnp package)
               - "xdr"      (the xdr package)
               - "all"      (all of the above)
```

The debug output is often of the kind that it doesn't make much sense without looking at the code. The purpose of the different packages / facilities are something like this:

* beacon sends and receives UDP broadcasts used by the local discovery system. Debugging here will show which interfaces and addresses are selected for broadcasts, etc.
* discover sends and received local discovery packets. Debugging here will output the parsed packets, nodes that get registered etc.
* files keeps track of lists of files with metadata and figures out which is the newest version of each.
* net shows connection attempts, incoming connections, and the low level error when connection attempts fail.
* model is the largest chunk of the system; this is where pulling of out of date files happen, indexes sent and received, and incoming requests for file chunks are logged.
* scanner is the local filesystem scanner. Debugging here will output information about changed and unchanged files.
* upnp is the upnp talker.
* xdr is the low level protocol encoder. Debugging here will output all bytes sent/received over the sync connection. Very verbose.
* all simply enabled debugging of all facilities.

Enabling any of the facilities will also change the log format to include microsecond timestamps and file names plus line numbers. This can be used to enable this extra information on the normal logging level, without enabling any debugging: `STTRACE=somethingnonexistent` for example.

Under Unix (including Mac) the easiest way to run syncthing with an environment variable set is to prepend the variable to the command line. I.e:

`$ STTRACE=model syncthing`

On windows, it needs to be set prior to running syncthing.

```
C:\> set STTRACE=model
C:\> syncthing
```


## STPROFILER

The `STPROFILER` environment variable sets the listen address for the HTTP profiler. If set to for example `:9090` the profiler will start and listen on port 9090. http://localhost:9090/debug/pprof is then the address to the profiler. Se `go tool pprof` for more information.