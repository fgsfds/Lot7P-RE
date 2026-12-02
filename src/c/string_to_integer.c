/****************************************************************************
*
*                            Open Watcom Project
*
*    Portions Copyright (c) 1983-2002 Sybase, Inc. All Rights Reserved.
*
*  ========================================================================
*
*    This file contains Original Code and/or Modifications of Original
*    Code as defined in and that are subject to the Sybase Open Watcom
*    Public License version 1.0 (the 'License'). You may not use this file
*    except in compliance with the License. BY USING THIS FILE YOU AGREE TO
*    ALL TERMS AND CONDITIONS OF THE LICENSE. A copy of the License is
*    provided with the Original Code and Modifications, and is also
*    available at www.sybase.com/developer/opensource.
*
*    The Original Code and all software distributed under the License are
*    distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
*    EXPRESS OR IMPLIED, AND SYBASE AND ALL CONTRIBUTORS HEREBY DISCLAIM
*    ALL SUCH WARRANTIES, INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF
*    MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR
*    NON-INFRINGEMENT. Please see the License for the specific language
*    governing rights and limitations under the License.
*
*  ========================================================================
*
* Description:  Parse an integer with the original Lot7P wrapping overflow check.
*
****************************************************************************/


/* Reference: Open Watcom strtol.c, revision
 * 6b9cb4438959d845a2b4dd4bf19f7908ecd608e9. The newer threshold-table check
 * is absent from Lot7P; retain its unsigned wrapping/previous-value test.
 * See LICENSES/README.md for provenance and the complete license text. */
extern const unsigned char lot7p_character_class[257];
extern int *lot7p_errno_address(void);
#pragma aux lot7p_errno_address value [eax] modify exact [eax]
extern int lot7p_runtime_platform_37530(unsigned char);
#pragma aux lot7p_runtime_platform_37530 parm [eax] value [eax] modify exact [eax]
typedef char stol_model[(sizeof(int)==4 && sizeof(long)==4 && sizeof(void *)==4) ? 1 : -1];
#define hexstr(p) (p[0] == '0' && (p[1] == 'x' || p[1] == 'X'))
unsigned long int lot7p_runtime_platform_373f0( const char *nptr,char **endptr,int base,int who)
    {
        const char *p;
        const char *startp;
        int digit;
        unsigned long int value;
        unsigned long int prev_value;
        char sign;
        char overflow;          /*overflow is used as a flag so it does not
                                 *need to be of type char */

        if( endptr != 0 ) *endptr = (char *)nptr;
        p = nptr;
        while( (lot7p_character_class[(unsigned char)(*p+1)] & 2) ) ++p;
        sign = *p;
        if( sign == '+'  ||  sign == '-' ) ++p;
        if( base == 0 ) {
            if( hexstr(p) )      base = 16;
            else if( *p == '0' ) base = 8;
            else                 base = 10;
        }
        if( base < 2  ||  base > 36 ) {
            (*lot7p_errno_address()=13);
            return( 0 );
        }
        if( base == 16 ) {
            if( hexstr(p) )  p += 2;    /* skip over '0x' */
        }
        startp = p;
        overflow = 0;
        value = 0;
        for(;;) {
            digit = lot7p_runtime_platform_37530( *p );
            if( digit >= base ) break;
            prev_value = value;
            value = value * base + digit;
            if( value < prev_value ) overflow = 1;
            ++p;
        }
        if( p == startp )  p = nptr;
        if( endptr != 0 ) *endptr = (char *)p;
        if( who == 1 ) {
            if( value >= 0x80000000 ) {
                if( value == 0x80000000  &&  sign == '-' ) {
                    ;  /* OK */
                } else {
                    overflow = 1;
                }
            }
        }
        if( overflow ) {
            (*lot7p_errno_address()=14);
            if( who == 0 )     return( 0xffffffffUL );
            if( sign == '-' )  return( 0x80000000UL );
            return( 0x7fffffffUL );
        }
        if( sign == '-' )  value = - value;
        return( value );
    }
