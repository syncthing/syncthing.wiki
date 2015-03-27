Security is one of the primary project goals. This means that it should not be possible for an attacker to join a cluster uninvited, and it should not be possible to extract private information from intercepted traffic. Currently this is implemented as follows.

All traffic is protected by TLS. To prevent uninvited nodes from joining a cluster, the certificate fingerprint of each node is compared to a preset list of acceptable nodes at connection establishment. The fingerprint is computed as the SHA-256 hash of the certificate and displayed in BASE32 encoding to form a reasonably compact and convenient string.

Incoming requests for file data are verified to the extent that the requested file name must exist in the local index and the global model.

For information about ensuring you are running the code you think you are and for reporting security vulnerabilities, please see the official [security page](http://syncthing.net/security.html).

Also, take a look at the page about [[Information Leakage]] to understand what you are telling the world about yourself just by running Syncthing.
