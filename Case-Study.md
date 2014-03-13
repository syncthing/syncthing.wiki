This is a walkthrough of my syncthing setup. It shows one way to utilize the capabilities of syncthing and illustrates how it's tested in day to day development. I have two clusters running for two separate use cases. 

The first case is backup and syncing of the Lightroom catalog and Documents folder from my laptop to both the "Home Server" and the "Offsite Server". This is about 5 GB of data in 22.000 files. In this setup the "Laptop" node is set to read only, since it will be the master source of data. Remember, "read only" in this case means from the cluster point of view i.e. it will never overwrite local files with data from the cluster, however it will introduce new data *into* the cluster as it is changed locally.

[[case2.png]]

The second is a simple backup mirroring of my photo collection, with one side being read only for safety reasons. This is about 375 GB of data in 78.000 files originating on my "Home Server". Since these change fairly rarely I've decreased the scan interval from once every minute to once every hour. The listening port has been changed from `:22000` to `:22001` to avoid conflicts with the first cluster.

[[case1.png]]

## Configuration

For the first cluster setup, this is the `config.xml` from the laptop:

```xml
<configuration version="1">
    <repository directory="~/Sync">
        <node id="XNYUM3SCMTDEJQ5ASGAI74ZKJAWGTRA7F3FP6262OS4XAXMKGUYQ" name="laptop">
            <address>dynamic</address>
        </node>
        <node id="AWTTGVQIJJTBUI5XEES4NHYELTCJ5Q6QSVDAVZPVKCY2PPTSQTVQ" name="offsite-server">
            <address>dynamic</address>
        </node>
        <node id="HYRGTFWXKDLRPD7CNBYVCE3DRCP4XGNYLKHEZ43SZM5TKZJ7ZHUA" name="home-server">
            <address>dynamic</address>
        </node>
    </repository>
    <options>
        <listenAddress>:22000</listenAddress>
        <readOnly>true</readOnly>
        <allowDelete>false</allowDelete>
        <followSymlinks>true</followSymlinks>
        <guiEnabled>true</guiEnabled>
        <guiAddress>127.0.0.1:8080</guiAddress>
        <globalAnnounceServer>announce.syncthing.net:22025</globalAnnounceServer>
        <globalAnnounceEnabled>true</globalAnnounceEnabled>
        <localAnnounceEnabled>true</localAnnounceEnabled>
        <parallelRequests>32</parallelRequests>
        <maxSendKbps>0</maxSendKbps>
        <rescanIntervalS>60</rescanIntervalS>
        <reconnectionIntervalS>60</reconnectionIntervalS>
        <maxChangeKbps>1000</maxChangeKbps>
        <startBrowser>false</startBrowser>
    </options>
</configuration>
```

You can see the ID:s for all three nodes, with descriptive names, and the `readOnly` attribute having been changed to `true`. All addresses are set to `dynamic` so the nodes will find each other by discovery. This works well regardless of where the laptop happens to be, network wise. If it's out roaming it won't be able to connect to the home server behind NAT (I haven't bothered to set up a port forward), however it will sync with the offsite server which will pass on the changes.

Another interesting aspect of this config is that the repository directory is set to it's default of `~/Sync` even though that's not actually where I keep the files in question. Instead, that folder just contains two symlinks:

```
$ ls -l Sync/
total 16
lrwxr-xr-x  1 jb  staff  12 Mar 13 21:55 Documents@ -> ../Documents
lrwxr-xr-x  1 jb  staff  12 Jan 31 19:54 Lightroom@ -> ../Lightroom
```

Since `followSymlinks` is `true` (the default), these will be followed and the cluster will see the files as if they were actually in those two directories. Other nodes can do similar things if the two directories should be on different partitions or something similar.

On the laptop I keep syncthing running by using a LaunchAgent, a Mac OS X specific concept of a user specific service. This is the contents of `~/Library/LaunchAgents/se.nym.syncthing.plist` which will make sure syncthing starts on login:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
	<dict>
		<key>Label</key>
		<string>se.nym.syncthing</string>
		<key>ProgramArguments</key>
		<array>
			<string>/Users/jb/bin/syncthing</string>
		</array>
		<key>EnvironmentVariables</key>
		<dict>
			<key>HOME</key>
			<string>/Users/jb</string>
			<key>STNORESTART</key>
			<string>1</string>
		</dict>
		<key>RunAtLoad</key>
		<true/>
	</dict>
</plist>
```

On the offsite server, the `config.xml` is almost the same as on the laptop, but not read only and with the `Sync` directory on a separate partition with more space than `/home`:

```xml
<configuration version="1">
    <repository directory="/data/Sync">
        <node id="AWTTGVQIJJTBUI5XEES4NHYELTCJ5Q6QSVDAVZPVKCY2PPTSQTVQ" name="offsite-server">
            <address>dynamic</address>
        </node>
        <node id="HYRGTFWXKDLRPD7CNBYVCE3DRCP4XGNYLKHEZ43SZM5TKZJ7ZHUA" name="home-server">
            <address>dynamic</address>
        </node>
        <node id="XNYUM3SCMTDEJQ5ASGAI74ZKJAWGTRA7F3FP6262OS4XAXMKGUYQ" name="laptop">
            <address>dynamic</address>
        </node>
    </repository>
    <options>
        <listenAddress>:22000</listenAddress>
        <readOnly>false</readOnly>
        <allowDelete>true</allowDelete>
        <followSymlinks>true</followSymlinks>
        <guiEnabled>true</guiEnabled>
        <guiAddress>:8080</guiAddress>
        <globalAnnounceServer>announce.syncthing.net:22025</globalAnnounceServer>
        <globalAnnounceEnabled>true</globalAnnounceEnabled>
        <localAnnounceEnabled>true</localAnnounceEnabled>
        <parallelRequests>16</parallelRequests>
        <maxSendKbps>0</maxSendKbps>
        <rescanIntervalS>60</rescanIntervalS>
        <reconnectionIntervalS>60</reconnectionIntervalS>
        <maxChangeKbps>1000</maxChangeKbps>
        <startBrowser>true</startBrowser>
    </options>
</configuration>
```

Here, I keep syncthing running with the help of a `runit` service:

```
$ cat /etc/service/syncthing/run 
#!/bin/bash

exec su - jb -c ~jb/bin/syncthing
```

The home server setup is almost identical, apart from using SMF to keep syncthing running. If you run that kind of thing you already know how to set that up...