This page is a guide to solve common issues one observes when using Syncthing.
Syncthing is a peer to peer application, which means devices can be offline for a long time. Therefore it is non-trivial to know the 'most' up-to-date state. It is therefore important to understand the [details of the GUI](https://github.com/syncthing/syncthing/wiki/Explanation-of-Web-Interface).
Note that this guide is a work in progress.

## One of my devices stays offline
(tbd)

## Synchronization is not completing
Why is the sync percentage is stuck (e.g. ~70%)?

1. Check if there are files out of sync. Have a look at the details of the folder and click 'Out of Sync'.
1. Check if your device uses a different ignore pattern from other devices. Your device will never pull files from other devices which are ignored on your machine.
1. Check if the folder is labeled as a 'master' folder. Master folders will never pull files from other devices.
1. Wait a bit longer or restart Syncthing. Pulling in big files can take a while.
1. Make sure you only have a single GUI open in your browser. Opening two Syncthing GUIs in a single browser, using the same domain name (e.g. localhost) will not work. Read the [FAQ about CSRF tokens](https://github.com/syncthing/syncthing/wiki/FAQ#how-do-i-access-the-web-gui-from-another-computer).
1. Run Syncthing with the [STTRACE=model option](https://github.com/syncthing/syncthing/wiki/Debugging#sttrace). This makes Syncthing much more verbose about the synchronization process.
1. Analyze the internal state of Syncthing using the REST API:
```curl -s -k --header "X-API-Key: TcXwi21okj2di3289h" 'https://localhost:8384/rest/db/status?folder=camera'```. Customize the API key (`TcXwi21okj2di3289h`) and the folder name (`camera`) with your device-specific information. The output of this command is very valuable, if you cannot analyze this yourself, please ask it on [our forum](https://forum.syncthing.net/).

## I don't know what to do
Try to analyze why the problem might occur. Is your disk full? Are you connected to the Internet? Is your file in use? etc. If you are still stuck, you can post a detailed summary of your problem on [our forum](https://forum.syncthing.net/) and we will try to help you in our spare time.

