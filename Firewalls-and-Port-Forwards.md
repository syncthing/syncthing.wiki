# Port Forwards

If you have a NAT router which supports UPnP, the easiest way to get a working port forward is to make sure UPnP setting is enabled on both syncthing and the router – syncthing will try to handle the rest. If it succeeds you will see a message in the console saying:
```
Created UPnP port mapping for external port XXXXX on UPnP device YYYYY. 
```
If this is not possible or desirable you should set up a port forward for port **22000/TCP**, or the port set in the *Sync Protocol Listen Address* setting.

Please note that the external forwarded port and the internal destination port has to be the same.

# Local Firewall

If your PC has a local firewall, you will need to open the following ports for incoming traffic:

 * Port **22000/TCP** (or the actual listening port if you have changed the *Sync Protocol Listen Address* setting.)
 * Port **21025/UDP** (for discovery broadcasts)

# Remote Web GUI

To be able to access the web GUI from other computers, you need to change the *GUI Listen Address* setting from the default `127.0.0.1:8080` to `0.0.0.0:8080`. You also need to open the port in your local firewall if you have one.
