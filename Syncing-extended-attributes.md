## Background

Extended attributes are extra file metadata. Their precise form and limitations differ between operating systems and filesystems. In most Unixes, they're a namespaced string name with a small associated value, where "small" means limited to a number of kilobytes, often limited by the filesystem block size and similar. Both the OS API:s and the filesystem in use add their own limitations. In practice the values tend to be small: comment strings, ACL strings, etc. In macOS and Windows the size of attributes isn't explicitly limited and can in some cases be large; historically, macOS has stored icon data and similar in "resource forks", which are exposed as a form of extended attribute. 

Any meaning to be inferred from extended attributes is OS specific. That is, while both FreeBSD and Linux can store complex file ACLs in extended attributes, they are not stored in the same format and the naming rules for the attribute differs, so syncing one to the other is meaningless.

## Mechanics

We aim to implement syncing of extended attributes in the cases where it makes sense -- that is, between nodes sharing the same operating system. If a file has extended attributes originating on Linux we will not apply them when syncing the file on FreeBSD.

When applying extended attributes it's possible that not all attributes will be applied, depending on filesystem limitations. For example, a file that originates on a Linux system on ext4 can be synced to a Linux system on FAT, but we will fail to apply the extended attributes.

When scanning a file we will read and replace the set of extended attributes in the file metadata. If there are extended attributes for another operating system present in the metadata these will be retained, on a best effort basis. That is, touching a file which has Linux extended attributes on a Windows system will generally retain the Linux extended attributes, as long as Syncthing already knew about them and had them in the database. The "best effort" part means we do not make any attempt to make Linux extended attributes survive a rename on Windows, etc.

Some extended attributes require elevated privileges to read or write. It's up to the user to arrange for these permissions.

## Implementation

We treat extended attributes as file metadata, similar to permissions, and store it in the file metadata (`FileInfo`). To detect whether the set of attributes has changed we look at the inode change time (XXX: On macOS and Linux at least, others to be confirmed) and compare to a new local attribute in the FileInfo. In the `FileInfo`, the extended attributes are represented as an ordered list of messages.

```
message FileInfo {
  ...
  repeated ExtendedAttribute extended_attributes = 42;
  ...
  int64 locale_inode_change_time_ns = 1002; // not sent over the wire
}

message ExtendedAttribute {
  OperatingSystem os = 1;
  string name = 2;
  bytes value = 3;
}
```

The `{os, name}` tuple must be unique in the list, so this can be viewed also as a map from `{os, name}` to value.

The `OperatingSystem` type is an enum covering the operating systems where we have extended attribute support: `Linux`, `MacOS`, `Windows`, etc. The name and value are self explanatory. On FreeBSD and NetBSD attributes are namespaced into `user` or `system` by a separate namespace integer, while on other systems the namespace is encoded in the name. We convert the integer to and from a `user.` or `system.` prefix on the string. (This is also how for example golang.org/x/sys/unix does it.)

We will expose some new configuration values on a per folder basis (approximate names inb4 bikeshedding):

- `syncExtendedAttributes`: boolean, to enable or disable the feature. Enabled means in both directions: picking up attributes when scanning, applying them when syncing. (Default TBD, but I'm leaning towards "on".)
- `extendedAttributesFilter`: a list of strings probably, containing something like prefixes, regexps, unanchored string matches... This is a way to say "sync only these attributes", which is by default blank to propagate all attributes.
- `maxExtendedAttributeValueSize`: integer, the largest size of an attribute value we will accept (while scanning), default to something like 1 KiB.
- `maxExtendedAttributesPerFile`: integer, the maximum number of extended attributes we will accept (while scanning), default to something reasonable (but not unlimited).
- `requireSyncingExtendedAttributes`: boolean, whether to consider a failure to read or write extended attributes fatal. This would normally be off, as this is sort of how Syncthing works today, but there are cases where for example not syncing the ACL or MAC attributes makes having the file at all a problem, and the sync must fail.

## Potential problems, annoyances, and caveats

- In practice the operating systems we would support would be Linux, FreeBSD, Windows, and macOS, plus *maybe* NetBSD and Solaris/Illumos. I've added these as "maybe" because they round to 0.0% of the user base together, and if it turns out to be annoying I propose skipping them. In practice I think NetBSD has the same API as FreeBSD and might happen "for free" while Solaris/Illumos is going to be wildly different.

- We need to be able to pick up extended-attribute-only changes when scanning, as in when a user changes an ACL or removes a quarantine attribute. God knows how this is exposed, as reading the entire attribute list just to check if it changed seems like a significantly slower operation than a regular lstat().

- We need to implement a read-merge-write thing for syncing extended attributes only, similar to the permission-only shortcut that exists today. This is something that can potentially fail, and if it does I'm not sure how we'd go about rolling it back either.

- The FileInfo might grow large. We'll have limits in place to prevent unreasonable things like multi-megabyte attributes, but there is still an increase in size. Of course, if extended attributes are not in use, or the feature is disabled, this isn't an issue.