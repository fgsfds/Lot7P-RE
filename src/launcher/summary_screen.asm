bits 16

; The summary is a DOS text screen with one character and attribute per cell.
; Each row has a CP437 character string and a parallel attribute string.
; Digits select the low_attribute entries. Other codes map to VGA ranges.
%define low_attribute_0 4
%define low_attribute_1 8
%define low_attribute_2 10
%define low_attribute_3 12
%define low_attribute_4 15
%define low_attribute_5 42
%define low_attribute_6 44
%define low_attribute_7 46
%define low_attribute_8 0xce

%macro screen_row 2
    %strlen width %1
    %strlen attributes %2
    %if width != 80 || attributes != width
        %error "Expected an 80-column text row"
    %endif
    %assign column 1
    %rep width
        %substr glyph %1 column, 1
        %substr style %2 column, 1
        db glyph
        %if style >= "a"
            db 0x7a + style - "a"
        %elif style >= "Q"
            db 0x71 + style - "Q"
        %elif style >= "A"
            db 0x41 + style - "A"
        %else
            %assign style_index style - "0"
            db low_attribute_ %+ style_index
        %endif
        %assign column column + 1
    %endrep
%endmacro

screen_row `  \xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc  `, "33333333333333333333333333333333333333333333333333333333333333333333333333333331"
screen_row `\xdc\xc9\xcd\xcd\xcd\xcd\xcd\xcd\xcb\xcd            \xc4\xc4\xbf                              \xda\xc4\xc4            \xcd\xcb\xcd\xcd\xcd\xcd\xcd\xcd\xbb\xdc`, "3JJJJJJJJJJJJJJJJJJJJJNNNJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJNNNJJJJJJJJJJJJJJJJJJJJJ3"
screen_row `\xdb\xba \xc9\xcd\xcd\xbb \xba           \xdc   \xc0\xc4\xc4\xc4\xc4\xc4\xb2\xdc\xc4\xc4\xc4\xc4\xc4\xdc\xdc\xdb\xdc\xdc\xc4\xc4\xc4\xc4\xc4\xdc\xdb\xc4\xc4\xc4\xc4\xc4\xc4\xd9  \xdc            \xba \xc9\xcd\xcd\xbb \xba\xdb`, "LJJJJJJJJJJJJBBBBBBBJJJNNNNNNN5JNNNNNJJJJJNNNNNJJNNNNNNNBBJBBBBBBBBBBBKJBJJJJJJL"
screen_row `\xdb\xba \xc8\xcd\xcd\xba\xcd\xbc            \xdf\xdb\xdb\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xb2\xdb\xdb             \xc8\xcd\xba\xcd\xcd\xbc \xba\xdb`, "LJJJJJJJJJJJJBBBBBBBBJ22aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa22DBBBBBBBBBBBBJJJJJJJJL"
screen_row `\xdb\xcc\xcd\xcd\xcd\xcd\xbc       \xdc       \xb2\xb2\xdb\xdf\xdf\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xdf\xdf\xdb\xb2\xb2               \xc8\xcd\xcd\xcd\xcd\xb9\xdb`, "LJJJJJJJDDJJDDNDDNDDDD55a5RXXXXXXXXXXXXXXXXXXXXXXXXXXR5a55BBBBBBBBBBBBBBBJJJJJJL"
screen_row `\xdb            \xdb  \xdc\xdf     \xb2\xdf     Accend Inc. Presents     \xdf\xb2           \xdc \xdc \xdc      \xdb`, "LJJJJJJDDDJDDNDDNNDDDDJ5RRaaaaXXXXXXXXXXXXXXXXXXXXaaaaaR5JDDDDDDDDDDNDNDNDDDDDDL"
screen_row `\xdb     \xf4  \xdc\xdf\xdf\xdb\xdb\xdb\xdc\xdb\xdc   \xdc\xdb\xb2\xba                              \xba\xb2\xdb\xdc       \xdc\xdf\xdc\xdf\xdc\xdf\xdc\xdf     \xdb`, "LDDDDDJJDNNNN77NNNDDDJJ5XaaaaaaaaaaaaaaaaaaaaaaaaXaaaaaX5JJDDDDDDDNNNNNNNNDDDDDL"
screen_row `\xdb    \xdf\xdf\xdc\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdf    \xb2\xba       Rock'n Shaolin :       \xba\xb2      \xdc\xdc\xdb\xdb\xdb\xdb\xdf\xdc\xdf\xdc\xdf     \xdb`, "LJDDD55JJJJJJJ7777NDD8J5XQaaaaaaXXXXXXXXXXXXXXXXXXaaaaQX5JDDDDDNN7777NNNNNDDDDDL"
screen_row `\xdb      \xdc\xdc\xdc\xdb\xdf\xdf\xdf\xdb\xdb\xdb\xdb\xdb\xdb\xdc\xdf\xdb\xb2\xba                              \xba\xb2\xdb\xdf  \xdc\xdb\xdb\xdb\xdb\xdb\xdb\xdb\xdf \xdf       \xdb`, "LJJDDDDJJJJBB5557777NJJ5XaaaaaaXXaaaaaaaaaaaaaaaaaaaaaaX5JJDJN7J55777NDNDDDDDJJL"
screen_row `\xdb       \xdf \xdf   \xdf\xdf\xdb\xdb\xdb\xdb\xdb\xdb \xb2\xdc Legend of Seven Paladins 3D  \xdc\xb2 \xdb\xdb\xdb\xdb\xdb\xdb\xdf\xdf             \xdb`, "LJJJJDDDBDBBDJB55557N7J5RabbbbbbbbbbbbbbbbbbbbbbbbbbbbaR5J7N7N5J5BDDDD8DDDJJJJJL"
screen_row `\xdb               \xdf\xdf\xdf\xdb\xdb \xb2\xb2\xdb\xdc\xdc\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xcd\xdc\xdc\xdb\xb2\xb2 \xdb\xdb\xdb\xdf\xdfccc            \xdb`, "LJJJJJJDDDDDDDDJB555JD5555RXXXXXXXXXXXXXXXXXXXXXXXXXXR5a55D5JJ5BDDDDDDDDJJJJJJJL"
screen_row `\xdb                  \xdf\xdf \xdb\xdb\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xb1\xdb\xdb \xdf\xdf\xdf                 \xdb`, "LJJJJJJJJJDDDDDDDDDB5D22JJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJJ22D55BBDDDDDDKKJJJJJJJJL"
screen_row `\xdb                    \xdf                \xdf\xb1\xdf     ccc         \xdf                    \xdb`, "LJJJJJJJJJJJDDDDDDDDDJDDDDDDDDD8DDDD8DJJJDDDDDDDDDDDDDJJJDJDD8KKKKKKJJJJJJJJJJJL"
screen_row `\xdb             We don't live in a 2D world ,We live in a 3D reality.            \xdb`, "LJJJJJJJJJJJOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOOLKKOOOOOOOOOOJJJJJJJJJJJL"
screen_row `\xdb                                                                              \xdb`, "LJJJJJJJJJJJJJJJJGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb             Thanks for purchasing the FIRST ancient China style              \xdb`, "LJJJJJJJJJJJJGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb                         3D-Action game in the world.                         \xdb`, "LJJJJJJJJJJJJJJJJJJGGGGGGLKKGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb         Legend of Seven Paladins 3D is a trademark from Accend Inc.          \xdb`, "LJJJJJJJJJKKKKKKKKKKKKKKKKKKKKKKKKKKKKGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb                       Remeber and don't mess with it.                        \xdb`, "LJJJJJJJJJJJJJJJJJJJJGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb  Please DO NOT distribute this copy without authorization from Accend Inc.   \xdb`, "LJJGGGGGGGLLLLLLLGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xc4\xdb`, "LGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb                  If you have any problem of playing LSP 3D,                  \xdb`, "LJJJJJJJJJJJJJJJJGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGKKKKKKGGGGGGGGGGGGGGGGGGGL"
screen_row `\xdb\xdc\xdc\xdc      Just call our technical support line at Tel : 886-2-595-5360      \xdc\xdc\xdc\xdb`, "LLLLGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGGLGLAAAAAAAAAAAAAAGLGGGGLLLL"
screen_row `    \xdf\xdf\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdc\xdf\xdf    `, "333333LLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLLL333333"
screen_row `            \xb1\xb2\xdb\xb2\xb1                                          \xb1\xb2\xdb\xb2\xb1                `, "444444444444LL6LL044244444444444444444444444444444444444444LL6LL0444444444444444"

; Far pointer to color text memory.
dw 0, 0xb800
