This is a walkthrough of my syncthing setup. It shows one way to utilize the capabilities of syncthing and illustrates how it's tested in day to day development. I have two clusters running for two separate use cases. The first is a simple backup mirroring of my photo collection, with one side being read only for safety reasons. This is about 375 GB of data in 78.000 files originating on my "Home Server".

[[case1.png]]

The second case is backup and syncing of the Lightroom catalog and Documents folder from my laptop to both the "Home Server" and the "Offsite Server". This one is running with default settings i.e. all nodes are read/write and can potentially introduce new file data into the cluster, although in practice most changes happen on the Laptop side. This is less data, about 5 GB, but still about 22.000 files.

[[case2.png]]
