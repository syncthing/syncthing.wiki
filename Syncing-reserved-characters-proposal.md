Moved to https://github.com/syncthing/syncthing/issues/9539 so people could comment, as the Wiki is restricted.

The following proposal was inspired by @JanKanis' [recent comments](https://github.com/syncthing/syncthing/pull/7876#issuecomment-2080435103).

# Goal

As a user, I want to sync filenames containing reserved/unsupported/special characters on any filesystem. For example, I want to sync filenames containing `/\"*:<>?|` characters on NTFS, exFAT, FAT32 and reFS filesystems, which disallows these characters in filenames. For more information, see https://github.com/syncthing/syncthing/pull/7876.

# Proposed solution

Each folder will be configured to use an encoder. Initially, there will be two encoders: "Default" and "FAT".

Both existing, and newly created, folders will work exactly as they do now, and will be configured to use the "Default" encoder. The Default encoder is really a misnomer, as it doesn't actually encode or decode anything. In fact, it works exactly as Syncthing works now, and is described as the "Default encoder" in order to differentiate it from other encoders. We could also call it "None", or "Passthrough encoder", but "Default" seems the best choice for non-technical users. The user can change this setting via folder options.

When a new folder is created, Syncthing could use [shirou/gopsutil](https://github.com/shirou/gopsutil/blob/65b5fa32b9430e1969b688f837bf7467f2a03fac/disk/disk.go#L30) to determine the folder's underlying filesystem. But [according](
https://github.com/syncthing/syncthing/issues/9395#issuecomment-1923367573) to @AudriusButkevicius: "This is not reliable, esp on android which actively lies to make applications think certain things are supported." Instead, Syncthing could try to create files with `/\"*:<>?|` in the filenames. If it can't, it could set the folder's encoder to FAT. But if it guesses wrong, this could lead to [issues](#recovering-from-folders-containing-both-encoded-and-decoded-filenames), if the user changes the folder back to using the Default encoder. Best to leave this choice up to the user. The user can change this setting via folder options.

## The encoders

### The Default encoder

The Default encoder, as described above, is not really an encoder, as it reads and writes filenames on disk "as is," without any encoding. It does not reject or ignore any filenames it receives. It is designed to be used on filesystems that allow all characters except `/` and `NUL`, but it can be used on any filesystem. If it's used on a FAT-based filesystem, filenames with reserved characters won't be able to be written to disk, leading to out-of-sync errors if it receives them.

### The FAT encoder

The FAT encoder is designed to be used on filesystems that disallow the characters `/\"*:<>?|` in filenames. When filenames with these characters are written to disk, the FAT encoder encodes the filename in a format that the filesystem will accept. When read from disk, the filename is then decoded before being sent. The FAT encoder can be used on any filesystem, but there is no reason to run it on a non-FAT filesystem.

## Potential issues

Here's a list of potential issues I can think of, and how we can address them:

### 1. A Default encoder finds an encoded filename on disk

This may occur when a user has a folder configured to use the FAT encoder, the folder contains encoded filenames, and the user then changes the folder's encoder back to Default (or they downgrade Syncthing). When the Default encoder reads these filenames from disk, it will log warning messages, but will send these filenames "as is."

### 2. A FAT encoder receives an encoded filename

This may occur when a Default encoder finds an encoded filename on disk (described above) and sends it to a FAT encoder.

This issue is most likely a mis-configuration issue, where the sending folder should be using the FAT encoder, but it's using the Default encoder instead. But it's possible that a user has filenames that just happen to use the same characters that Syncthing uses to encode characters.

When the FAT encoder receives encoded filenames, it will log a warning message. 

In phase 1, the FAT encoder will reject encoded filenames, leading to out-of-sync errors.

In phase 3, we might consider adding a FAT encoder to encode (or "re-encode") the encoded filename again. For example, if we are using the Private Use Unicode characters (`\xf000` - `\xf0ff`) for encoding, we could re-encode `\xf0xx` as `\xf05cf0xx` (`\xf05c` is an encoded backslash).

For example, let's say the file `acolon:` was originally encoded as `acolon\xf03a`. When the FAT encoder receives this encoded filename, it would re-encode it as `acolon\xf05cf03a\xf03a`.

When viewing this filename in a Windows Subsystem for Linux (WSL) or Cygwin shell, the file would appear to the user in a directory listing as literally `acolon\xf03a:`. In a [GitBash](https://gitforwindows.org/#bash) or MSYS shell, it would appear as `'acolon'$'\357\201\234'xf03a:`. This would visually indicate the filename was re-encoded.

The GUI would display this new encoder as the "FAT (re-encoding)" encoder. The existing FAT encoded would still be called simply the "FAT" encoder.

### 3. A Default encoder receives an encoded filename

The Default encoder receives encoded filenames, and writes them to disk as-is, but will log warning messages.

In phase 2, we might consider adding an encoder which is a Default encoder, but it rejects receiving encoded filenames, which will lead to out-of-sync errors. The GUI displays this as the "Ignore encoded filenames" encoder.

### 4. A Default encoder receives a re-encoded filename (phase 3 issue)

The Default encoder will send and receive re-encoded filenames, but will log warning messages.

The "Ignore encoded filenames" encoder created in phase 2 would ignore these re-encoded files.

### 5. A FAT encoder receives a re-encoded filename (phase 3 issue)

All FAT encoders reject re-encoded filenames that are received, which would cause an out-of-sync error for that folder. It could re-re-encode, but the odds of needing to re-encode are slim, so the odds of re-re-encoding are probably next to none.

### 6. A user switches a folder's encoder from FAT to Default via the GUI

In phase 3, Syncthing could scan the folder's database, to determine if the folder contains any encoded filenames. If there are, it could explain the ramifications of the switch, and ask the user to confirm their choice, before saving their change.

### 7. A user switches a folder's encoder from FAT to Default by editing config.xml

In phase 3, whenever a user changes a folder's encoder Syncthing could write a file to `.stfolder/syncthing.yml` in the folder's root. Or on startup, if the file doesn't exist, Syncthing creates it. This file will contain the entry `encoder: default` or `encoder: fat`.

On a following startup, Syncthing compares this file with the folder's current setting, and if they're different, it logs a warning, and displays a warning in the GUI. It doesn't change the folder's encoder. It also doesn't rewrite the file, unless the user starts Syncthing with the `--fix-encoders` option.

## Recovering from folders containing both encoded and decoded filenames

### The problem

Let's say we have three peers: D, F and G. All three share a folder and D and F use the Default encoder. Peer G uses the FAT encoder. Peer F's filesystem is FAT, and so it had an out-of-sync error on the file `acolon:`. Peer F switched its folder's encoder to FAT, which saved `acolon:` as `acolon\xf03a`, and the out-of-sync error went away.

Now, peer F switched the folder's encoder from FAT, back to Default. The Default encoder will find the file `acolon\xf03a` on disk and sync this file to peer D, which will see it as a new file, and save it. Peer D now has two files named `acolon:` and `acolon\xf03a`. 

Peer D will then sync these files with peer F. Peer F will still accept `acolon\xf03a`, but will reject `acolon:` as it has a reserved character. 

Peer D will also sync these files with peer G, which accepts them both, encoding `acolon:` as `acolon\xf03a`, and re-encoding `acolon\xf03a` as `acolon\xf05cf03a\xf03a`.

### Possible solution

A separate CLI program is run on any peer where the folder is not on a FAT filesystem. It searches for files where encoded files (`acolon\xf03a`) coexist with their decoded equivalents (`acolon:`). If a pair is found, it displays the two filenames, along with their timestamps, and asks the user to choose to keep:
1. `acolon\xf03a` (this would execute `mv -f 'acolon\xf03a' 'acolon:'`)
2. `acolon:` (this would execute `rm -f 'acolon\xf03a'`)

Syncthing will then propagate the delete (1.), or the delete/update (2.) to the other peers. Peer F will delete `acolon\xf03a`. Peer F will still have an out-of-sync error as it can't write to `acolon:`.

Peer G will delete `acolon\xf03a` (which is re-encoded on disk as `acolon\xf05cf03a\xf03a`), and update `acolon:` (encoded on disk as `acolon\xf03a`) if applicable.

Startup options could automate the selections:
1. `--newest` - always select the newest file
2. `--oldest` - always select the oldest file
3. `--encoded` - always select the encoded filename
4. `--decoded` - always select the decoded filename

# Other encoders

## 1. FAT (Windows) encoder 

In phase 2, the existing FAT encoder will be enhanced to encode reserved/disallowed filenames (such as `NUL`, and `adot.`). The encoding method will be compatible with GitBash, Windows Subsystem for Linux (WSL), Cygwin, MSYS, Linux's CIFS driver, etc. The filenames are somewhat incompatible in a Windows 11 Command Shell, as they must be referred to as `.\NUL` or `\\.\path\to\NUL`. Previous versions of Windows may require `\\.\path\to\NUL`. The GUI displays this new encoder as "FAT (Windows)".

In phase 2, the FAT encoder developed in phase 1 will be displayed as "FAT (Android)" by the GUI, as Android (and other Linux environments) allows filenames that are reserved in Windows, such as `NUL`.

## 2. IOS encoder

In phase 4, we may want to add an IOS encoder, that encodes `:`, and leading periods (except for our `.st{filter,ignore,versions}` files) as the Files app rejects files with colons and leading periods.

## 3. Plan9 encoder

In phase 4, we may want to create a Plan9 encoder, that encodes the reserved characters `\x01-\x1f` and `\x80-\x9f`.

## Summary of actions

Here is a summary of the actions described above:

### Phase 1

Encoders added:

| Action                                    | Default<br/>Encoder   | FAT<br/>Encoder      |
| ----------------------------------------- | --------------------  | -------------------  |
| Receives filename that needs encoding     | Saves filename as-is  | Encodes filename     |
| Finds filename on disk that is encoded    | Sends filename as-is  | Decodes filename     |
| Receives filename this is already encoded | Saves filename as-is* | Rejects filename!    |

### Phase 2 encoders

Encoders added:

| Action                                    | FAT (Windows)<br/>Encoder  | Ignore encoded<br/>Encoder | 
| ----------------------------------------- | -------------------------- | -------------------------- |
| Receives filename that needs encoding     | Encodes filename<br/>(and Windows reserved filenames) | Saves filename as-is |
| Finds filename on disk that is encoded    | Decodes filename           | Ignores filename*          | 
| Receives filename this is already encoded | Rejects filename!          | Rejects filename!          | 

### Phase 3 encoders

Encoder added:

| Action                                    | "FAT (re-encoding)" encoder |
| ----------------------------------------- | --------------------------- |
| Receives filename that needs encoding     | Encodes filename            |
| Finds filename on disk that is encoded    | Decodes filename            |
| Receives filename this is already encoded | Re-encodes filename         |

New actions:

| Action                                    | Default<br/>Encoder   | FAT (Android/Windows) <br/>Encoders | Ignore encoded<br/>Encoder | "FAT (re-encoding)" encoder |
| ----------------------------------------- | --------------------- | ----------------------------------- | ------------------------- | --------------------------- |
| Finds filename on disk that is re-encoded | Sends filename as-is* | Rejects filename!                   | Ignores filename!         | Decodes filename |
| Receives filename this is re-encoded      | Sends filename as-is* | Rejects filename!                   | Ignores filename!         | Rejects filename! |

\* : and logs a warning message<br/>
! : and logs an error message

# Possible encoding methods

## 1. Unicode Private Use characters

In phase 1, this encoding replaces reserved characters with Unicode Private Use characters (`\xf000` - `\xf0ff`). It is used by GitBash, Windows Subsystem for Linux (WSL), Cygwin, MSYS, Linux's CIFS driver, and other platforms. It requires the underlying filesystem allow UTF-8 characters, such as NTFS, VFAT, and exFAT. See https://cygwin.com/cygwin-ug-net/using-specialnames.html. Proposed by [@rasa](https://github.com/syncthing/syncthing/pull/7876#issue-963438551) and others.

## 2. URL-encoded

This encoding replaces reserved characters with their URL-encoded equivalent. See https://en.m.wikipedia.org/wiki/Percent-encoding. This would be a good choice on filesystems that don't support UTF-8 characters, such as FAT12/16/32. Proposed by [@AudriusButkevicius](https://github.com/syncthing/syncthing/issues/1734#issuecomment-403912774). This may be implemented in phase 2, if there is interest.

## 3. Samba's Catia mapping

This encoding replaces reserved characters using the mapping `"→¨ *→¤ /→ø :→÷ <→« >→» ?→¿ \→ÿ |→¦`. This would also be a good choice on filesystems that don't support UTF-8 characters, such as FAT12/16/32. See https://www.samba.org/samba/docs/current/man-html/vfs_catia.8.html. Proposed by [@JanKanis](https://github.com/syncthing/syncthing/pull/7876#issuecomment-2080439309). This may be implemented in phase 2, if there is interest.

# Important links

1. A good resource that documents what characters and filenames are characters on different filesystems is at https://en.wikipedia.org/wiki/Filename#Comparison_of_filename_limitations .

# Feedback appreciated!

Thanks for reading! Please provide your feedback, suggestions, enhancements, at the end of this wiki page, or in-line, if that's more appropriate. Add a `-@yournick` at the end of your comment so it's clear it's your comment.
