## Local State

Left side of the screen show local state (your device state). 

You can see a list of folders and when you click on one folder name, you can see more information about these folder.

Next to folder name, you can see one text about the state of the folder:  
 - **Unknown**  
 - **Unshared**  
You have not shared this folder  
 - **Stopped**  
 - **Scanning**  
    Scanning local folder files and seeking changes  
 - **Up to Date**  
    This device has the last version of this folder. The folder is synchronized.  
    If it's a Folder Master, you always see "Up to Date" and never "Syncing"  
 - **Syncing**  
    Synchronizing and downloading updates to the folder from a remote device  

In the information about each folder, you can see information about number and size of folder items:  
 - **Global State**  
    Show how much files there are between all devices in this folder.  
 - **Local State**  
    Show how much files this node currently has. This is the number of files in this folder that have been downloaded locally.  

> :warning: If this number is different of Global State, can means that this folder it's not synchronized or that you have defined **ignore patterns** and not all folder files are being synchronized in this device. 

##Remote State

Bottom right side of the screen show the overall state of the remote devices (overall summing all folders)

If a device has one or more folders to sync, you will see the message: Syncing and the remaining percentage.

> :warning: You can know when you are uploading files to one remote device, but **you can't know which folders are out of sync in each device**.