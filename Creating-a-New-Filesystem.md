To use **s3backer**, you need a filesystem to play with. This page describes how to create one.

For an example of an existing filesystem, see [Running the Demo](https://github.com/archiecobbs/s3backer/wiki/Running-the-Demo).

To create an encrypted filesystem, read this page first and then see [Creating an Encrypted Filesystem](https://github.com/archiecobbs/s3backer/wiki/Creating-an-Encrypted-Filesystem).

Creating your own new filesystem is very easy. Just follow these simple steps:

  * Download, build, and install **s3backer**.
  * Put your Amazon S3 access ID and access key (as a colon-separated pair) in `~/.s3backer_passwd` like this (the information below is an example only):

```
  # my S3 account accessID and accessKey
  0KAODKRXJM39543K343:+MkIE9MA/dkwEaldRoaPP83dfa03=
```

  * Decide how big you want your filesystem to be. Let's say we want a modest 1 terabyte of storage.
  * Decide what you want your **s3backer** block size to be. See [Choosing a Block Size](https://github.com/archiecobbs/s3backer/wiki/Choosing-a-Block-Size) for more info. You may want to use a larger block size than the default of 4k. Let's use 128k for this example.
  * Decide what bucket you want to store the filesystem blocks in. For this example, we'll use `mybucket`. This is just an example; you will have to create and use your own bucket of course.
  * Find out where your bucket is located, for example us-west-1
  * Create a directory where the **s3backer** filesystem can be mounted: `mkdir ~/mnt-s3b`
  * Fire up s3backer: `s3backer --blockSize=128k --size=1t --listBlocks mybucket --region="us-west-1" ~/mnt-s3b`.
  * Now create your filesystem, pretending that `~/mnt-s3b/file` was a block device such as a disk partition: `mkreiserfs -f -b 4096 -s 513 ~/mnt-s3b/file`. Of course, you don't have to use the Reiser filesystem, you can use ext2, XFS, minix, NTFS, or whatever.
  * Finally, mount your newly-created filesystem using a loopback mount: `sudo mount -o loop ~/mnt-s3b/file /mnt`
  * You now have 1 terabyte of storage mounted under `/mnt` to play with!

**Important**: the number of blocks that have to be written to initialize a filesystem (and therefore the amount of time it takes) depends entirely on the filesystem. Use `--listBlocks` to ensure that if any of those blocks are all zeroes, no network traffic has to occur. Otherwise, the filesystem initialization could take hours.

Experience has shown that the ext2/ext3/ext4 filesystem writes a lots and lots of zero blocks when initializing large filesystems. Definitely use `--listBlocks`, or you may also consider reiserfs or xfs instead. When using s3backer's block cache underneath ext3/ext4 with journaling enabled, you want the size of the block cache to be larger than the size of the journal to avoid churn. Also consider using `--blockCacheNumProtected` so the journal is "sticky" in the block cache.

When initializing Reiserfs, you can look for the "Number of blocks consumed by mkreiserfs formatting process: NNNN" message.

Also, consider leaving the block and/or MD5 caches disabled during filesystem initialization.

Examples of filesystem initialization commands:

  * **Reiser**: `mkreiserfs -f -b 4096 -s 513 ~/mnt-s3b/file`
  * **ext4**: `mke2fs -t ext4 -E nodiscard -F ~/mnt-s3b/file`
  * **XFS**: `mkfs.xfs ~/mnt-s3b/file`

To unmount your filesystem:

  * Unmount the "upper" filesystem: `sudo umount /mnt`
  * Unmount the **s3backer** filesystem: `sudo umount ~/mnt-s3b`