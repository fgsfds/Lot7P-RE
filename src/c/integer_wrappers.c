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
* Description:  Expose signed and unsigned conversions through the shared parser.
*
****************************************************************************/


/* Historical reference: Open Watcom strtol.c, revision
 * 6b9cb4438959d845a2b4dd4bf19f7908ecd608e9. See LICENSES/README.md. */
extern unsigned long lot7p_runtime_platform_373f0(const char *,char **,int,int);
#pragma aux lot7p_runtime_platform_373f0 parm [eax] [edx] [ebx] [ecx] value [eax] modify exact [eax ebx ecx edx]
typedef char integer_wrapper_model[(sizeof(long)==4 && sizeof(int)==4 && sizeof(void *)==4 &&
    (long)0x80000000UL==(-2147483647L-1)) ? 1 : -1];
unsigned long lot7p_strtoul(const char *text,char **end,int base)
{
    return lot7p_runtime_platform_373f0(text,end,base,0);
}
long lot7p_strtol(const char *text,char **end,int base)
{
    return (long)lot7p_runtime_platform_373f0(text,end,base,1);
}
