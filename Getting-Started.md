# Installing and Starting Up

syncthing will synchronize a single directory between a cluster of nodes that you configure. Each node will have its own unique ID. Only nodes with an ID listed in the config file are allowed to connect. The ID corresponds to the TLS certificate fingerprint of that node.

Download syncthing for your OS/architecture from https://github.com/calmh/syncthing/releases and unpack it:

    $ tar zxvf syncthing-linux-amd64-tar.gz

Check out the options:

    $ syncthing --help
    Usage:
      syncthing [options]
    ...

Run syncthing on the first node to let it create its config directory and certificate:

    $ syncthing
    19:54:18 INFO: Version v0.3.1
    19:54:19 OK: Created TLS certificate file
    19:54:19 OK: Created TLS key file
    19:54:19 INFO: My ID: NCTBZAAHXR6ZZP3D7SL3DLYFFQERMW4Q
    19:54:19 FATAL: No config file

Take note of the "My ID: ..." line.

Now do the same for the second node, again taking note of the "My ID: ..." line. At this point you have two nodes, each with their own certificate and ID. You will now need to configure both nodes to talk to the other and synchronize a common directory.

You can now create your config file under

    ~/.syncthing/syncthing.ini

This file should be the same on all nodes. It will look something like this:

    [repository]
    dir = ~/Synced
    
    [nodes]
    NCTBZAAHXR6ZZP3D7SL3DLYFFQERMW4Q = 172.16.32.1:22000 192.23.34.56:22000
    CUGAE43Y5N64CRJU26YFH6MTWPSBLSUL = dynamic

This assumes that the first node is reachable on either of the two addresses listed (perhaps one internal and one port-forwarded external) and that the other node will be automatically discovered.

If the nodes are running on the same network, or are reachable on port 22000 from the outside world, you can set all addresses to "dynamic" and they will find each other using automatic discovery. (This discovery, including port numbers, can be tweaked or disabled using command line options.)

Start syncthing on both nodes. For the cautious, one side can be set to be read only.

    $ syncthing --ro
    20:07:20 INFO: Version v0.3.1
    20:07:21 INFO: My ID: NCTBZAAHXR6ZZP3D7SL3DLYFFQERMW4Q
    20:07:21 INFO: Loading index cache
    20:07:21 INFO: Populating repository index
    20:07:21 INFO: Listening for incoming connections
    20:07:21 INFO: Attempting to connect to other nodes
    20:07:21 INFO: Sending local discovery announcements
    20:07:21 INFO: Sending external discovery announcements
    20:07:37 INFO: Connected to node CUGAE43Y5N64CRJU26YFH6MTWPSBLSUL
    20:07:37 INFO: Sent initial index to node CUGAE43Y5N64CRJU26YFH6MTWPSBLSUL
    20:08:21 INFO:      4 files, 100.00 MiB in cluster
    20:08:21 INFO:      4 files, 101.36 MiB in local repo
    20:08:21 INFO:      1 files,        0 B in to synchronize
    ...

You should see the synchronization start and then finish a short while later. Add nodes to taste.

# Enabling the GUI

The web based GUI is disabled per default. To enable and access it you
must start syncthing with the `--gui` command line option, giving a
listen address. For example:

    $ syncthing --gui 127.0.0.1:8080

You then point your browser to the given address.

# Excluding Files

syncthing looks for files named `.stignore` while walking the
repository. The file is expected to contain glob patterns of file names
to ignore. Patterns are matched on file name only and apply to files in
the same directory as the `.stignore` file and in directories lower down
in the hierarchy.

The `.stignore` files are local to each node and will not be synchronized between nodes in a cluster.
