/* Preserve the original tail transfer to DOS file deletion. */
extern int lot7p_delete_file(const char *path);
int lot7p_remove_file(const char *path)
{
    return lot7p_delete_file(path);
}
