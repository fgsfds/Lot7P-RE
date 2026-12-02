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
* Description:  Convert an ASCII byte to a radix digit, or return 37.
*
****************************************************************************/


/* Reference: Open Watcom strtol.c, radix_value, revision
 * 6b9cb4438959d845a2b4dd4bf19f7908ecd608e9. */
extern int lot7p_ascii_lowercase(int);
#pragma aux lot7p_ascii_lowercase parm [eax] value [eax] modify exact [eax]
int lot7p_runtime_platform_37530(unsigned char c)
{
    if (c >= '0' && c <= '9') return c-'0';
    c=(unsigned char)lot7p_ascii_lowercase(c);
    if (c >= 'a' && c <= 'i') return c-'a'+10;
    if (c >= 'j' && c <= 'r') return c-'j'+19;
    if (c >= 's' && c <= 'z') return c-'s'+28;
    return 37;
}
