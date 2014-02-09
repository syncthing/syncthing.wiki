# Installing and Starting Up

syncthing will synchronize a single directory between a cluster of nodes that you configure. Each node will have its own unique ID. Only nodes with an ID listed in the config file are allowed to connect. The ID corresponds to the TLS certificate fingerprint of that node.

Download syncthing for your OS/architecture from https://github.com/calmh/syncthing/releases and unpack it:

    $ tar zxvf syncthing-linux-amd64-tar.gz

Run syncthing on the first node to let it create its config and certificate:

    $ syncthing
    2014/02/09 22:03:29 INFO: Generating RSA certificate and key...
    2014/02/09 22:03:32 OK: Created RSA certificate file
    2014/02/09 22:03:32 OK: Created RSA key file
    [C6JEY] 2014/02/09 22:03:32 INFO: Version v0.5.4
    [C6JEY] 2014/02/09 22:03:32 INFO: My ID: C6JEY4C6HY2RG4C5256YTP3SMNYTL5GMSE6CQCOAMDBWBEVGXBKA
    [C6JEY] 2014/02/09 22:03:32 INFO: No config file; starting with empty defaults
    [C6JEY] 2014/02/09 22:03:32 INFO: Edit /Users/jb/.syncthing/config.xml to taste or use the GUI
    [C6JEY] 2014/02/09 22:03:32 INFO: Starting web GUI on http://127.0.0.1:8080

Do the same on the second node. At this point you have two nodes, each with their own certificate and ID. You will now need to configure both nodes to talk to the other and synchronize a common directory.

Syncthing will have created a template configuration file at `~/.syncthing/config.xml`. This contains the path to the repository directory, the list of cluster members and various configurations settings. You might want to look this file over and possibly change the repository directory.

The list of cluster members in the configuration should be the same on all nodes and list all nodes that make up the cluster. You can add the cluster nodes in this configuration file. Changes to the configuration file only take effect on restarting syncthing.

You can also use the GUI, by default available on http://127.0.0.1:8080/ to add each node to the other.

If the nodes are running on the same network, or are reachable on port 22000 from the outside world, you can set all addresses to "dynamic" and they will find each other using automatic discovery.

# Accessing the GUI

The web based GUI is enabled per default on localhost only. Surf to http://127.0.0.1:8080/ to access it.

# Excluding Files

syncthing looks for files named `.stignore` while walking the
repository. The file is expected to contain glob patterns of file names
to ignore. Patterns are matched on file name only and apply to files in
the same directory as the `.stignore` file and in directories lower down
in the hierarchy.

The `.stignore` files are local to each node and will not be synchronized between nodes in a cluster.
