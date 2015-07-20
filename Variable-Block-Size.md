Currently the protocol block size is locked at 128 KiB. This is a good size for small to medium sized files, but for very large files the list of blocks becomes unwieldy by itself. The block list is something that load into memory fairly often for comparison between old and new and so on, so keeping the block list per file to a reasonable size is desirable. To achieve that we could use a variable block size.

Constraints and Considerations
------------------------------

- The block size would be decided when a file is detected locally / scanned.

- There should be a defined minimum block size (128 KiB, unchanged) and maximum block size (8 MiB or something?). Block sizes should probably be kept to powers of two, i.e. 128 KiB, 256 KiB, 512 KiB and so on.

- The block size should be chosen so that the number of blocks is close to some ideal number per file, with some defined mechanism for rounding up and down so that two devices will agree on a block size when seeing the same file, in isolation.

- The block size may change for an existing file. When a device receives new index data for a file with a different block size it will need to rehash the file with the new block size, then compute the differences and perform the sync as usual. The block size in use should be that for the newest version of a file. Conflict resolution and so on applies as usual, and the block size in use will be the one for the "winning" file.

- The block size need not necessarily apply to the blocks transferred in Request/Response messages. In fact, we should probably stick to a smaller size there in order to avoid sending huge messages and the resulting issues with timeouts etc.

Protocol Changes
----------------

The `FileInfo` gains a new `BlockSize` field.

Block Size Calculation
----------------------

The following implements the suggested algorithm, selecting a block size optimizing for 1000-2000 blocks per file.

```go
func sizing(fileSize int) (blockSize, numBlocks int) {
	const (
		MinBlockSizeExp = 17   // 2^17 = 128 Kib minimum block size
		MaxBlockSizeExp = 23   // 2^23 = 8 MiB maximum block size
		DesiredBlocks   = 1000 // Will aim for between 1000 and 2000 blocks per file
	)

	// floor(log2(fileSize / DesiredBlocks)
	blockSizeExp := int(math.Floor(math.Log2(float64(fileSize / DesiredBlocks))))

	// Clip to min/max
	if blockSizeExp < MinBlockSizeExp {
		blockSizeExp = MinBlockSizeExp
	} else if blockSizeExp > MaxBlockSizeExp {
		blockSizeExp = MaxBlockSizeExp
	}

	// blockSize = 2^blockSizeExp
	blockSize = int(math.Pow(2, float64(blockSizeExp)))

	// numBlocks = fileSize/blockSize rounded upwards
	numBlocks = int(float64(fileSize)/float64(blockSize) + 0.5)
	return
}
```