## The system cannot find the path specified. (In syncthing logs)

If you see a warning message with `Folder 'XYZ' isn't making any progress." "... pausing puller for a minute`, check log files and find for a message similar to:

```
[F23IN] HH:MM:SS INFO: Puller (folder "your_repository_folder", file "A_very_long_path"): dst create: open C:\your_repository_folder\A_very_long_path\~syncthing~.some_file_name.tmp: The system cannot find the path specified.
```

If you find a similar message, the problem is that by "default" windows does not support path that is longer than 255 characters.

The solution is to edit the config.xml file and replace `c:\` with `\\?\C:\`
Now the the overall path length is limited 'only' to approximately 32,000 characters ;)

But beware, the limit for the name of each file remains of 255 characters.
