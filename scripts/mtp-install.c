// Copies one app file into GARMIN/Apps on a Garmin watch over MTP.
// libmtp's own mtp-sendfile fails on the Venu 3: it needs the full object
// list, which the watch refuses. This looks up each folder directly instead.
#include <libmtp.h>
#include <stdio.h>
#include <string.h>
#include <strings.h>
#include <sys/stat.h>

static LIBMTP_file_t *find(LIBMTP_mtpdevice_t *dev, uint32_t storage, uint32_t parent, const char *name) {
    LIBMTP_file_t *found = NULL, *item = LIBMTP_Get_Files_And_Folders(dev, storage, parent);
    while (item) {
        LIBMTP_file_t *next = item->next;
        if (!found && item->filename && !strcasecmp(item->filename, name)) found = item;
        else LIBMTP_destroy_file_t(item);
        item = next;
    }
    return found;
}

static int fail(LIBMTP_mtpdevice_t *dev, const char *message) {
    fprintf(stderr, "error: %s\n", message);
    if (dev) {
        LIBMTP_Dump_Errorstack(dev);
        LIBMTP_Release_Device(dev);
    }
    return 1;
}

int main(int argc, char **argv) {
    struct stat info;
    if (argc != 3 || stat(argv[1], &info)) return fail(NULL, "usage: mtp-install <file.prg> <name on watch>");

    LIBMTP_raw_device_t *raw = NULL;
    int count = 0;
    LIBMTP_Init();
    if (LIBMTP_Detect_Raw_Devices(&raw, &count) != LIBMTP_ERROR_NONE) return fail(NULL, "no watch in file transfer (MTP) mode");
    LIBMTP_mtpdevice_t *dev = NULL;
    for (int i = 0; i < count && !dev; i++)
        if (raw[i].device_entry.vendor_id == 0x091e) dev = LIBMTP_Open_Raw_Device_Uncached(&raw[i]);
    if (!dev) return fail(NULL, "could not open a Garmin watch");
    if (LIBMTP_Get_Storage(dev, LIBMTP_STORAGE_SORTBY_NOTSORTED) < 0 || !dev->storage) return fail(dev, "could not read storage");

    uint32_t storage = dev->storage->id;
    LIBMTP_file_t *garmin = find(dev, storage, LIBMTP_FILES_AND_FOLDERS_ROOT, "GARMIN");
    LIBMTP_file_t *apps = garmin ? find(dev, storage, garmin->item_id, "Apps") : NULL;
    if (!apps) return fail(dev, "GARMIN/Apps not found on the watch");

    // Replace an earlier install of the same project.
    LIBMTP_file_t *old = find(dev, storage, apps->item_id, argv[2]);
    if (old && LIBMTP_Delete_Object(dev, old->item_id)) return fail(dev, "could not replace the old version");

    LIBMTP_file_t *file = LIBMTP_new_file_t();
    file->filename = strdup(argv[2]);
    file->filesize = info.st_size;
    file->filetype = LIBMTP_FILETYPE_UNKNOWN;
    file->parent_id = apps->item_id;
    file->storage_id = storage;
    if (LIBMTP_Send_File_From_File(dev, argv[1], file, NULL, NULL)) return fail(dev, "the watch refused the file");

    LIBMTP_file_t *sent = find(dev, storage, apps->item_id, argv[2]);
    if (!sent || sent->filesize != (uint64_t)info.st_size) return fail(dev, "sent, but the file is missing or incomplete on the watch");
    printf("Installed %s (%llu bytes, checked on the watch)\n", argv[2], (unsigned long long)sent->filesize);
    LIBMTP_Release_Device(dev);
    return 0;
}
