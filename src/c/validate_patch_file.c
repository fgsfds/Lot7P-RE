extern int lot7p_patch_file_open(const char *);
#pragma aux lot7p_patch_file_open parm [eax] value [eax] modify exact [eax]
extern int lot7p_patch_file_close(int);
#pragma aux lot7p_patch_file_close parm [eax] value [eax] modify exact [eax]
extern unsigned lot7p_patch_file_read(int,char *,unsigned);
#pragma aux lot7p_patch_file_read parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
extern int lot7p_compare_patch_signature(const char *,const char *,unsigned);
#pragma aux lot7p_compare_patch_signature parm [eax] [edx] [ebx] value [eax] modify exact [eax ebx edx]
extern int lot7p_compare_patch_version(const char *,const char *);
#pragma aux lot7p_compare_patch_version parm [eax] [edx] value [eax] modify exact [eax edx]
extern volatile unsigned short lot7p_patch_file_error;
extern const char lot7p_patch_signature[12];
extern const char lot7p_patch_version[4];
typedef char patch_validate_model[(sizeof(int)==4 && sizeof(unsigned)==4 && sizeof(void *)==4 && sizeof(short)==2) ? 1 : -1];
unsigned patch_negative_eax(unsigned);
#pragma aux patch_negative_eax = parm [eax] value [eax] modify exact []
unsigned patch_signature_count_ebx(unsigned);
#pragma aux patch_signature_count_ebx = parm [ebx] value [ebx] modify exact []
int lot7p_validate_patch_file(const char *name,char *header)
{
    int handle=lot7p_patch_file_open(name);
    if (handle<0) {
        lot7p_patch_file_error=(unsigned short)patch_negative_eax(0U-(unsigned)handle);
        return 16;
    }
    if (handle==-1) return 17;
    if ((unsigned short)lot7p_patch_file_read(handle,header,129)!=129) {
        lot7p_patch_file_close(handle);
        return 14;
    }
    if (lot7p_compare_patch_signature(header,lot7p_patch_signature,patch_signature_count_ebx(8))!=0) {
        lot7p_patch_file_close(handle);
        return 14;
    }
    if (lot7p_compare_patch_version(header+8,lot7p_patch_version)<0) {
        lot7p_patch_file_close(handle);
        return 15;
    }
    if ((unsigned short)lot7p_patch_file_read(handle,header+129,63)!=63) {
        lot7p_patch_file_close(handle);
        return 14;
    }
    lot7p_patch_file_close(handle);
    return 0;
}
int lot7p_patch_validator_end(void) { return 0; }
