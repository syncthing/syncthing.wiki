# Windows
TODO

# MacOS
TODO

# Linux
## Ubuntu like systems

1. Click the dashboard (hit 'Win' button).
2. Open 'Startup Applications'.
3. Click 'Add'.
4. Fill out the form:
    * Name: Syncthing
    * Command: /path/to/syncthing/binary -no-browser -home="/home/your_user/.config/syncthing"

## Supervisord
Add following to your /etc/supervisord.conf.

    [program:syncthing]
    command = /path/to/syncthing/binary -no-browser -home="/home/some_user/.config/syncthing"
    directory = /home/some_user/
    autorestart = True
    user = some_user

## systemd

To start and/or enable syncthing execute the following, replacing 'user' with your username.

    systemctl start syncthing@user
    systemctl enable syncthing@user