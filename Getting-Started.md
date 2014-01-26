# Installing and Starting Up

syncthing will synchronize a single directory between a cluster of nodes that you configure. Each node will have its own unique ID. Only nodes with an ID listed in the config file are allowed to connect. The ID corresponds to the TLS certificate fingerprint of that node.

Download syncthing for your OS/architecture from https://github.com/calmh/syncthing/releases and unpack it:

    $ tar zxvf syncthing-linux-amd64-tar.gz

Run syncthing on the first node to let it create its config and certificate:

    $ syncthing
    2014/01/26 14:34:16 INFO: Generating RSA certificate and key...
    2014/01/26 14:34:20 OK: Created RSA certificate file
    2014/01/26 14:34:20 OK: Created RSA key file
    [AP2VK] 2014/01/26 14:34:20 INFO: My ID: AP2VKIBCC4QY4FT647GP6G6ZY55BISTFV6LYUZCVYMLLVSXC3RYQ
    [AP2VK] 2014/01/26 14:34:20 INFO: No config file; creating a template
    [AP2VK] 2014/01/26 14:34:20 INFO: Edit ~/.syncthing/syncthing.ini to suit and restart syncthing.

Take note of the "My ID: ..." line.

Now do the same for the second node, again taking note of the "My ID: ..." line. At this point you have two nodes, each with their own certificate and ID. You will now need to configure both nodes to talk to the other and synchronize a common directory.

Syncthing will have created a template configuration file at `~/.syncthing/syncthing.ini`. This contains the repository directory, the list of cluster members and various configurations settings. The list of cluster members should be the same on all nodes and list all nodes that make up the cluster. After adding in the nodes, the file will look something like this;

    [repository]
    dir = ~/Sync
    
    [nodes]
    AP2VKIBCC4QY4FT647GP6G6ZY55BISTFV6LYUZCVYMLLVSXC3RYQ = dynamic
    XNYUM3SCMTDEJQ5ASGAI74ZKJAWGTRA7F3FP6262OS4XAXMKGUYQ = dynamic
    
    [settings]
    ...

If the nodes are running on the same network, or are reachable on port 22000 from the outside world, you can set all addresses to "dynamic" and they will find each other using automatic discovery.

Start syncthing on both nodes.

    $ syncthing
    [XNYUM] 2014/01/26 14:27:55 INFO: Version v0.4.3-7-gea5ef28
    [XNYUM] 2014/01/26 14:27:55 INFO: My ID: XNYUM3SCMTDEJQ5ASGAI74ZKJAWGTRA7F3FP6262OS4XAXMKGUYQ
    [XNYUM] 2014/01/26 14:27:55 INFO: Starting web GUI on http://127.0.0.1:8080
    [XNYUM] 2014/01/26 14:27:55 INFO: Populating repository index
    [XNYUM] 2014/01/26 14:28:30 INFO: Listening for incoming connections
    [XNYUM] 2014/01/26 14:28:30 INFO: Attempting to connect to other nodes
    [XNYUM] 2014/01/26 14:28:30 OK: Ready to synchronize (read only; no external updates accepted)
    [XNYUM] 2014/01/26 14:28:30 INFO: Sending local discovery announcements
    [XNYUM] 2014/01/26 14:28:30 INFO: Sending external discovery announcements
    [XNYUM] 2014/01/26 14:29:30 INFO:   2558 files,   1.82 GiB in cluster
    [XNYUM] 2014/01/26 14:29:30 INFO:   2558 files,   1.82 GiB in local repo
    [XNYUM] 2014/01/26 14:29:30 INFO:      0 files,        0 B to synchronize
    [XNYUM] 2014/01/26 14:33:30 INFO: AP2VK: 32.1 kb/s in, 0 b/s out
    ...

# Accessing the GUI

The web based GUI is enabled per default on localhost only. Surf to http://127.0.0.1:8080/ to access it.

# Excluding Files

syncthing looks for files named `.stignore` while walking the
repository. The file is expected to contain glob patterns of file names
to ignore. Patterns are matched on file name only and apply to files in
the same directory as the `.stignore` file and in directories lower down
in the hierarchy.

The `.stignore` files are local to each node and will not be synchronized between nodes in a cluster.
